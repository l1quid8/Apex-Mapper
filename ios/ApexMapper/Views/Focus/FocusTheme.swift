import SwiftUI
import ApexCore

/// Design tokens for the new Focus + Map Pad SwiftUI interface.
enum FocusTheme {
    enum Palette {
        static let stage = Color.black
        static let obsidian = tone(dark: (13, 15, 19), light: (242, 243, 245))    // #0D0F13
        static let deckCard = tone(dark: (16, 19, 24), light: (250, 250, 251))    // #101318
        static let navPill = tone(dark: (20, 23, 28), light: (252, 252, 253))     // #14171C
        static let chip = tone(dark: (26, 32, 40), light: (233, 235, 239))       // #1A2028
        static let elevated = tone(dark: (34, 40, 49), light: (224, 227, 232))
        static let hairline = ApexTheme.Palette.wash(0.10)
        static let border = ApexTheme.Palette.wash(0.14)

        /// Primary accent: Laser Volt (#D8FF3E) unless the person picked their own in Settings.
        static var volt: Color { ApexTheme.accent }
        /// The accent as text, outline or icon on the interface. Darkened in Light mode so a light accent
        /// still reads; solid fills keep `volt`, because their labels pick their own ink.
        static var voltSurface: Color { ApexTheme.Palette.accentOnSurface }
        /// Ink on a solid `volt` fill: #111609 on light accents, white on dark ones.
        static var voltInk: Color { ApexTheme.accentInk }
        static let cyan = Color(red: 34/255, green: 211/255, blue: 238/255)        // #22D3EE
        /// Cyan text or icon on an interface surface, darkened in Light mode for >= 4.5:1 contrast.
        static let cyanSurface = tone(dark: (34, 211, 238), light: (12, 108, 134))
        static let crimson = Color(red: 255/255, green: 51/255, blue: 85/255)      // #FF3355
        /// Warning / dropped link. Never used for live, which is always crimson.
        static let amber = Color(red: 255/255, green: 184/255, blue: 100/255)      // #FFB864
        /// Material the navigation pill and its moulded chevron lobe are poured from.
        static let lobe = navPill

        static let textPrimary = ApexTheme.Palette.ink
        static let textSecondary = tone(dark: (173, 181, 191), light: (78, 86, 98))  // #ADB5BF
        static let textMuted = tone(dark: (140, 152, 170), light: (87, 97, 110))    // #8C98AA

        private static func tone(dark: (CGFloat, CGFloat, CGFloat), light: (CGFloat, CGFloat, CGFloat)) -> Color {
            ApexTheme.adaptive(dark: UIColor(red: dark.0 / 255, green: dark.1 / 255, blue: dark.2 / 255, alpha: 1),
                               light: UIColor(red: light.0 / 255, green: light.1 / 255, blue: light.2 / 255, alpha: 1))
        }
    }

    enum Radius {
        static let deck: CGFloat = 26
        static let pad: CGFloat = 18
        static let chip: CGFloat = 14
        static let pill: CGFloat = 24
        static let thumb: CGFloat = 12
    }

    static func surfaceLabel(for warp: WarpView, index: Int, totalCount: Int, documentName: String) -> String {
        if case .string(let custom) = warp.extraFields["apexFaceName"], !custom.isEmpty {
            return custom
        }
        if documentName == PresetLoader.BuiltInPreset.starterCube.rawValue, totalCount == 3 {
            let names = ["Top", "Left", "Right"]
            if names.indices.contains(index) { return names[index] }
        }
        switch warp.kind {
        case .sphere: return "Circle \(index + 1)"
        case .text: return "Text \(index + 1)"
        default: return "Face \(index + 1)"
        }
    }
}

/// Editor-local camera math for auto-fitting visible mapped surfaces inside a preview box.
/// Keeps native output aspect and document coordinates intact.
enum FocusCameraMath {
    /// Computes the letterboxed full-frame rect inside `container` matching `aspect`.
    static func fittedFullFrame(in container: CGSize, aspect: Double, inset: CGFloat = 0) -> CGRect {
        let availW = max(container.width - inset * 2, 1)
        let availH = max(container.height - inset * 2, 1)
        let ratio = CGFloat(max(aspect, 0.01))
        var w = availW
        var h = w / ratio
        if h > availH {
            h = availH
            w = h * ratio
        }
        return CGRect(
            x: (container.width - w) / 2,
            y: (container.height - h) / 2,
            width: w,
            height: h
        )
    }

    /// Computes a `StageViewport` (zoom + offset relative to `fittedFullFrame`) that frames
    /// all visible surfaces tightly inside `container` with `coverage` breathing room.
    static func viewportFittingSurfaces(
        in container: CGSize,
        aspect: Double,
        warps: [WarpView],
        inset: CGFloat = 0,
        coverage: CGFloat = 0.86,
        includePins: Bool = false
    ) -> StageViewport {
        guard container.width > 1, container.height > 1 else { return .identity }
        let full = fittedFullFrame(in: container, aspect: aspect, inset: inset)
        guard full.width > 1, full.height > 1 else { return .identity }

        var minX = Double.infinity
        var maxX = -Double.infinity
        var minY = Double.infinity
        var maxY = -Double.infinity

        for warp in warps where warp.isVisible && warp.points.count == 4 {
            var pts = WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 8)
            if includePins {
                pts.append(contentsOf: WarpMeshBuilder.allControlPoints(of: warp))
            }
            for p in pts {
                let x = includePins ? p.x : min(max(p.x, 0), 1)
                let y = includePins ? p.y : min(max(p.y, 0), 1)
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }

        guard minX.isFinite, maxX > minX, minY.isFinite, maxY > minY else {
            return .identity
        }

        let spanW = CGFloat(maxX - minX) * full.width
        let spanH = CGFloat(maxY - minY) * full.height
        guard spanW > 1, spanH > 1 else { return .identity }

        let targetW = max(container.width - inset * 2, 1) * coverage
        let targetH = max(container.height - inset * 2, 1) * coverage
        let rawZoom = min(targetW / spanW, targetH / spanH)
        let minZoom: CGFloat = includePins ? 0.55 : 1.0
        let zoom = min(max(rawZoom, minZoom), StageViewport.zoomRange.upperBound)

        if !includePins && zoom <= 1.01 {
            return .identity
        }

        let centerNormX = CGFloat((minX + maxX) * 0.5)
        let centerNormY = CGFloat((minY + maxY) * 0.5)
        let scaledW = full.width * zoom
        let scaledH = full.height * zoom

        // Offset so the surface bounding center lands at container center (full.midX, full.midY)
        let offset = CGSize(
            width: (0.5 - centerNormX) * scaledW,
            height: (0.5 - centerNormY) * scaledH
        )
        return StageViewport(zoom: zoom, offset: offset)
    }

    /// Returns `true` if any control point of `warp` falls outside `container` under `viewport`.
    static func hasClippedPins(
        warp: WarpView,
        in container: CGSize,
        aspect: Double,
        viewport: StageViewport,
        inset: CGFloat = 0,
        margin: CGFloat = 8
    ) -> Bool {
        guard warp.isVisible, container.width > 1, container.height > 1 else { return false }
        let fitted = fittedFullFrame(in: container, aspect: aspect, inset: inset)
        let map = StageMapping(fitted: fitted, viewport: viewport)
        guard map.isUsable else { return false }
        let bounds = CGRect(origin: .zero, size: container).insetBy(dx: margin, dy: margin)
        return WarpMeshBuilder.allControlPoints(of: warp).contains { pt in
            !bounds.contains(map.screen(pt))
        }
    }
}
