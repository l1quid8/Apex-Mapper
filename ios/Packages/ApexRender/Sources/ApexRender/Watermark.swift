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
