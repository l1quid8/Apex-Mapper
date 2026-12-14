import Foundation

/// Clean-room catalog of supported post-FX stages matching `.mapping.json`'s `fxStack` wire names.
public enum PostFXKind: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case blackAndWhite = "fx_black_and_white"
    case invert = "fx_invert"
    case colorCycle = "fx_color_cycle"
    case kaleido = "fx_kaleido"
    case tile = "fx_tile"
    case zoom = "fx_zoom"
    case crt = "fx_crt"
    case fisheye = "fx_fisheye"
    case vintage = "fx_vintage"
    case rotate = "fx_rotate"
    case slide = "fx_slide"
    case gaussianBlur = "fx_gaussian_blur"

    public var id: String { rawValue }

    /// Numeric shader opcode matching `apex_post_fx_fragment` in `ApexRender`.
    public var effectCode: UInt32 {
        switch self {
        case .blackAndWhite: return 1
        case .invert: return 2
        case .colorCycle: return 3
        case .kaleido: return 4
        case .tile: return 5
        case .zoom: return 6
        case .crt: return 7
        case .fisheye: return 8
        case .vintage: return 9
        case .rotate: return 10
        case .slide: return 11
        case .gaussianBlur: return 12
        }
    }

    public var displayName: String {
        switch self {
        case .blackAndWhite: return "B&W"
        case .invert: return "Invert"
        case .colorCycle: return "Color Cycle"
        case .kaleido: return "Kaleido"
        case .tile: return "Tile"
        case .zoom: return "Zoom"
        case .crt: return "CRT"
        case .fisheye: return "Fisheye"
        case .vintage: return "Vintage"
        case .rotate: return "Rotate"
        case .slide: return "Slide"
        case .gaussianBlur: return "Blur"
        }
    }

    public var symbolName: String {
        switch self {
        case .blackAndWhite: return "circle.lefthalf.filled"
        case .invert: return "circle.righthalf.filled"
        case .colorCycle: return "rainbow"
        case .kaleido: return "sparkles"
        case .tile: return "square.grid.2x2"
        case .zoom: return "plus.magnifyingglass"
        case .crt: return "tv"
        case .fisheye: return "camera.aperture"
        case .vintage: return "film"
        case .rotate: return "rotate.right"
        case .slide: return "arrow.left.and.right"
        case .gaussianBlur: return "drop.halffull"
        }
    }

    public var defaultIntensity: Double {
        switch self {
        case .blackAndWhite, .invert, .kaleido, .tile, .zoom, .rotate, .slide:
            return 1.0
        case .colorCycle:
            return 1.0
        case .crt:
            return 0.75
        case .fisheye:
            return 0.6
        case .vintage:
            return 0.8
        case .gaussianBlur:
            return 0.65
        }
    }

    /// Primary effect-specific parameter default (slices, tiles, zoom factor, speed, radius, etc.).
    public var defaultParam1: Double {
        switch self {
        case .kaleido: return 6.0
        case .tile: return 2.0
        case .zoom: return 1.5
        case .colorCycle: return 0.35
        case .rotate: return 0.25
        case .slide: return 0.25
        case .gaussianBlur: return 2.5
        case .fisheye: return 1.4
        case .crt: return 1.0
        default: return 0.5
        }
    }

    public var primaryParamKey: String {
        switch self {
        case .kaleido: return "slices"
        case .tile: return "tiles"
        case .zoom: return "zoom"
        case .colorCycle: return "speed"
        case .rotate: return "speed"
        case .slide: return "speed"
        case .gaussianBlur: return "radius"
        case .fisheye: return "strength"
        case .crt: return "scanlines"
        default: return "param1"
        }
    }

    /// Params key for Slide's vertical scroll speed. Absent in projects saved before the Slide pad,
    /// which reads as 0 (horizontal-only scroll, exactly as before).
    public static let slideVerticalSpeedKey = "speedY"

    /// Resolves normalized `FXItem.normalizedKind` values (and common aliases) into a `PostFXKind`.
    public init?(normalizedKind: String) {
        let key = normalizedKind
            .lowercased()
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: " ", with: "")
        let stripped = key.hasPrefix("fx") ? String(key.dropFirst(2)) : key

        switch stripped {
        case "blackandwhite", "bw", "monochrome", "grayscale":
            self = .blackAndWhite
        case "invert", "negative":
            self = .invert
        case "colorcycle", "huecycle", "hueshift":
            self = .colorCycle
        case "kaleido", "kaleidoscope":
            self = .kaleido
        case "tile", "tiling", "mirrorgrid":
            self = .tile
        case "zoom", "scale":
            self = .zoom
        case "crt", "scanlines":
            self = .crt
        case "fisheye", "bulge":
            self = .fisheye
        case "vintage", "sepia", "retro":
            self = .vintage
        case "rotate", "spin":
            self = .rotate
        case "slide", "scroll", "offset":
            self = .slide
        case "gaussianblur", "blur":
            self = .gaussianBlur
        default:
            return nil
        }
    }
}

