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
    private var preloadedProvidersBySlotID: [String: VideoFrameProvider] = [:]
    private var preloadedURLBySlotID: [String: URL] = [:]
    private var preloadedOrder: [String] = []
    private var _isPlaying: Bool = true
    private var _targetSeekSeconds: Double?

    public var isPlaying: Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return _isPlaying
    }

    internal var targetSeekSeconds: Double? {
        stateLock.lock()
        defer { stateLock.unlock() }
        return _targetSeekSeconds
    }

    public init(device: MTLDevice, mediaStore: MediaAssetStore = .shared) {
        self.device = device
        self.mediaStore = mediaStore
    }

    deinit {
        stopAll()
    }

    /// Synchronizes active video players with the document's current slots, promoting any
    /// matching preloaded providers so timeline cuts start cleanly without cold player creation.
    public func sync(slots: [VisualSlot], autoplay: Bool? = nil) {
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
        var providersToApplyTransport: [VideoFrameProvider] = []
        var promotedProviders: [VideoFrameProvider] = []

        stateLock.lock()
        let transportChanged = autoplay.map { $0 != _isPlaying } ?? false
        if let autoplay {
            _isPlaying = autoplay
        }
        let effectivePlaying = _isPlaying
        let pendingTargetSeek = _targetSeekSeconds

        // Remove providers for slots that are no longer backed by a resolved video asset
        for (slotID, provider) in providersBySlotID where desiredURLs[slotID] == nil {
            providersBySlotID.removeValue(forKey: slotID)
            desiredURLBySlotID.removeValue(forKey: slotID)
            providersToStop.append(provider)
        }

        // Create, promote from preload cache, or reload providers for desired video slots
        for (slotID, url) in desiredURLs {
            if let existing = providersBySlotID[slotID] {
                if desiredURLBySlotID[slotID] != url || existing.loadedURL?.standardizedFileURL != url {
                    desiredURLBySlotID[slotID] = url
                    providersToLoad.append((existing, url))
                } else if transportChanged {
                    providersToApplyTransport.append(existing)
                }
            } else if let preloaded = preloadedProvidersBySlotID.removeValue(forKey: slotID) {
                let preloadedURL = preloadedURLBySlotID.removeValue(forKey: slotID)
                preloadedOrder.removeAll { $0 == slotID }
                providersBySlotID[slotID] = preloaded
                desiredURLBySlotID[slotID] = url
                if preloadedURL == url && preloaded.loadedURL?.standardizedFileURL == url {
                    promotedProviders.append(preloaded)
                } else {
                    providersToLoad.append((preloaded, url))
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
        // Keep existing players on their current frames when only the geometry changed.
        for provider in providersToApplyTransport {
            provider.setPlaying(effectivePlaying)
        }
        for provider in promotedProviders {
            if let pendingTargetSeek {
                provider.seek(toSeconds: pendingTargetSeek, toleranceSeconds: 0.01)
            }
            provider.setPlaying(effectivePlaying)
        }
        for (provider, url) in providersToLoad {
            provider.load(url: url, loop: true, autoplay: effectivePlaying)
            if let pendingTargetSeek {
                provider.seek(toSeconds: pendingTargetSeek, toleranceSeconds: 0.01)
            }
        }
    }

    /// Preloads upcoming video slots as paused, pre-seeked providers so timeline cuts promote
    /// an already-decoded `VideoFrameProvider` with zero cold `AVPlayer` flash.
    public func preload(
        slots: [VisualSlot],
        targetSeconds: Double? = nil,
        maxPreloaded: Int = 6
    ) {
        let cap = max(0, maxPreloaded)
        guard cap > 0 else {
            clearPreloaded()
            return
        }

        let safeTarget: Double? = targetSeconds.map { $0.isFinite ? max(0, $0) : 0 }

        var desiredPreload: [(slotID: String, url: URL)] = []
        var seen: Set<String> = []
        for slot in slots {
            guard seen.insert(slot.slotID).inserted else { continue }
            if case .videoAsset(let name, let ext) = VisualCatalog.resolve(slot.input),
               let url = mediaStore.resolveVideoURL(name: name, ext: ext) {
                desiredPreload.append((slotID: slot.slotID, url: url.standardizedFileURL))
            }
        }

        syncLock.lock()
        defer { syncLock.unlock() }

        var providersToLoad: [(VideoFrameProvider, URL)] = []
        var providersToSeek: [VideoFrameProvider] = []
        var providersToStop: [VideoFrameProvider] = []

        stateLock.lock()
        for entry in desiredPreload {
            // Skip slots already active with the same URL
            if let activeURL = desiredURLBySlotID[entry.slotID], activeURL == entry.url {
                continue
            }

            if let existing = preloadedProvidersBySlotID[entry.slotID] {
                preloadedOrder.removeAll { $0 == entry.slotID }
                preloadedOrder.append(entry.slotID)
                if preloadedURLBySlotID[entry.slotID] != entry.url || existing.loadedURL?.standardizedFileURL != entry.url {
                    preloadedURLBySlotID[entry.slotID] = entry.url
                    providersToLoad.append((existing, entry.url))
                } else if safeTarget != nil {
                    providersToSeek.append(existing)
                }
            } else if let created = VideoFrameProvider(device: device) {
                preloadedProvidersBySlotID[entry.slotID] = created
                preloadedURLBySlotID[entry.slotID] = entry.url
                preloadedOrder.append(entry.slotID)
                providersToLoad.append((created, entry.url))
            }
        }

        // Evict oldest preloaded entries beyond bounded capacity
        while preloadedOrder.count > cap {
            let evictedID = preloadedOrder.removeFirst()
            preloadedURLBySlotID.removeValue(forKey: evictedID)
            if let evicted = preloadedProvidersBySlotID.removeValue(forKey: evictedID) {
                providersToStop.append(evicted)
            }
        }
        stateLock.unlock()

        for provider in providersToStop {
            provider.stop()
        }
        for (provider, url) in providersToLoad {
            provider.load(url: url, loop: true, autoplay: false)
            if let safeTarget {
                provider.seek(toSeconds: safeTarget, toleranceSeconds: 0.02)
            }
        }
        if let safeTarget {
            for provider in providersToSeek {
                provider.pause()
                if let lastSeek = provider.lastSeekTargetSeconds, abs(lastSeek - safeTarget) <= 0.02 {
                    continue
                }
                provider.seek(toSeconds: safeTarget, toleranceSeconds: 0.02)
            }
        }
    }

    /// Stops and releases all preloaded (inactive) video providers.
    public func clearPreloaded() {
        syncLock.lock()
        defer { syncLock.unlock() }

        stateLock.lock()
        let all = Array(preloadedProvidersBySlotID.values)
        preloadedProvidersBySlotID.removeAll()
        preloadedURLBySlotID.removeAll()
        preloadedOrder.removeAll()
        stateLock.unlock()

        for provider in all {
            provider.stop()
        }
    }

    /// Pauses or resumes all active video slot players and updates pool transport state.
    public func setPlaying(_ playing: Bool) {
        stateLock.lock()
        _isPlaying = playing
        let providers = Array(providersBySlotID.values)
        stateLock.unlock()

        for provider in providers {
            provider.setPlaying(playing)
        }
    }

    /// Seeks all active video slot players to a synchronized timeline offset (wrapping/clamping per clip).
    /// When `onlyIfDriftExceeds > 0`, skips seeking providers whose current playback time is already within tolerance.
    public func seekAll(toSeconds seconds: Double, onlyIfDriftExceeds threshold: Double = 0.0) {
        let clampedSeconds = seconds.isFinite ? max(0, seconds) : 0
        let safeThreshold = threshold.isFinite ? max(0, threshold) : 0

        stateLock.lock()
        _targetSeekSeconds = clampedSeconds
        let providers = Array(providersBySlotID.values)
        stateLock.unlock()

        let tolerance = safeThreshold > 0 ? 0.05 : 0.01
        for provider in providers {
            if safeThreshold > 0 {
                let expected = provider.normalizedTargetSeconds(for: clampedSeconds)
                let current = provider.currentPlaybackSeconds
                var drift = abs(expected - current)
                if provider.isLoopEnabled,
                   let duration = provider.durationSeconds,
                   duration.isFinite,
                   duration > 0.001,
                   drift < duration {
                    drift = min(drift, duration - drift)
                }
                if drift <= safeThreshold {
                    continue
                }
            }
            provider.seek(toSeconds: clampedSeconds, toleranceSeconds: tolerance,
                          skippingPendingSeek: safeThreshold > 0)
        }
    }

    /// Resets the stored timeline seek target when returning to free-running live playback.
    public func clearTimelineSeekTarget() {
        stateLock.lock()
        _targetSeekSeconds = nil
        stateLock.unlock()
    }

    /// Returns deduplicated video inputs referenced by `slots` that cannot currently be resolved on disk.
    public func missingMedia(for slots: [VisualSlot]) -> [VisualInput] {
        mediaStore.missingVideoInputs(in: slots)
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

    /// Returns the number of preloaded (standby) video slot players currently warmed.
    public var preloadedProviderCount: Int {
        stateLock.lock()
        defer { stateLock.unlock() }
        return preloadedProvidersBySlotID.count
    }

    /// Internal lookup used by unit tests to verify provider reuse vs. replacement.
    internal func provider(forSlotID slotID: String) -> VideoFrameProvider? {
        stateLock.lock()
        defer { stateLock.unlock() }
        return providersBySlotID[slotID]
    }

    internal func preloadedProvider(forSlotID slotID: String) -> VideoFrameProvider? {
        stateLock.lock()
        defer { stateLock.unlock() }
        return preloadedProvidersBySlotID[slotID]
    }

    /// Stops and releases all active and preloaded video players.
    public func stopAll() {
        syncLock.lock()
        defer { syncLock.unlock() }

        stateLock.lock()
        let all = Array(providersBySlotID.values) + Array(preloadedProvidersBySlotID.values)
        providersBySlotID.removeAll()
        desiredURLBySlotID.removeAll()
        preloadedProvidersBySlotID.removeAll()
        preloadedURLBySlotID.removeAll()
        preloadedOrder.removeAll()
        stateLock.unlock()

        for provider in all {
            provider.stop()
        }
    }
}
