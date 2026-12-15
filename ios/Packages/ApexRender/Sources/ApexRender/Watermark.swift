import Foundation
import simd

/// The free-tier watermark: the Apex Mapper mark drawn inside every mapped shape's own UV space, so it
/// lands on the physical surface with the content. It drifts on a slow path so no fixed spot can be
/// masked or aimed off the wall. See `docs/paywall.md`.
public struct WatermarkStyle: Equatable, Hashable, Sendable {
    public var isEnabled: Bool
    /// How strongly the mark covers the content, 0...1.
    public var opacity: Float
    /// Mark width as a fraction of the shape's shorter side in output pixels.
    public var sizeFraction: Float

    public init(isEnabled: Bool, opacity: Float = 0.7, sizeFraction: Float = 0.24) {
        self.isEnabled = isEnabled
        self.opacity = opacity
        self.sizeFraction = sizeFraction
    }

    public static let off = WatermarkStyle(isEnabled: false)
    public static let standard = WatermarkStyle(isEnabled: true)

    /// Shape-local UV centre of the mark `time` seconds into the drift. Every shape uses the same point.
    /// Stays within 0.22...0.78 on both axes and never repeats a position within a few minutes.
    public static func driftCenter(at time: Double) -> SIMD2<Float> {
        let x = 0.5 + 0.28 * sin(2 * Double.pi * time / 47)
        let y = 0.5 + 0.28 * sin(2 * Double.pi * time / 31 + 1.3)
        return SIMD2(Float(x), Float(y))
    }
}

/// GPU uniform buffer for the watermark at fragment `buffer(1)` of both warp shaders.
/// Byte layout matches `WatermarkUniforms` in `ApexShaders.metal` (32 bytes).
public struct WatermarkUniforms: Equatable, Sendable {
    /// Mark rect in shape UV: x, y, w, h.
    public var rect: SIMD4<Float>
    public var opacity: Float
    /// 0 = off, 1 = on.
    public var enabled: Float
    /// Mip level of the mark for its size on the target.
    public var lod: Float
    public var pad: Float

    public init(rect: SIMD4<Float> = .zero, opacity: Float = 0, enabled: Float = 0, lod: Float = 0) {
        self.rect = rect
        self.opacity = opacity
        self.enabled = enabled
        self.lod = lod
        self.pad = 0
    }

    public static let off = WatermarkUniforms()
}

extension WatermarkStyle {
    /// Uniforms for one shape whose bounding box on the target is `shapePixelSize`.
    /// The mark is `sizeFraction` of the shorter side, so it stays square on the wall.
    /// `markTexels` is the mark texture's width, used to pick the mip level.
    func uniforms(center: SIMD2<Float>, shapePixelSize: SIMD2<Float>, markTexels: Float = 256) -> WatermarkUniforms {
        guard isEnabled, shapePixelSize.x >= 1, shapePixelSize.y >= 1 else { return .off }
        let side = sizeFraction * min(shapePixelSize.x, shapePixelSize.y)
        let size = SIMD2<Float>(side / shapePixelSize.x, side / shapePixelSize.y)
        let origin = center - size * 0.5
        return WatermarkUniforms(
            rect: SIMD4<Float>(origin.x, origin.y, size.x, size.y),
            opacity: opacity,
            enabled: 1,
            lod: max(0, log2(markTexels / max(side, 1)))
        )
    }
}
