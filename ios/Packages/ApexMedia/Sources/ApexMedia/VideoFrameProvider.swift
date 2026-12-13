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

    public var isPaused: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _isPaused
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

    public func load(url: URL, loop: Bool = true) {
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
            ) { [weak newPlayer] _ in
                newPlayer?.seek(to: .zero)
                newPlayer?.play()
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
        _isPaused = false
        _loadCount += 1
        lock.unlock()

        if let oldObserver {
            NotificationCenter.default.removeObserver(oldObserver)
        }
        oldPlayer?.pause()
        if let cache {
            CVMetalTextureCacheFlush(cache, 0)
        }

        newPlayer.play()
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
    public func currentMetalTexture(for hostTime: CFTimeInterval = CACurrentMediaTime()) -> MTLTexture? {
        lock.lock()
        let output = videoOutput
        let cache = textureCache
        let fallback = currentTexture
        lock.unlock()

        guard let output, let cache else {
            return fallback
        }

        let itemTime = output.itemTime(forHostTime: hostTime)
        guard itemTime.isValid,
              output.hasNewPixelBuffer(forItemTime: itemTime),
              let pixelBuffer = output.copyPixelBuffer(forItemTime: itemTime, itemTimeForDisplay: nil) else {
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
        }
        let result = currentTexture
        lock.unlock()

        return result
    }
}
