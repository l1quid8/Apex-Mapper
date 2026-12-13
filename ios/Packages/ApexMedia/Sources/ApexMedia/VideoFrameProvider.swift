import AVFoundation
import CoreVideo
import Metal

/// Thread-safe `AVPlayer` + `CVMetalTextureCache` video texture provider.
/// Decodes looping BGRA frames directly into zero-copy Metal textures with zero external SDK dependencies.
public final class VideoFrameProvider: @unchecked Sendable {
    private let device: MTLDevice
    private let lock = NSLock()
    private var textureCache: CVMetalTextureCache?
    private var player: AVPlayer?
    private var videoOutput: AVPlayerItemVideoOutput?
    private var loopObserver: NSObjectProtocol?
    private var itemStatusObservation: NSKeyValueObservation?
    private var currentCVTexture: CVMetalTexture?
    private var currentTexture: MTLTexture?
    private var _loadedURL: URL?
    private var _isPaused: Bool = false
    private var _loopEnabled: Bool = true
    private var _lastSeekTargetSeconds: Double?
    private var _lastRawSeekSeconds: Double?
    private var _pendingDeferredSeek: (rawSeconds: Double, toleranceSeconds: Double)?
    private var _cachedDurationSeconds: Double?
    private var _needsSeekFrameRefresh: Bool = false
    private var _isSeekInFlight: Bool = false
    private var _seekGeneration: UInt64 = 0
    private var _loadCount: Int = 0

    public var loadedURL: URL? {
        lock.lock()
        defer { lock.unlock() }
        return _loadedURL
    }

