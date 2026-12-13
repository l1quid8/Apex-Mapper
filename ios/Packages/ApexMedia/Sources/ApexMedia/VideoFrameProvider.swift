import AVFoundation
import CoreVideo
import Metal

/// Lightweight `AVPlayer` + `CVMetalTextureCache` video texture provider scaffold.
/// Designed for M2 video slot playback with looping and zero external SDK dependencies.
public final class VideoFrameProvider {
    private let device: MTLDevice
    private var textureCache: CVMetalTextureCache?
    private var player: AVPlayer?
    private var videoOutput: AVPlayerItemVideoOutput?
    private var loopObserver: NSObjectProtocol?
    private var currentTexture: MTLTexture?

    public private(set) var loadedURL: URL?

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
        stop()
        let item = AVPlayerItem(url: url)
        let pixelAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferMetalCompatibilityKey as String: true
        ]
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes: pixelAttributes)
        item.add(output)

        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        player.actionAtItemEnd = .none

        if loop {
            loopObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak player] _ in
                player?.seek(to: .zero)
                player?.play()
            }
        }

        self.player = player
        self.videoOutput = output
        self.loadedURL = url
        player.play()
    }

    public func play() {
        player?.play()
    }

    public func pause() {
        player?.pause()
    }

    public func stop() {
        if let loopObserver {
            NotificationCenter.default.removeObserver(loopObserver)
            self.loopObserver = nil
        }
        player?.pause()
        player = nil
        videoOutput = nil
        currentTexture = nil
        loadedURL = nil
    }

    /// Returns the newest BGRA Metal texture for the current host time, or the last decoded frame.
    public func currentMetalTexture(for hostTime: CFTimeInterval = CACurrentMediaTime()) -> MTLTexture? {
        guard let output = videoOutput, let cache = textureCache else {
            return currentTexture
        }

        let itemTime = output.itemTime(forHostTime: hostTime)
        guard output.hasNewPixelBuffer(forItemTime: itemTime),
              let pixelBuffer = output.copyPixelBuffer(forItemTime: itemTime, itemTimeForDisplay: nil) else {
            return currentTexture
        }

        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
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
        guard status == kCVReturnSuccess, let cvTexture,
              let mtlTexture = CVMetalTextureGetTexture(cvTexture) else {
            return currentTexture
        }

        currentTexture = mtlTexture
        return mtlTexture
    }
}
