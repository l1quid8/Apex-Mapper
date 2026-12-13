import Foundation
import CoreGraphics

/// Shape of the projected picture on the external display, stored on the document so a project
/// keeps its framing when moved to another rig.
public enum CanvasAspect: Equatable, Hashable, Sendable, Codable, CaseIterable, Identifiable {
    /// 16:9 output, the default and the shape of every built-in preset.
    case widescreen
    /// 4:3 output.
    case standard
    /// 1:1 square output.
    case square
    /// Fill whatever the attached display is, adapting to the hardware's native shape.
    case display

    public var id: String { rawValue }

    public var rawValue: String {
        switch self {
        case .widescreen: return "16:9"
        case .standard: return "4:3"
        case .square: return "1:1"
        case .display: return "display"
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "4:3": self = .standard
        case "1:1": self = .square
        case "display": self = .display
        default: self = .widescreen
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    /// Width divided by height, or `nil` when the aspect follows the attached display.
    public var ratio: Double? {
        switch self {
        case .widescreen: return 16.0 / 9.0
        case .standard: return 4.0 / 3.0
        case .square: return 1.0
        case .display: return nil
        }
    }

    public var displayName: String {
        switch self {
        case .widescreen: return "16:9"
        case .standard: return "4:3"
        case .square: return "1:1"
        case .display: return "Fill"
        }
    }
}

/// Projector output configuration saved with the document (`mapping.projection`).
///
/// Every field decodes with a default so older `.mapping.json` files keep loading unchanged.
public struct ProjectionSettings: Equatable, Hashable, Sendable, Codable {
    public var aspect: CanvasAspect
    /// Throws a calibration grid and crosshair instead of project content.
    public var showsTestPattern: Bool
    public var extraFields: [String: JSONValue]

    public init(
        aspect: CanvasAspect = .widescreen,
        showsTestPattern: Bool = false,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.aspect = aspect
        self.showsTestPattern = showsTestPattern
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = ["aspect", "showsTestPattern"]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.aspect = try container.decodeIfPresent(CanvasAspect.self, forKey: DynamicCodingKey("aspect")) ?? .widescreen
        self.showsTestPattern = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("showsTestPattern")) ?? false
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(aspect, forKey: DynamicCodingKey("aspect"))
        try container.encode(showsTestPattern, forKey: DynamicCodingKey("showsTestPattern"))
        try container.encodeUnknownFields(extraFields)
    }
}

/// Pure geometry for placing the mapping canvas inside a display and keeping quads on it.
public enum ProjectionGeometry {
    /// Centred rectangle with the requested aspect ratio, letterboxed or pillarboxed inside `bounds`.
    ///
    /// A `nil` ratio fills `bounds` exactly. Non-finite or non-positive input returns `.zero`.
    public static func fittedRect(in bounds: CGSize, aspectRatio: Double?) -> CGRect {
        let width = Double(bounds.width)
        let height = Double(bounds.height)
        guard width.isFinite, height.isFinite, width > 0, height > 0 else { return .zero }
        guard let ratio = aspectRatio else {
            return CGRect(x: 0, y: 0, width: width, height: height)
        }
        guard ratio.isFinite, ratio > 0 else { return .zero }

        var outWidth = width
        var outHeight = width / ratio
        if outHeight > height {
            outHeight = height
            outWidth = height * ratio
        }
        return CGRect(
            x: (width - outWidth) * 0.5,
            y: (height - outHeight) * 0.5,
            width: outWidth,
            height: outHeight
        )
    }

    /// Same fit as `fittedRect(in:aspectRatio:)` expressed in normalized `[0, 1]` proportions of `bounds`.
    public static func fittedUnitRect(in bounds: CGSize, aspectRatio: Double?) -> NormalizedRect {
        let rect = fittedRect(in: bounds, aspectRatio: aspectRatio)
        guard rect.width > 0, rect.height > 0, bounds.width > 0, bounds.height > 0 else {
            return .unit
        }
        return NormalizedRect(
            x: Double(rect.minX / bounds.width),
            y: Double(rect.minY / bounds.height),
            w: Double(rect.width / bounds.width),
            h: Double(rect.height / bounds.height)
        )
    }