public extension FXItem {
    /// Resolves this item's wire name into a supported `PostFXKind`, if known.
    var postFXKind: PostFXKind? {
        PostFXKind(normalizedKind: normalizedKind)
    }

    /// Creates a typed, clean-room `FXItem` ready for serialization and Metal evaluation.
    static func make(
        _ kind: PostFXKind,
        isEnabled: Bool = true,
        intensity: Double? = nil,
        param1: Double? = nil
    ) -> FXItem {
        var params: [String: Double] = [
            "intensity": min(max(intensity ?? kind.defaultIntensity, 0.0), 1.0)
        ]
        if let param1 {
            params[kind.primaryParamKey] = param1
        } else {
            params[kind.primaryParamKey] = kind.defaultParam1
        }
        return FXItem(kind: kind.rawValue, isEnabled: isEnabled, params: params, rawValue: nil)
    }

    /// Resolved intensity in `[0, 1]`, honoring `"intensity"` or `"amount"` parameter keys.
    var resolvedIntensity: Double {
        let fallback = postFXKind?.defaultIntensity ?? 1.0
        let raw = params["intensity"] ?? params["amount"] ?? fallback
        guard raw.isFinite else { return fallback }
        return min(max(raw, 0.0), 1.0)
    }

    /// Resolved primary effect parameter (`slices`, `tiles`, `zoom`, `speed`, `radius`, etc.).
    var resolvedParam1: Double {
        guard let fxKind = postFXKind else {
            return params["param1"] ?? 0.5
        }
        let raw = params[fxKind.primaryParamKey] ?? params["param1"] ?? fxKind.defaultParam1
        return raw.isFinite ? raw : fxKind.defaultParam1
    }

    /// Slide's vertical scroll speed (`params["speedY"]`), 0 when absent, non-finite or not a Slide.
    /// Same sampling convention as the horizontal `speed`: the shader samples `uv + time * speed`,
    /// so a positive value moves the picture toward the top of the frame.
    var resolvedSlideSpeedY: Double {
        guard postFXKind == .slide,
              let raw = params[PostFXKind.slideVerticalSpeedKey], raw.isFinite else { return 0.0 }
        return raw
    }
}

public extension NormalizedRect {
    /// Standard quick crop presets for projection slots.
    enum CropPreset: String, CaseIterable, Identifiable, Sendable {
        case full = "Full"
        case centerHalf = "Center"
        case widescreen = "16:9"
        case leftHalf = "Left"
        case rightHalf = "Right"

        public var id: String { rawValue }

        public var rect: NormalizedRect {
            switch self {
            case .full:
                return .unit
            case .centerHalf:
                return NormalizedRect(x: 0.25, y: 0.25, w: 0.5, h: 0.5)
            case .widescreen:
                return NormalizedRect(x: 0.0, y: 0.21875, w: 1.0, h: 0.5625)
            case .leftHalf:
                return NormalizedRect(x: 0.0, y: 0.0, w: 0.5, h: 1.0)
            case .rightHalf:
                return NormalizedRect(x: 0.5, y: 0.0, w: 0.5, h: 1.0)
            }
        }
    }

    /// Clamps a crop rectangle safely inside `[0, 1] x [0, 1]` with a positive minimum size.
    func clampedCrop(minSize: Double = 0.05) -> NormalizedRect {
        let clampedMin = min(max(minSize, 1e-4), 1.0)
        let rawW = w.isFinite ? w : 1.0
        let rawH = h.isFinite ? h : 1.0
        let safeW = min(max(rawW, clampedMin), 1.0)
        let safeH = min(max(rawH, clampedMin), 1.0)

        let rawX = x.isFinite ? x : 0.0
        let rawY = y.isFinite ? y : 0.0
        let safeX = min(max(rawX, 0.0), 1.0 - safeW)
        let safeY = min(max(rawY, 0.0), 1.0 - safeH)

        return NormalizedRect(x: safeX, y: safeY, w: safeW, h: safeH)
    }

    /// Returns `true` when this rectangle covers the full `[0, 1] x [0, 1]` frame within tolerance.
    var isUnitCrop: Bool {
        abs(x) < 1e-4 && abs(y) < 1e-4 && abs(w - 1.0) < 1e-4 && abs(h - 1.0) < 1e-4
    }
}
