import Foundation
import Metal
import QuartzCore
import ApexCore

/// Thread-safe pool managing one `VideoFrameProvider` per active video `VisualSlot`.
/// Shared between the editor canvas and external display renderer so both scenes stay frame-synced
/// without duplicating `AVPlayer` instances.
public final class SlotVideoPlaybackPool: @unchecked Sendable {
    public let device: MTLDevice
    public let mediaStore: MediaAssetStore

    private let lock = NSLock()
    private var providersBySlotID: [String: VideoFrameProvider] = [:]

    public init(device: MTLDevice, mediaStore: MediaAssetStore = .shared) {
        self.device = device
        self.mediaStore = mediaStore
    }

    deinit {
        stopAll()
    }

    /// Synchronizes active video players with the document's current slots.
    public func sync(slots: [VisualSlot]) {
        var desiredURLs: [String: URL] = [:]
        for slot in slots {
            if case .videoAsset(let name, let ext) = VisualCatalog.resolve(slot.input),
               let url = mediaStore.resolveVideoURL(name: name, ext: ext) {
                desiredURLs[slot.slotID] = url
            }
        }

        var providersToStop: [VideoFrameProvider] = []
        var providersToLoad: [(VideoFrameProvider, URL)] = []

        lock.lock()
        // Remove providers for slots that are no longer backed by a resolved video asset
        for (slotID, provider) in providersBySlotID where desiredURLs[slotID] == nil {
            providersBySlotID.removeValue(forKey: slotID)
            providersToStop.append(provider)
        }

        // Create or reload providers for desired video slots
        for (slotID, url) in desiredURLs {
            if let existing = providersBySlotID[slotID] {
                if existing.loadedURL?.standardizedFileURL != url.standardizedFileURL {
                    providersToLoad.append((existing, url))
                }
            } else if let created = VideoFrameProvider(device: device) {
                providersBySlotID[slotID] = created
                providersToLoad.append((created, url))
            }
        }
        lock.unlock()

        for provider in providersToStop {
            provider.stop()
        }
        for (provider, url) in providersToLoad {
            provider.load(url: url, loop: true)
        }
    }

    /// Fetches the current Metal texture for a video slot, if decoded and ready.
    public func texture(forSlotID slotID: String, hostTime: CFTimeInterval = CACurrentMediaTime()) -> MTLTexture? {
        lock.lock()
        let provider = providersBySlotID[slotID]
        lock.unlock()
        return provider?.currentMetalTexture(for: hostTime)
    }

    /// Returns the number of active video slot players currently managed.
    public var activeProviderCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return providersBySlotID.count
    }

    /// Stops and releases all active video players.
    public func stopAll() {
        lock.lock()
        let all = Array(providersBySlotID.values)
        providersBySlotID.removeAll()
        lock.unlock()

        for provider in all {
            provider.stop()
        }
    }
}
