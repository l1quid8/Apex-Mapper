import Foundation
import simd
import ApexCore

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

/// Where the mark may sit on a planar cutout (a shape with a custom contour). Its UVs span the
/// bounding box, so on a concave outline like a door frame or an L the middle of the box is a hole.
/// Instead of the fixed drift, the mark steps between points on the content, picked by area, and is
/// shrunk where needed so the whole square stays inside the outline.
struct CutoutWatermarkPlan: Equatable {
    /// Candidate mark centres in shape UV.
    let centers: [SIMD2<Float>]
    /// Running sum of candidate areas, for an area-weighted pick.
    let cumulativeWeights: [Float]
    /// Mark size in shape UV.
    let rectSize: SIMD2<Float>
    /// Mark side in target pixels.
    let sidePixels: Float

    static let stepSeconds = 3.0

    /// `nil` unless `vertices` is a planar cutout mesh (`shape.y == 1`).
    init?(vertices: [WarpMeshVertex], renderSize: SIMD2<Float>, sizeFraction: Float) {
        guard vertices.count >= 3, vertices.count % 3 == 0, vertices[0].shape.y > 0.5 else { return nil }
        var lo = SIMD2<Float>(repeating: .greatestFiniteMagnitude)
        var hi = SIMD2<Float>(repeating: -.greatestFiniteMagnitude)
        for v in vertices {
            lo = simd_min(lo, v.position * renderSize)
            hi = simd_max(hi, v.position * renderSize)
        }
        let box = hi - lo
        let shortSide = min(box.x, box.y)
        guard shortSide >= 1 else { return nil }

        // Outline distance (`shape.x`) is in bounding-box units, so in pixels it is at least
        // `shape.x * shortSide`. Each candidate keeps the smallest distance of its corners.
        var triangles: [(center: SIMD2<Float>, radius: Float, area: Float)] = []
        var uvPerPixel: simd_float2x2?
        triangles.reserveCapacity(vertices.count / 3)
        for i in stride(from: 0, to: vertices.count, by: 3) {
            let a = vertices[i], b = vertices[i + 1], c = vertices[i + 2]
            let e1 = (b.position - a.position) * renderSize
            let e2 = (c.position - a.position) * renderSize
            let area = abs(e1.x * e2.y - e1.y * e2.x) * 0.5
            guard area > 1e-4 else { continue }
            if uvPerPixel == nil {
                // UV is linear in position on a cutout (flip and rotate included).
                let px = simd_float2x2(columns: (e1, e2))
                let uv = simd_float2x2(columns: (b.uv - a.uv, c.uv - a.uv))
                uvPerPixel = uv * px.inverse
            }
            let radius = min(a.shape.x, b.shape.x, c.shape.x) * shortSide
            triangles.append(((a.uv + b.uv + c.uv) / 3, radius, area))
        }
        guard let uvPerPixel, let maxRadius = triangles.map(\.radius).max(), maxRadius > 0 else { return nil }

        // A square of side s fits inside the outline where the outline is at least s / sqrt(2) away.
        let standardSide = sizeFraction * shortSide
        let needed = min(standardSide / Float(2).squareRoot(), 0.6 * maxRadius)
        var centers: [SIMD2<Float>] = []
        var weights: [Float] = []
        var total: Float = 0
        for t in triangles where t.radius >= needed {
            total += t.area
            centers.append(t.center)
            weights.append(total)
        }
        guard !centers.isEmpty else { return nil }
        let side = needed * Float(2).squareRoot()
        let a = uvPerPixel
        self.centers = centers
        self.cumulativeWeights = weights
        self.sidePixels = side
        self.rectSize = SIMD2<Float>(
            (abs(a.columns.0.x) + abs(a.columns.1.x)) * side,
            (abs(a.columns.0.y) + abs(a.columns.1.y)) * side
        )
    }

    /// Mark centre in shape UV `time` seconds in. Steps to a new area-weighted point every few seconds.
    func center(at time: Double) -> SIMD2<Float> {
        let step = UInt64(bitPattern: Int64(floor(max(time, 0) / Self.stepSeconds)))
        // SplitMix64, so neighbouring steps land far apart.
        var z = step &+ 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z ^= z >> 31
        let pick = Float(Double(z >> 11) / Double(1 << 53)) * (cumulativeWeights.last ?? 0)
        var low = 0
        var high = cumulativeWeights.count - 1
        while low < high {
            let mid = (low + high) / 2
            if cumulativeWeights[mid] < pick { low = mid + 1 } else { high = mid }
        }
        return centers[low]
    }
}

extension WatermarkStyle {
    /// Uniforms for a planar cutout shape, `time` seconds into the drift.
    func uniforms(plan: CutoutWatermarkPlan, time: Double, markTexels: Float = 256) -> WatermarkUniforms {
        guard isEnabled else { return .off }
        let origin = plan.center(at: time) - plan.rectSize * 0.5
        return WatermarkUniforms(
            rect: SIMD4<Float>(origin.x, origin.y, plan.rectSize.x, plan.rectSize.y),
            opacity: opacity,
            enabled: 1,
            lod: max(0, log2(markTexels / max(plan.sidePixels, 1)))
        )
    }
}