    /// Clamps a normalized point so it stays inside `rect`.
    public static func clamp(_ point: NormalizedPoint, to rect: NormalizedRect) -> NormalizedPoint {
        let safeRect: NormalizedRect
        if rect.x.isFinite, rect.y.isFinite, rect.w.isFinite, rect.h.isFinite, rect.w > 0, rect.h > 0 {
            safeRect = rect
        } else {
            safeRect = .unit
        }
        let xVal = point.x.isFinite ? point.x : safeRect.midX
        let yVal = point.y.isFinite ? point.y : safeRect.midY
        return NormalizedPoint(
            x: min(max(xVal, safeRect.minX), safeRect.maxX),
            y: min(max(yVal, safeRect.minY), safeRect.maxY)
        )
    }

    /// Clamps a rigid translation `(deltaX, deltaY)` so every corner in `points` stays inside `rect`
    /// without distorting the shape.
    ///
    /// If the shape spans wider or taller than `rect` on an axis, movement on that axis is locked to `0`.
    public static func clampedTranslation(
        points: [NormalizedPoint],
        deltaX: Double,
        deltaY: Double,
        to rect: NormalizedRect
    ) -> (deltaX: Double, deltaY: Double) {
        guard !points.isEmpty,
              rect.x.isFinite, rect.y.isFinite, rect.w.isFinite, rect.h.isFinite,
              rect.w > 0, rect.h > 0 else {
            return (0, 0)
        }

        let safeDX = deltaX.isFinite ? deltaX : 0
        let safeDY = deltaY.isFinite ? deltaY : 0

        let minX = points.map(\.x).min() ?? rect.minX
        let maxX = points.map(\.x).max() ?? rect.maxX
        let minY = points.map(\.y).min() ?? rect.minY
        let maxY = points.map(\.y).max() ?? rect.maxY

        let dx = clampAxis(delta: safeDX, shapeMin: minX, shapeMax: maxX, boundMin: rect.minX, boundMax: rect.maxX)
        let dy = clampAxis(delta: safeDY, shapeMin: minY, shapeMax: maxY, boundMin: rect.minY, boundMax: rect.maxY)
        return (dx, dy)
    }

    /// Clamps a whole-mapping nudge across all warps so every corner of every warp stays inside `rect`
    /// while preserving their relative alignment.
    public static func clampedWholeMappingTranslation(
        warpViews: [WarpView],
        deltaX: Double,
        deltaY: Double,
        to rect: NormalizedRect
    ) -> (deltaX: Double, deltaY: Double) {
        let allPoints = warpViews.flatMap(\.points)
        return clampedTranslation(points: allPoints, deltaX: deltaX, deltaY: deltaY, to: rect)
    }

    /// Pixel size of the active projected picture inside a display whose resolution is `displayPixelSize`.
    public static func outputPixelSize(displayPixelSize: CGSize, aspectRatio: Double?) -> CGSize {
        let rect = fittedRect(in: displayPixelSize, aspectRatio: aspectRatio)
        return CGSize(width: rect.width.rounded(), height: rect.height.rounded())
    }

    /// Pixel size of the active projected picture given a logical point size and screen scale.
    public static func outputPixelSize(displaySize: CGSize, scale: Double, aspectRatio: Double?) -> CGSize {
        let safeScale = scale.isFinite && scale > 0 ? scale : 1.0
        let pixelBounds = CGSize(
            width: Double(displaySize.width) * safeScale,
            height: Double(displaySize.height) * safeScale
        )
        return outputPixelSize(displayPixelSize: pixelBounds, aspectRatio: aspectRatio)
    }

    private static func clampAxis(
        delta: Double,
        shapeMin: Double,
        shapeMax: Double,
        boundMin: Double,
        boundMax: Double
    ) -> Double {
        let span = shapeMax - shapeMin
        let boundSpan = boundMax - boundMin
        guard span.isFinite, boundSpan.isFinite, span <= boundSpan else {
            return 0
        }
        let low = boundMin - shapeMin
        let high = boundMax - shapeMax
        guard low <= high else { return 0 }

        var clamped = min(max(delta, low), high)
        // Guard against 1-ULP overshoot when adding delta back to shapeMin / shapeMax.
        if shapeMax + clamped > boundMax {
            clamped = clamped.nextDown
        }
        if shapeMin + clamped < boundMin {
            clamped = clamped.nextUp
        }
        if shapeMax + clamped > boundMax || shapeMin + clamped < boundMin {
            return 0
        }
        return clamped.isFinite ? clamped : 0
    }
}
