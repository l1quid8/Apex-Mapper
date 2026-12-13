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
    private var currentCVTexture: CVMetalTexture?
    private var currentTexture: MTLTexture?
    private var _loadedURL: URL?
    private var _isPaused: Bool = false
    private var _loopEnabled: Bool = true
    private var _lastSeekTargetSeconds: Double?
    private var _cachedDurationSeconds: Double?
    private var _needsSeekFrameRefresh: Bool = false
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

        lock.lock()
        let oldObserver = loopObserver
        let oldPlayer = player
        let cache = textureCache
        loopObserver = newObserver
        player = newPlayer
        videoOutput = output
        currentCVTexture = nil
        currentTexture = nil
        _loadedURL = url
        _isPaused = !autoplay
        _loopEnabled = loop
        _lastSeekTargetSeconds = 0
        _cachedDurationSeconds = nil
        _needsSeekFrameRefresh = !autoplay
        _loadCount += 1
        lock.unlock()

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
        lock.lock()
        if player === activePlayer {
            _cachedDurationSeconds = seconds
        }
        lock.unlock()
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
            if loopEnabled {
                var wrapped = clamped.truncatingRemainder(dividingBy: duration)
                if wrapped < 0 {
                    wrapped += duration
                }
                if wrapped >= duration {
                    wrapped = 0
                }
                return wrapped
            } else {
                return min(clamped, duration)
            }
        }
        return clamped
    }

    public func seek(
        toSeconds seconds: Double,
        toleranceSeconds: Double = 0.02,
        completion: (@Sendable (Bool) -> Void)? = nil
    ) {
        let target = normalizedTargetSeconds(for: seconds)
        let safeTolerance = toleranceSeconds.isFinite ? max(0, toleranceSeconds) : 0

        lock.lock()
        let p = player
        _lastSeekTargetSeconds = target
        _needsSeekFrameRefresh = true
        lock.unlock()

        guard let p else {
            completion?(false)
            return
        }

        let cmTime = CMTime(seconds: target, preferredTimescale: 600)
        let tolerance = CMTime(seconds: safeTolerance, preferredTimescale: 600)
        p.seek(to: cmTime, toleranceBefore: tolerance, toleranceAfter: tolerance) { finished in
            completion?(finished)
        }
    }

    public func stop() {
        lock.lock()
        let oldObserver = loopObserver
        let oldPlayer = player
        let cache = textureCache
        loopObserver = nil
        player = nil
        videoOutput = nil
        currentCVTexture = nil
        currentTexture = nil
        _loadedURL = nil
        _isPaused = false
        _loopEnabled = true
        _lastSeekTargetSeconds = nil
        _cachedDurationSeconds = nil
        _needsSeekFrameRefresh = false
        lock.unlock()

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
        if videoOutput === output {
            currentCVTexture = cvTexture
            currentTexture = mtlTexture
            _needsSeekFrameRefresh = false
        }
        let result = currentTexture
        lock.unlock()

        return result
    }
}
