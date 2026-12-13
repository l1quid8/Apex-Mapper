import AVFoundation
import CryptoKit
import Metal
import MetalKit
import UIKit
import ApexCore
import ApexMedia
import ApexRender

/// Views-side still thumbnail service.
///
/// - Owns a dedicated `ApexMetalRenderer` (never the live editor or projector renderer) with its own
///   idle `SlotVideoPlaybackPool`, so thumbnailing never creates players or disturbs live output.
/// - Renders into its own `.shared` BGRA8 colour target plus a matching `.stencil8` texture (masks need it).
/// - Actor isolation plus a synchronous `renderOffscreen` keeps GPU work strictly serial.
/// - Reads pixels back into a `UIImage` and caches them in a bounded `NSCache` keyed by content hash + pixel size.
/// - Video stills come from `AVAssetImageGenerator`.
actor ThumbnailRenderer: ThumbnailProviding {
    static let shared = ThumbnailRenderer()

    /// Fixed procedural time so shader stills are deterministic and stable between launches.
    private static let stillTime: Float = 1.75
    private static let maxPixelDimension = 1024

    private let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 64
        cache.totalCostLimit = 48 * 1024 * 1024
        return cache
    }()
    private var inFlight: [String: Task<UIImage?, Never>] = [:]

    private var gpu: GPUContext?
    private var gpuUnavailable = false

    private struct GPUContext {
        let device: MTLDevice
        let renderer: ApexMetalRenderer
        let textureLoader: MTKTextureLoader
        var colorTarget: MTLTexture?
        var stencilTarget: MTLTexture?
    }

    init() {}

    // MARK: - ThumbnailProviding

    func thumbnail(for subject: ThumbnailSubject, pointSize: CGSize, scale: CGFloat) async -> UIImage? {
        let pixelSize = Self.pixelSize(pointSize: pointSize, scale: scale)
        guard pixelSize.width > 0, pixelSize.height > 0 else { return nil }
        let key = Self.cacheKey(for: subject, pixelSize: pixelSize)

        if let cached = cache.object(forKey: key as NSString) {
            return cached
        }
        if let pending = inFlight[key] {
            return await pending.value
        }

        let task = Task<UIImage?, Never> { await self.produce(subject, pixelSize: pixelSize, scale: scale) }
        inFlight[key] = task
        let image = await task.value
        inFlight[key] = nil
        if let image {
            let cost = pixelSize.width * pixelSize.height * 4
            cache.setObject(image, forKey: key as NSString, cost: cost)
        }
        return image
    }

    // MARK: - Production

    private func produce(_ subject: ThumbnailSubject, pixelSize: (width: Int, height: Int), scale: CGFloat) async -> UIImage? {
        switch subject {
        case .shader(let shader):
            guard let unit = HomographySolver.solve(quad: Self.unitQuad) else { return nil }
            let batch = RenderSlotBatch(
                slotID: "thumbnail-\(shader.rawValue)",
                shader: shader,
                cropRect: SIMD4<Float>(0, 0, 1, 1),
                opacity: 1,
                borderGlow: 0,
                quads: [RenderQuadCommand(warpID: "thumbnail", homographyInverse: unit.quadToUnit, isSelected: false)],
                maskQuads: [],
                maskInverse: false
            )
            return render(batches: [batch], pixelSize: pixelSize, scale: scale, aspectRatio: nil, slotTextures: [:])

        case .video(let url):
            let maxSide = CGFloat(max(pixelSize.width, pixelSize.height))
            guard let still = await Self.videoStill(url: url, maxSide: maxSide) else { return nil }
            return UIImage(cgImage: still, scale: scale, orientation: .up)

        case .document(let document):
            let batches = RenderSceneBuilder.buildBatches(document: document)
            // Video-backed slots composite a still frame instead of a live player texture.
            var stills: [String: CGImage] = [:]
            for batch in batches {
                guard case .video(let name, let ext, _) = batch.source,
                      let url = MediaAssetStore.shared.resolveVideoURL(name: name, ext: ext),
                      let still = await Self.videoStill(url: url, maxSide: 512) else { continue }
                stills[batch.slotID] = still
            }
            let slotTextures = makeTextures(from: stills)
            let aspect = document.mapping.projection.aspect.ratio ?? 16.0 / 9.0
            return render(batches: batches, pixelSize: pixelSize, scale: scale, aspectRatio: aspect, slotTextures: slotTextures)
        }
    }

    // MARK: - GPU

    private func ensureGPU() -> Bool {
        if gpu != nil { return true }
        guard !gpuUnavailable,
              let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(
                  device: device,
                  colorPixelFormat: .bgra8Unorm,
                  mode: .externalOutput,
                  videoPool: SlotVideoPlaybackPool(device: device, mediaStore: .shared)
              ) else {
            gpuUnavailable = true
            return false
        }
        gpu = GPUContext(device: device, renderer: renderer, textureLoader: MTKTextureLoader(device: device))
        return true
    }

    /// Reuses the colour and stencil targets while the requested size is unchanged.
    private func targets(width: Int, height: Int) -> (color: MTLTexture, stencil: MTLTexture)? {
        guard var context = gpu else { return nil }
        if let color = context.colorTarget, let stencil = context.stencilTarget,
           color.width == width, color.height == height {
            return (color, stencil)
        }
        let colorDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false
        )
        colorDesc.usage = [.renderTarget, .shaderRead]
        colorDesc.storageMode = .shared

        let stencilDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .stencil8, width: width, height: height, mipmapped: false
        )
        stencilDesc.usage = [.renderTarget]
        stencilDesc.storageMode = .private

        guard let color = context.device.makeTexture(descriptor: colorDesc),
              let stencil = context.device.makeTexture(descriptor: stencilDesc) else {
            return nil
        }
        context.colorTarget = color
        context.stencilTarget = stencil
        gpu = context
        return (color, stencil)
    }

    private func makeTextures(from stills: [String: CGImage]) -> [String: MTLTexture] {
        guard !stills.isEmpty, ensureGPU(), let loader = gpu?.textureLoader else { return [:] }
        let options: [MTKTextureLoader.Option: Any] = [
            .textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue),
            .textureStorageMode: NSNumber(value: MTLStorageMode.private.rawValue),
            .SRGB: NSNumber(value: false),
        ]
        var textures: [String: MTLTexture] = [:]
        for (slotID, image) in stills {
            if let texture = try? loader.newTexture(cgImage: image, options: options) {
                textures[slotID] = texture
            }
        }
        return textures
    }

    private func render(
        batches: [RenderSlotBatch],
        pixelSize: (width: Int, height: Int),
        scale: CGFloat,
        aspectRatio: Double?,
        slotTextures: [String: MTLTexture]
    ) -> UIImage? {
        guard ensureGPU(), let renderer = gpu?.renderer,
              let targets = targets(width: pixelSize.width, height: pixelSize.height) else {
            return nil
        }
        let ok = renderer.renderOffscreen(
            batches: batches,
            targetTexture: targets.color,
            stencilTexture: targets.stencil,
            elapsed: Self.stillTime,
            projection: RenderProjectionConfig(aspectRatio: aspectRatio, showsTestPattern: false),
            externalTextureForSlot: { slotTextures[$0.slotID] }
        )
        guard ok else { return nil }
        return Self.readBack(targets.color, scale: scale)
    }

    private static func readBack(_ texture: MTLTexture, scale: CGFloat) -> UIImage? {
        let width = texture.width
        let height = texture.height
        let bytesPerRow = width * 4
        var bytes = Data(count: bytesPerRow * height)
        bytes.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress else { return }
            texture.getBytes(
                base,
                bytesPerRow: bytesPerRow,
                from: MTLRegionMake2D(0, 0, width, height),
                mipmapLevel: 0
            )
        }
        guard let provider = CGDataProvider(data: bytes as CFData),
              let image = CGImage(
                  width: width,
                  height: height,
                  bitsPerComponent: 8,
                  bitsPerPixel: 32,
                  bytesPerRow: bytesPerRow,
                  space: CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGBitmapInfo(
                      rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipFirst.rawValue
                  ),
                  provider: provider,
                  decode: nil,
                  shouldInterpolate: true,
                  intent: .defaultIntent
              ) else {
            return nil
        }
        return UIImage(cgImage: image, scale: scale, orientation: .up)
    }

    // MARK: - Video stills

    private static func videoStill(url: URL, maxSide: CGFloat) async -> CGImage? {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: maxSide, height: maxSide)
        generator.requestedTimeToleranceBefore = .positiveInfinity
        generator.requestedTimeToleranceAfter = .positiveInfinity

        var time = CMTime.zero
        if let duration = try? await asset.load(.duration), duration.isNumeric, duration.seconds > 0 {
            time = CMTime(seconds: min(1.0, duration.seconds / 2), preferredTimescale: 600)
        }
        return try? await generator.image(at: time).image
    }

    // MARK: - Keys

    private static let unitQuad: [NormalizedPoint] = [
        NormalizedPoint(x: 0, y: 0),
        NormalizedPoint(x: 1, y: 0),
        NormalizedPoint(x: 1, y: 1),
        NormalizedPoint(x: 0, y: 1),
    ]

    private static func pixelSize(pointSize: CGSize, scale: CGFloat) -> (width: Int, height: Int) {
        var width = max(0, pointSize.width * max(scale, 1))
        var height = max(0, pointSize.height * max(scale, 1))
        let longest = max(width, height)
        if longest > CGFloat(maxPixelDimension) {
            let factor = CGFloat(maxPixelDimension) / longest
            width *= factor
            height *= factor
        }
        return (Int(width.rounded()), Int(height.rounded()))
    }

    private static func cacheKey(for subject: ThumbnailSubject, pixelSize: (width: Int, height: Int)) -> String {
        let content: String
        switch subject {
        case .shader(let shader):
            content = "shader:\(shader.rawValue)"
        case .video(let url):
            let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
            let modified = values?.contentModificationDate?.timeIntervalSince1970 ?? 0
            content = "video:\(url.standardizedFileURL.path):\(modified):\(values?.fileSize ?? 0)"
        case .document(let document):
            let data = (try? PresetLoader.encode(document, prettyPrinted: false)) ?? Data()
            let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            content = "document:\(digest)"
        }
        return "\(content)@\(pixelSize.width)x\(pixelSize.height)"
    }
}
