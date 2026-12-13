import Foundation
import CoreGraphics
import CryptoKit
import Metal
import ApexCore
import ApexMedia
#if canImport(UIKit)
import UIKit
#endif

/// Request describing an offscreen Metal thumbnail to render and cache.
public enum ThumbnailRequest: Hashable, Sendable {
    case document(MappingDocument, elapsed: Float = 0.5)
    case scene(ShowScene, mapping: MappingSection, elapsed: Float = 0.5)
    case slot(VisualSlot, elapsed: Float = 0.5)
    case source(VisualInput, elapsed: Float = 0.5)
    case fxPreview(input: VisualInput, cropRect: NormalizedRect = .unit, fx: FXItem, elapsed: Float = 0.5)
}

/// Dedicated offscreen Metal thumbnail service for Preset Gallery, Scene Browser, Play slot rail,
/// Visual Browser cards, and Add Effect preview cards.
///
/// Owns a private `ApexMetalRenderer` (never sharing the live editor or projector renderer) and
/// serializes all GPU work on a dedicated background queue with bounded in-memory caching.
public final class ThumbnailRenderer: @unchecked Sendable {
    public static let shared: ThumbnailRenderer? = MTLCreateSystemDefaultDevice().flatMap { ThumbnailRenderer(device: $0) }

    private final class CachedThumbnailBox: NSObject {
        let image: CGImage

        init(_ image: CGImage) {
            self.image = image
        }
    }

    private struct RenderPlan: Sendable {
        let kindTag: String
        let document: MappingDocument
        let elapsed: Float
        let aspectRatio: Double?
    }

    private struct CacheKeyPayload: Encodable {
        let kind: String
        let mapping: MappingSection
        let play: PlaySection
        let elapsedBits: UInt32
        let pixelWidth: Int
        let pixelHeight: Int
    }

    private static let unitQuadID = "apex-thumbnail-unit-quad"
    private static let syntheticSlotID = "apex-thumbnail-slot"
    private static let unitQuad = WarpView(
        warpID: unitQuadID,
        kind: .quad,
        points: [
            NormalizedPoint(x: 0, y: 0),
            NormalizedPoint(x: 1, y: 0),
            NormalizedPoint(x: 1, y: 1),
            NormalizedPoint(x: 0, y: 1)
        ],
        isVisible: true,
        isSelected: false
    )

    private let device: MTLDevice
    private let mediaStore: MediaAssetStore
    private let renderer: ApexMetalRenderer
    private let renderQueue = DispatchQueue(label: "com.apexmapper.thumbnail-renderer", qos: .userInitiated)
    private let cache = NSCache<NSString, CachedThumbnailBox>()
    private let renderCountLock = NSLock()
    private var _renderCount: Int = 0