    internal var loadCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return _loadCount
    }

    internal var allowsExternalPlayback: Bool? {
        lock.lock()
        defer { lock.unlock() }
        return player?.allowsExternalPlayback
    }

    internal var isLoopEnabled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _loopEnabled
    }

    public var isPaused: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _isPaused
    }

    public var currentPlaybackSeconds: Double {
        lock.lock()
        let p = player
        lock.unlock()
        guard let time = p?.currentTime(), time.isValid, time.isNumeric else {
            return 0
        }
        let secs = CMTimeGetSeconds(time)
        return secs.isFinite && secs >= 0 ? secs : 0
    }

    public var durationSeconds: Double? {
        lock.lock()
        let item = player?.currentItem
        let cached = _cachedDurationSeconds
        lock.unlock()

        if let item {
            let duration = item.duration
            if duration.isValid && duration.isNumeric {
                let secs = CMTimeGetSeconds(duration)
                if secs.isFinite && secs > 0 {
                    return secs
                }
            }
        }
        if let cached, cached.isFinite && cached > 0 {
            return cached
        }
        return nil
    }

    public var lastSeekTargetSeconds: Double? {
        lock.lock()
        defer { lock.unlock() }
        return _lastSeekTargetSeconds
    }

    public init?(device: MTLDevice) {
        self.device = device
        var cache: CVMetalTextureCache?
        let status = CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, device, nil, &cache)
        guard status == kCVReturnSuccess, let cache else {
            return nil
        }
        self.textureCache = cache
    }

    deinit {
        stop()
    }

    public func load(url: URL, loop: Bool = true, autoplay: Bool = true) {
        let item = AVPlayerItem(url: url)
        let pixelAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferMetalCompatibilityKey as String: true
        ]
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes: pixelAttributes)
        item.add(output)

        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.isMuted = true
        newPlayer.actionAtItemEnd = .none
        // Never allow AVPlayer to hijack an AirPlay / external display with raw unmapped video;
        // frames must stay in AVPlayerItemVideoOutput for Metal homography warping.
        newPlayer.allowsExternalPlayback = false

        var newObserver: NSObjectProtocol?
        if loop {
            newObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self, weak newPlayer] _ in
                guard let self, let activePlayer = newPlayer else { return }
                self.lock.lock()
                let shouldLoop = self._loopEnabled && !self._isPaused && self.player === activePlayer
                self.lock.unlock()
                guard shouldLoop else { return }
                activePlayer.seek(to: .zero)
                activePlayer.play()
            }
        }

        let newStatusObservation = item.observe(\.status, options: [.new]) { [weak self, weak newPlayer] observedItem, _ in
            guard let self, let activePlayer = newPlayer, observedItem.status == .readyToPlay else { return }
            let itemDuration = observedItem.duration
            if itemDuration.isValid && itemDuration.isNumeric {
                let secs = CMTimeGetSeconds(itemDuration)
                if secs.isFinite && secs > 0 {
                    self.cacheDurationIfActive(secs, for: activePlayer)
                }
            }
            self.flushDeferredSeekIfNeeded(for: activePlayer)
        }

        lock.lock()
        let oldObserver = loopObserver
        let oldStatusObservation = itemStatusObservation
        let oldPlayer = player
        let cache = textureCache
        loopObserver = newObserver
        itemStatusObservation = newStatusObservation
        player = newPlayer
        videoOutput = output
        currentCVTexture = nil
        currentTexture = nil
        _loadedURL = url
        _isPaused = !autoplay
        _loopEnabled = loop
        _lastSeekTargetSeconds = 0
        _lastRawSeekSeconds = 0
        _pendingDeferredSeek = nil
        _cachedDurationSeconds = nil
        _needsSeekFrameRefresh = !autoplay
        _isSeekInFlight = false
        _seekGeneration &+= 1
        _loadCount += 1
        lock.unlock()

        oldStatusObservation?.invalidate()
        if let oldObserver {
            NotificationCenter.default.removeObserver(oldObserver)
        }
        oldPlayer?.pause()
        if let cache {
            CVMetalTextureCacheFlush(cache, 0)
        }

        Task { [weak self, weak newPlayer] in
            if let duration = try? await item.asset.load(.duration),
               duration.isValid,
               duration.isNumeric {
                let secs = CMTimeGetSeconds(duration)
                if secs.isFinite && secs > 0, let activePlayer = newPlayer {
                    self?.cacheDurationIfActive(secs, for: activePlayer)
                }
            }
        }

        if autoplay {
            newPlayer.play()
        } else {
            newPlayer.pause()
        }
    }

    private func cacheDurationIfActive(_ seconds: Double, for activePlayer: AVPlayer) {
        var reseekRequest: (rawSeconds: Double, toleranceSeconds: Double)?
        lock.lock()
        if player === activePlayer {
            _cachedDurationSeconds = seconds
            if let pending = _pendingDeferredSeek {
                reseekRequest = pending
            } else if let raw = _lastRawSeekSeconds, let prevTarget = _lastSeekTargetSeconds {
                let normalized = Self.computeNormalizedTarget(
                    rawSeconds: raw,
                    duration: seconds,
                    loopEnabled: _loopEnabled
                )
                if abs(normalized - prevTarget) > 0.005 {
                    reseekRequest = (rawSeconds: raw, toleranceSeconds: 0.01)
                }
            }
        }
        lock.unlock()

        if let reseekRequest {
            reissueNormalizedSeek(
                rawSeconds: reseekRequest.rawSeconds,
                toleranceSeconds: reseekRequest.toleranceSeconds,
                for: activePlayer
            )
        }
    }

    private func flushDeferredSeekIfNeeded(for activePlayer: AVPlayer) {
        lock.lock()
        guard player === activePlayer, let pending = _pendingDeferredSeek else {
            lock.unlock()
            return
        }
        lock.unlock()

        reissueNormalizedSeek(
            rawSeconds: pending.rawSeconds,
            toleranceSeconds: pending.toleranceSeconds,
            for: activePlayer
        )
    }

    private func reissueNormalizedSeek(
        rawSeconds: Double,
        toleranceSeconds: Double,
        for activePlayer: AVPlayer
    ) {
        let target = normalizedTargetSeconds(for: rawSeconds)
        let safeTolerance = toleranceSeconds.isFinite ? max(0, toleranceSeconds) : 0

        lock.lock()
        guard player === activePlayer else {
            lock.unlock()
            return
        }
        let isReady = activePlayer.currentItem?.status == .readyToPlay
        let hasDuration = _cachedDurationSeconds != nil || {
            if let d = activePlayer.currentItem?.duration, d.isValid, d.isNumeric {
                let s = CMTimeGetSeconds(d)
                return s.isFinite && s > 0.001
            }
            return false
        }()
        if isReady && hasDuration {
            _pendingDeferredSeek = nil
        }
        _lastSeekTargetSeconds = target
        _needsSeekFrameRefresh = true
        _isSeekInFlight = true
        _seekGeneration &+= 1
        let generation = _seekGeneration
        lock.unlock()

        let cmTime = CMTime(seconds: target, preferredTimescale: 600)
        let tolerance = CMTime(seconds: safeTolerance, preferredTimescale: 600)
        activePlayer.seek(to: cmTime, toleranceBefore: tolerance, toleranceAfter: tolerance) { [weak self, weak activePlayer] _ in
            guard let self, let activePlayer else { return }
            self.lock.lock()
            if self.player === activePlayer && self._seekGeneration == generation {
                self._isSeekInFlight = false
                self._needsSeekFrameRefresh = true
            }
            self.lock.unlock()
        }
    }

    public func play() {
        lock.lock()
        let p = player
        _isPaused = false
        lock.unlock()
        p?.play()
    }

    public func pause() {
        lock.lock()
        let p = player
        _isPaused = true
        lock.unlock()
        p?.pause()
    }

    public func setPlaying(_ playing: Bool) {
        if playing {
            play()
        } else {
            pause()
        }
    }

    internal func normalizedTargetSeconds(for seconds: Double) -> Double {
        let clamped = seconds.isFinite ? max(0, seconds) : 0
        lock.lock()
        let loopEnabled = _loopEnabled
        lock.unlock()

        if let duration = durationSeconds, duration.isFinite, duration > 0.001 {
            return Self.computeNormalizedTarget(
                rawSeconds: clamped,
                duration: duration,
                loopEnabled: loopEnabled
            )
        }
        return clamped
    }

    private static func computeNormalizedTarget(
        rawSeconds: Double,
        duration: Double,
        loopEnabled: Bool
    ) -> Double {
        if loopEnabled {
            var wrapped = rawSeconds.truncatingRemainder(dividingBy: duration)
            if wrapped < 0 {
                wrapped += duration
            }
            if wrapped >= duration {
                wrapped = 0
            }
            return wrapped
        } else {
            return min(rawSeconds, duration)
        }
    }

    public func seek(
        toSeconds seconds: Double,
        toleranceSeconds: Double = 0.02,
        skippingPendingSeek: Bool = false,
        completion: (@Sendable (Bool) -> Void)? = nil
    ) {
        let clampedRaw = seconds.isFinite ? max(0, seconds) : 0
        let knownDuration = durationSeconds
        let target = normalizedTargetSeconds(for: clampedRaw)
        let safeTolerance = toleranceSeconds.isFinite ? max(0, toleranceSeconds) : 0

        lock.lock()
        // A periodic drift check must never cancel the decoder's pending seek.
        // Explicit transport commands can still supersede one immediately.
        if skippingPendingSeek && (_isSeekInFlight || _pendingDeferredSeek != nil) {
            lock.unlock()
            completion?(false)
            return
        }
        let p = player
        let itemReady = p?.currentItem?.status == .readyToPlay
        _lastRawSeekSeconds = clampedRaw
        _lastSeekTargetSeconds = target
        _needsSeekFrameRefresh = true
        _isSeekInFlight = (p != nil)
        _seekGeneration &+= 1
        let generation = _seekGeneration
        if p != nil && (!itemReady || knownDuration == nil) {
            _pendingDeferredSeek = (rawSeconds: clampedRaw, toleranceSeconds: safeTolerance)
        } else {
            _pendingDeferredSeek = nil
        }
        lock.unlock()

        guard let p else {
            completion?(false)
            return
        }

        let cmTime = CMTime(seconds: target, preferredTimescale: 600)
        let tolerance = CMTime(seconds: safeTolerance, preferredTimescale: 600)
        p.seek(to: cmTime, toleranceBefore: tolerance, toleranceAfter: tolerance) { [weak self, weak p] finished in
            if let self, let activePlayer = p {
                self.lock.lock()
                if self.player === activePlayer && self._seekGeneration == generation {
                    self._isSeekInFlight = false
                    self._needsSeekFrameRefresh = true
                }
                self.lock.unlock()
            }
            completion?(finished)
        }
    }

    public func stop() {
        lock.lock()
        let oldObserver = loopObserver
        let oldStatusObservation = itemStatusObservation
        let oldPlayer = player
        let cache = textureCache
        loopObserver = nil
        itemStatusObservation = nil
        player = nil
        videoOutput = nil
        currentCVTexture = nil
        currentTexture = nil
        _loadedURL = nil
        _isPaused = false
        _loopEnabled = true
        _lastSeekTargetSeconds = nil
        _lastRawSeekSeconds = nil
        _pendingDeferredSeek = nil
        _cachedDurationSeconds = nil
        _needsSeekFrameRefresh = false
        _isSeekInFlight = false
        _seekGeneration &+= 1
        lock.unlock()

        oldStatusObservation?.invalidate()
        if let oldObserver {
            NotificationCenter.default.removeObserver(oldObserver)
        }
        oldPlayer?.pause()
        if let cache {
            CVMetalTextureCacheFlush(cache, 0)
        }
    }

    /// Returns the newest BGRA Metal texture for the given host time, or the last decoded frame.
    public func currentMetalTexture(
        for hostTime: CFTimeInterval = CACurrentMediaTime(),
        preferredItemTime: CMTime? = nil
    ) -> MTLTexture? {
        lock.lock()
        let activePlayer = player
        let output = videoOutput
        let cache = textureCache
        let fallback = currentTexture
        let paused = _isPaused
        let needsSeekRefresh = _needsSeekFrameRefresh
        lock.unlock()

        guard let output, let cache else {
            return fallback
        }

        var candidateTimes: [CMTime] = []
        if let preferredItemTime, preferredItemTime.isValid, preferredItemTime.isNumeric {
            candidateTimes.append(preferredItemTime)
        }
        let hostItemTime = output.itemTime(forHostTime: hostTime)
        if paused || needsSeekRefresh || preferredItemTime != nil {
            if let playerTime = activePlayer?.currentTime(), playerTime.isValid, playerTime.isNumeric {
                candidateTimes.append(playerTime)
            }
            if hostItemTime.isValid, hostItemTime.isNumeric {
                candidateTimes.append(hostItemTime)
            }
        } else if hostItemTime.isValid, hostItemTime.isNumeric {
            candidateTimes.append(hostItemTime)
        }

        var pixelBuffer: CVPixelBuffer?
        for time in candidateTimes {
            if output.hasNewPixelBuffer(forItemTime: time),
               let copied = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) {
                pixelBuffer = copied
                break
            }
        }

        if pixelBuffer == nil && (preferredItemTime != nil || needsSeekRefresh || fallback == nil) {
            for time in candidateTimes {
                if let copied = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) {
                    pixelBuffer = copied
                    break
                }
            }
        }

        guard let pixelBuffer else {
            return fallback
        }

        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        guard width > 0, height > 0 else { return fallback }

        var cvTexture: CVMetalTexture?
        let status = CVMetalTextureCacheCreateTextureFromImage(
            kCFAllocatorDefault,
            cache,
            pixelBuffer,
            nil,
            .bgra8Unorm,
            width,
            height,
            0,
            &cvTexture
        )
        guard status == kCVReturnSuccess,
              let cvTexture,
              let mtlTexture = CVMetalTextureGetTexture(cvTexture) else {
            return fallback
        }

        lock.lock()
        // Only store if this output is still the active one (not stopped/replaced mid-copy).
        // Do not clear `_needsSeekFrameRefresh` while a seek is still in flight so the
        // post-seek decoded frame is guaranteed to be copied on the next draw pass.
        if videoOutput === output {
            currentCVTexture = cvTexture
            currentTexture = mtlTexture
            if !_isSeekInFlight {
                _needsSeekFrameRefresh = false
            }
        }
        let result = currentTexture
        lock.unlock()

        return result
    }
}
