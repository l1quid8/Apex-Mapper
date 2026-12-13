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

    private let syncLock = NSLock()
    private let stateLock = NSLock()
    private var providersBySlotID: [String: VideoFrameProvider] = [:]
    private var desiredURLBySlotID: [String: URL] = [:]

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
                desiredURLs[slot.slotID] = url.standardizedFileURL
            }
        }

        syncLock.lock()
        defer { syncLock.unlock() }

        var providersToStop: [VideoFrameProvider] = []
        var providersToLoad: [(VideoFrameProvider, URL)] = []

        stateLock.lock()
        // Remove providers for slots that are no longer backed by a resolved video asset
        for (slotID, provider) in providersBySlotID where desiredURLs[slotID] == nil {
            providersBySlotID.removeValue(forKey: slotID)
            desiredURLBySlotID.removeValue(forKey: slotID)
            providersToStop.append(provider)
        }

        // Create or reload providers for desired video slots
        for (slotID, url) in desiredURLs {
            if let existing = providersBySlotID[slotID] {
                if desiredURLBySlotID[slotID] != url || existing.loadedURL?.standardizedFileURL != url {
                    desiredURLBySlotID[slotID] = url
                    providersToLoad.append((existing, url))
                }
            } else if let created = VideoFrameProvider(device: device) {
                providersBySlotID[slotID] = created
                desiredURLBySlotID[slotID] = url
                providersToLoad.append((created, url))
            }
        }
        stateLock.unlock()

        for provider in providersToStop {
            provider.stop()
        }
        for (provider, url) in providersToLoad {
            provider.load(url: url, loop: true)
        }
    }

    /// Fetches the current Metal texture for a video slot, if decoded and ready.
    public func texture(forSlotID slotID: String, hostTime: CFTimeInterval = CACurrentMediaTime()) -> MTLTexture? {
        stateLock.lock()
        let provider = providersBySlotID[slotID]
        stateLock.unlock()
        return provider?.currentMetalTexture(for: hostTime)
    }

    /// Returns the number of active video slot players currently managed.
    public var activeProviderCount: Int {
        stateLock.lock()
        defer { stateLock.unlock() }
        return providersBySlotID.count
    }

    /// Internal lookup used by unit tests to verify provider reuse vs. replacement.
    internal func provider(forSlotID slotID: String) -> VideoFrameProvider? {
        stateLock.lock()
        defer { stateLock.unlock() }
        return providersBySlotID[slotID]
    }

    /// Stops and releases all active video players.
    public func stopAll() {
        syncLock.lock()
        defer { syncLock.unlock() }

        stateLock.lock()
        let all = Array(providersBySlotID.values)
        providersBySlotID.removeAll()
        desiredURLBySlotID.removeAll()
        stateLock.unlock()

        for provider in all {
            provider.stop()
        }
    }
}
