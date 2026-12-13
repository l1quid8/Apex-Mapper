import AVFoundation
import CoreVideo
import Foundation

/// Clean-room procedural `.mp4` generator using `AVAssetWriter`.
/// Produces a compact looping H.264 clip on disk so live `AVPlayer` + `CVMetalTextureCache`
/// video playback can be tested and demonstrated without bundling third-party media binaries.
public enum SampleVideoGenerator {
    public enum GeneratorError: Error, LocalizedError {
        case cannotStartWriting(Error?)
        case pixelBufferPoolUnavailable
        case pixelBufferCreationFailed
        case writingFailed(Error?)

        public var errorDescription: String? {
            switch self {
            case .cannotStartWriting(let err):
                return "Could not start video writer: \(err?.localizedDescription ?? "unknown error")"
            case .pixelBufferPoolUnavailable:
                return "Pixel buffer pool was unavailable."
            case .pixelBufferCreationFailed:
                return "Failed to allocate video frame buffer."
            case .writingFailed(let err):
                return "Failed to finalize generated video: \(err?.localizedDescription ?? "unknown error")"
            }
        }
    }

    /// Generates a looping synthetic H.264 `.mp4` clip at `outputURL`.
    public static func generateLoopClip(
        at outputURL: URL,
        width: Int = 256,
        height: Int = 256,
        fps: Int32 = 30,
        frameCount: Int = 60
    ) throws {
        let fm = FileManager.default
        let parent = outputURL.deletingLastPathComponent()
        try fm.createDirectory(at: parent, withIntermediateDirectories: true)
        if fm.fileExists(atPath: outputURL.path) {
            try fm.removeItem(at: outputURL)
        }

        let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        input.expectsMediaDataInRealTime = false

        let pixelAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: pixelAttributes
        )
        writer.add(input)

        guard writer.startWriting() else {
            throw GeneratorError.cannotStartWriting(writer.error)
        }
        writer.startSession(atSourceTime: .zero)

        guard let pool = adaptor.pixelBufferPool else {
            writer.cancelWriting()
            throw GeneratorError.pixelBufferPoolUnavailable
        }

        let total = max(frameCount, 1)
        for frameIdx in 0..<total {
            while !input.isReadyForMoreMediaData {
                Thread.sleep(forTimeInterval: 0.002)
            }

            var buffer: CVPixelBuffer?
            let status = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer)
            guard status == kCVReturnSuccess, let pixelBuffer = buffer else {
                writer.cancelWriting()
                throw GeneratorError.pixelBufferCreationFailed
            }

            let phase = Float(frameIdx) / Float(total)
            fillDemoFrame(pixelBuffer, width: width, height: height, phase: phase)

            let pts = CMTime(value: CMTimeValue(frameIdx), timescale: fps)
            if !adaptor.append(pixelBuffer, withPresentationTime: pts) {
                writer.cancelWriting()
                throw GeneratorError.writingFailed(writer.error)
            }
        }

        input.markAsFinished()
        let semaphore = DispatchSemaphore(value: 0)
        writer.finishWriting {
            semaphore.signal()
        }
        semaphore.wait()

        guard writer.status == .completed else {
            throw GeneratorError.writingFailed(writer.error)
        }
    }

    /// Renders a clean, seamlessly looping neon pulse + diagonal stripe pattern in BGRA.
    private static func fillDemoFrame(_ pixelBuffer: CVPixelBuffer, width: Int, height: Int, phase: Float) {
        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

        guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else { return }
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
        let twoPi: Float = .pi * 2.0
        let angle = phase * twoPi
        let invW = 1.0 / Float(max(width, 1))
        let invH = 1.0 / Float(max(height, 1))

        for y in 0..<height {
            let row = base.advanced(by: y * bytesPerRow).assumingMemoryBound(to: UInt8.self)
            let v = Float(y) * invH
            let dy = v - 0.5
            for x in 0..<width {
                let u = Float(x) * invW
                let dx = u - 0.5
                let r = sqrtf(dx * dx + dy * dy)

                let ring = 0.5 + 0.5 * sinf(r * 24.0 - angle * 2.0)
                let wave = 0.5 + 0.5 * sinf((u + v) * twoPi * 2.0 + angle)
                let stripe = 0.5 + 0.5 * cosf((u - v) * twoPi * 3.0 - angle)

                let red = UInt8(clamping: Int((0.15 + 0.85 * wave * (0.4 + 0.6 * ring)) * 255.0))
                let green = UInt8(clamping: Int((0.20 + 0.78 * ring * (0.5 + 0.5 * stripe)) * 255.0))
                let blue = UInt8(clamping: Int((0.35 + 0.65 * stripe) * 255.0))

                let offset = x * 4
                row[offset + 0] = blue
                row[offset + 1] = green
                row[offset + 2] = red
                row[offset + 3] = 255
            }
        }
    }
}