    public init?(
        device: MTLDevice,
        mediaStore: MediaAssetStore = .shared,
        countLimit: Int = 128,
        totalCostLimit: Int = 24 * 1024 * 1024
    ) {
        guard let privateRenderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            return nil
        }
        self.device = device
        self.mediaStore = mediaStore
        self.renderer = privateRenderer
        self.cache.countLimit = max(0, countLimit)
        self.cache.totalCostLimit = max(0, totalCostLimit)
    }

    public func cgImage(for request: ThumbnailRequest, size: CGSize) async -> CGImage? {
        let rawWidth = size.width.isFinite ? Int(size.width.rounded()) : 16
        let rawHeight = size.height.isFinite ? Int(size.height.rounded()) : 16
        let pixelWidth = min(max(rawWidth, 16), 1024)
        let pixelHeight = min(max(rawHeight, 16), 1024)

        let plan = Self.makeRenderPlan(for: request)
        let cacheKeyString = Self.makeCacheKey(plan: plan, pixelWidth: pixelWidth, pixelHeight: pixelHeight)
        let cacheKey = cacheKeyString as NSString

        if let cached = cache.object(forKey: cacheKey) {
            return cached.image
        }

        return await withCheckedContinuation { continuation in
            renderQueue.async { [weak self] in
                guard let self else {
                    continuation.resume(returning: nil)
                    return
                }

                let key = cacheKeyString as NSString
                if let cached = self.cache.object(forKey: key) {
                    continuation.resume(returning: cached.image)
                    return
                }

                let image = self.renderSynchronously(
                    plan: plan,
                    pixelWidth: pixelWidth,
                    pixelHeight: pixelHeight
                )
                if let image {
                    let cost = pixelWidth * pixelHeight * 4
                    self.cache.setObject(CachedThumbnailBox(image), forKey: key, cost: cost)
                }
                continuation.resume(returning: image)
            }
        }
    }

    #if canImport(UIKit)
    public func image(for request: ThumbnailRequest, size: CGSize) async -> UIImage? {
        guard let cg = await cgImage(for: request, size: size) else { return nil }
        return UIImage(cgImage: cg)
    }
    #endif

    public func clearCache() {
        cache.removeAllObjects()
    }

    public var renderCount: Int {
        renderCountLock.lock()
        defer { renderCountLock.unlock() }
        return _renderCount
    }

    // MARK: - Plan Construction & Cache Keys

    private static func makeRenderPlan(for request: ThumbnailRequest) -> RenderPlan {
        switch request {
        case .document(let document, let elapsed):
            return RenderPlan(
                kindTag: "document",
                document: document,
                elapsed: sanitizeElapsed(elapsed),
                aspectRatio: document.mapping.projection.aspect.ratio
            )

        case .scene(let scene, let mapping, let elapsed):
            let doc = MappingDocument(
                name: "Thumbnail",
                createdAt: "",
                updatedAt: "",
                lastMode: "play",
                mapping: mapping,
                play: PlaySection(activeSlotIndex: scene.clampedActiveSlotIndex, slots: scene.slots)
            )
            return RenderPlan(
                kindTag: "scene",
                document: doc,
                elapsed: sanitizeElapsed(elapsed),
                aspectRatio: mapping.projection.aspect.ratio
            )

        case .slot(let slot, let elapsed):
            var adjusted = slot
            adjusted.selectedWarpIDs = [unitQuadID]
            adjusted.isVisible = true
            let safeOpacity = slot.opacity.isFinite ? max(slot.opacity, 0.25) : 1.0
            adjusted.opacity = min(safeOpacity, 1.0)
            adjusted.maskWarpIDs = []
            let doc = makeUnitDocument(slot: adjusted)
            return RenderPlan(
                kindTag: "slot",
                document: doc,
                elapsed: sanitizeElapsed(elapsed),
                aspectRatio: nil
            )

        case .source(let input, let elapsed):
            let slot = VisualSlot(
                slotID: syntheticSlotID,
                name: "Source",
                input: input,
                cropRect: .unit,
                opacity: 1.0,
                selectedWarpIDs: [unitQuadID],
                maskWarpIDs: [],
                fxStack: [],
                fxCropSplitIndex: 0
            )
            let doc = makeUnitDocument(slot: slot)
            return RenderPlan(
                kindTag: "source",
                document: doc,
                elapsed: sanitizeElapsed(elapsed),
                aspectRatio: nil
            )

        case .fxPreview(let input, let cropRect, let fx, let elapsed):
            let slot = VisualSlot(
                slotID: syntheticSlotID,
                name: "FX Preview",
                input: input,
                cropRect: cropRect,
                opacity: 1.0,
                selectedWarpIDs: [unitQuadID],
                maskWarpIDs: [],
                fxStack: [fx],
                fxCropSplitIndex: 0
            )
            let doc = makeUnitDocument(slot: slot)
            return RenderPlan(
                kindTag: "fxPreview",
                document: doc,
                elapsed: sanitizeElapsed(elapsed),
                aspectRatio: nil
            )
        }
    }

    private static func makeUnitDocument(slot: VisualSlot) -> MappingDocument {
        MappingDocument(
            name: "Thumbnail",
            createdAt: "",
            updatedAt: "",
            lastMode: "play",
            mapping: MappingSection(
                canvasRect: .unit,
                warpViews: [unitQuad],
                projection: ProjectionSettings(aspect: .display)
            ),
            play: PlaySection(activeSlotIndex: 0, slots: [slot])
        )
    }

    private static func sanitizeElapsed(_ value: Float) -> Float {
        (value.isFinite && value > 0) ? value : 0
    }

    private static func makeCacheKey(plan: RenderPlan, pixelWidth: Int, pixelHeight: Int) -> String {
        let payload = CacheKeyPayload(
            kind: plan.kindTag,
            mapping: plan.document.mapping,
            play: plan.document.play,
            elapsedBits: plan.elapsed.bitPattern,
            pixelWidth: pixelWidth,
            pixelHeight: pixelHeight
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        if let data = try? encoder.encode(payload) {
            let digest = SHA256.hash(data: data)
            return digest.map { String(format: "%02x", $0) }.joined()
        }
        return "\(plan.kindTag)|\(pixelWidth)x\(pixelHeight)|\(plan.elapsed.bitPattern)|\(String(describing: plan.document.mapping))|\(String(describing: plan.document.play))"
    }

    // MARK: - Offscreen Metal Rendering (renderQueue only)

    private func renderSynchronously(
        plan: RenderPlan,
        pixelWidth: Int,
        pixelHeight: Int
    ) -> CGImage? {
        guard let targetTexture = makeRenderTargetTexture(width: pixelWidth, height: pixelHeight),
              let stencilTexture = makeStencilTexture(width: pixelWidth, height: pixelHeight) else {
            return nil
        }

        let batches = RenderSceneBuilder.buildBatches(document: plan.document, selectedWarpID: nil)
        let pixelSize = CGSize(width: pixelWidth, height: pixelHeight)

        var slotInputsByID: [String: VisualInput] = [:]
        for slot in plan.document.play.slots where slotInputsByID[slot.slotID] == nil {
            slotInputsByID[slot.slotID] = slot.input
        }

        var videoTexturesBySlotID: [String: MTLTexture] = [:]
        var videoTexturesByInput: [VisualInput: MTLTexture] = [:]
        for batch in batches {
            guard case .video(let name, let ext, _) = batch.source else { continue }
            let input = slotInputsByID[batch.slotID] ?? VisualInput(kind: .video, name: name, ext: ext)
            if let existing = videoTexturesByInput[input] {
                videoTexturesBySlotID[batch.slotID] = existing
                continue
            }
            if let stillImage = mediaStore.extractVideoStillFrame(
                for: input,
                atSeconds: Double(plan.elapsed),
                maximumSize: pixelSize
            ),
               let texture = makeTexture(from: stillImage) {
                videoTexturesByInput[input] = texture
                videoTexturesBySlotID[batch.slotID] = texture
            } else {
                // Let the next request retry if media is imported or becomes available later.
                return nil
            }
        }

        let completed = renderer.renderOffscreen(
            batches: batches,
            targetTexture: targetTexture,
            stencilTexture: stencilTexture,
            elapsed: plan.elapsed,
            projection: RenderProjectionConfig(
                aspectRatio: plan.aspectRatio,
                showsTestPattern: false
            ),
            externalTextureForSlot: { batch in
                videoTexturesBySlotID[batch.slotID]
            }
        )
        guard completed else { return nil }

        renderCountLock.lock()
        _renderCount += 1
        renderCountLock.unlock()

        return makeCGImage(from: targetTexture)
    }

    private func makeRenderTargetTexture(width: Int, height: Int) -> MTLTexture? {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .shared
        return device.makeTexture(descriptor: desc)
    }

    private func makeStencilTexture(width: Int, height: Int) -> MTLTexture? {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .stencil8,
            width: width,
            height: height,
            mipmapped: false
        )
        desc.usage = [.renderTarget]
        desc.storageMode = .private
        return device.makeTexture(descriptor: desc)
    }

    private func makeTexture(from cgImage: CGImage) -> MTLTexture? {
        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0 else { return nil }

        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

        let drew: Bool = pixels.withUnsafeMutableBytes { rawBuffer in
            guard let baseAddress = rawBuffer.baseAddress,
                  let context = CGContext(
                    data: baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: bytesPerRow,
                    space: colorSpace,
                    bitmapInfo: bitmapInfo
                  ) else {
                return false
            }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drew else { return nil }

        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )
        desc.usage = [.shaderRead]
        desc.storageMode = .shared
        guard let texture = device.makeTexture(descriptor: desc) else { return nil }
        texture.replace(
            region: MTLRegionMake2D(0, 0, width, height),
            mipmapLevel: 0,
            withBytes: pixels,
            bytesPerRow: bytesPerRow
        )
        return texture
    }

    private func makeCGImage(from texture: MTLTexture) -> CGImage? {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }

        let bytesPerRow = width * 4
        let byteCount = bytesPerRow * height
        var data = Data(count: byteCount)
        data.withUnsafeMutableBytes { rawBuffer in
            guard let baseAddress = rawBuffer.baseAddress else { return }
            texture.getBytes(
                baseAddress,
                bytesPerRow: bytesPerRow,
                from: MTLRegionMake2D(0, 0, width, height),
                mipmapLevel: 0
            )
        }

        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(
            rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        )
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
    }
}
