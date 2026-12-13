import SwiftUI

/// Studio design tokens. Every Studio view reads colours, spacing and radii from here.
/// Names are a contract shared by all Views lanes; add tokens, never rename them.
enum ApexTheme {
    enum Palette {
        static let stage = SwiftUI.Color.black
        static let base = SwiftUI.Color(red: 19/255, green: 18/255, blue: 26/255)      // app background
        static let panel = SwiftUI.Color(red: 30/255, green: 29/255, blue: 36/255)       // charcoal panels
        static let raised = SwiftUI.Color(red: 44/255, green: 45/255, blue: 55/255)      // lighter square controls
        static let chrome = SwiftUI.Color(red: 44/255, green: 43/255, blue: 51/255)
        static let hairline = SwiftUI.Color.white.opacity(0.10)
        static let action = SwiftUI.Color(red: 90/255, green: 77/255, blue: 224/255)        // violet actions
        static let activeTab = SwiftUI.Color(red: 0.42, green: 1, blue: 0.65)    // mint active tab
        static let destructive = SwiftUI.Color(red: 1.0, green: 0.27, blue: 0.23)   // red destructive
        static let live = SwiftUI.Color(red: 1.0, green: 0.27, blue: 0.23)          // on-air output
        static let snap = SwiftUI.Color(red: 1.0, green: 0.31, blue: 0.85)
        static let textPrimary = SwiftUI.Color.white.opacity(0.92)
        static let textSecondary = SwiftUI.Color.white.opacity(0.56)
        static let textTertiary = SwiftUI.Color.white.opacity(0.32)
    }

    enum Space {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
    }

    /// Minimum hit target for every interactive control.
    static let minTarget: CGFloat = 44

    /// Fixed width of the right-hand inspector in landscape.
    static let inspectorWidth: CGFloat = 320

    private static let quadRing: [SwiftUI.Color] = [
        .init(red: 0.55, green: 0.36, blue: 1.0), .init(red: 0.40, green: 0.96, blue: 0.78),
        .init(red: 1.0, green: 0.62, blue: 0.20), .init(red: 0.30, green: 0.70, blue: 1.0),
        .init(red: 1.0, green: 0.36, blue: 0.56), .init(red: 0.95, green: 0.90, blue: 0.30),
        .init(red: 0.45, green: 0.90, blue: 0.35), .init(red: 0.85, green: 0.55, blue: 1.0),
    ]

    /// Fixed hue per quad index, shared by canvas outline, layer chip and assignment strip.
    static func quadColor(index: Int) -> SwiftUI.Color {
        quadRing[((index % quadRing.count) + quadRing.count) % quadRing.count]
    }

    /// Scene colour swatches offered in the scene editor (index stored by the show model).
    static let sceneColors: [SwiftUI.Color] = quadRing

    static func sectionLabelFont() -> Font { .system(size: 11, weight: .semibold) }
    static func numberFont(_ size: CGFloat = 13) -> Font { .system(size: size, weight: .medium).monospacedDigit() }
}
