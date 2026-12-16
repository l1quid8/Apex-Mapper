import SwiftUI
import ApexCore

/// Studio design tokens. Every Studio view reads colours, spacing and radii from here.
/// Names are a contract shared by all Views lanes; add tokens, never rename them.
enum ApexTheme {
    /// Which shell is on screen. `ProjectStore` keeps this in step with the saved preference, so the
    /// shared sheets, canvas and timeline wear the Focus palette in Focus and stay violet in Classic v1.0.
    static var interfaceStyle: InterfaceStyle = .classic

    /// Observable home of the accent and the appearance, so any view body that reads an accent or
    /// appearance token redraws when it changes, with no identity reset and no lost editor state.
    @Observable final class AccentStore {
        var hex: String?
        var appearance: Appearance = .dark
    }
    static let accentStore = AccentStore()

    /// Light, Dark or System. `ProjectStore` keeps this in step with the saved preference.
    static var appearance: Appearance {
        get { accentStore.appearance }
        set {
            if accentStore.appearance != newValue {
                accentStore.appearance = newValue
                if Thread.isMainThread {
                    MainActor.assumeIsolated { syncWindows() }
                } else {
                    Task { @MainActor in syncWindows() }
                }
            }
        }
    }

    /// UIKit window override matching `appearance`. `.unspecified` lets System follow the iPhone live.
    static var userInterfaceStyle: UIUserInterfaceStyle {
        switch appearance {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }

    /// Syncs every editor window and presented sheet (never the external projector scene) to the chosen appearance.
    @MainActor static func syncWindows() {
        let style = userInterfaceStyle
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
        where scene.session.role == .windowApplication {
            for window in scene.windows {
                applyUserInterfaceStyle(style, to: window)
            }
        }
    }

    @MainActor static func applyUserInterfaceStyle(_ style: UIUserInterfaceStyle, to window: UIWindow) {
        window.overrideUserInterfaceStyle = style
        if let root = window.rootViewController {
            applyUserInterfaceStyle(style, to: root)
        }
    }

    @MainActor static func applyUserInterfaceStyle(_ style: UIUserInterfaceStyle, to viewController: UIViewController) {
        viewController.overrideUserInterfaceStyle = style
        for child in viewController.children {
            applyUserInterfaceStyle(style, to: child)
        }
        if let presented = viewController.presentedViewController {
            applyUserInterfaceStyle(style, to: presented)
        }
    }

    /// The person's accent (`#RRGGBB`), or nil for the shell's own. `ProjectStore` keeps this in step with
    /// the saved preference.
    static var accentHex: String? {
        get { accentStore.hex }
        set { if accentStore.hex != newValue { accentStore.hex = newValue } }
    }

    private static var isFocus: Bool { interfaceStyle == .focus }

    /// Custom accent colour and its ink, when one is set and valid.
    private static var customAccent: (fill: SwiftUI.Color, ink: SwiftUI.Color)? {
        guard let hex = accentHex, let c = AccentColor.components(hex),
              let i = AccentColor.components(AccentColor.inkHex(hex)) else { return nil }
        return (SwiftUI.Color(red: c.r, green: c.g, blue: c.b), SwiftUI.Color(red: i.r, green: i.g, blue: i.b))
    }

    /// The accent fill: the custom colour, else Laser Volt in Focus and violet in Classic.
    static var accent: SwiftUI.Color { customAccent?.fill ?? (isFocus ? rgb(216, 255, 62) : rgb(90, 77, 224)) }

    /// Text and icons drawn on a solid accent fill.
    static var accentInk: SwiftUI.Color {
        if let custom = customAccent { return custom.ink }
        return isFocus ? rgb(17, 22, 9) : .white
    }

    /// Whether the accent is light enough that it would vanish on a white field.
    private static var accentIsLight: Bool {
        if let hex = accentHex, AccentColor.components(hex) != nil { return AccentColor.prefersDarkInk(hex) }
        return isFocus
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> SwiftUI.Color {
        SwiftUI.Color(red: r / 255, green: g / 255, blue: b / 255)
    }

    private static func ui(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> UIColor {
        UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: a)
    }

    /// The colour scheme every editing screen asks for. `nil` follows the device for System. One place,
    /// so every screen switches together; the stage, canvas and external output stay dark whatever this returns.
    static var colorScheme: ColorScheme? {
        switch appearance {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    /// A colour that resolves per screen from the light/dark trait, so a scheme change needs no redraw.
    static func adaptive(dark: UIColor, light: UIColor) -> SwiftUI.Color {
        SwiftUI.Color(uiColor: UIColor { $0.userInterfaceStyle == .light ? light : dark })
    }

    enum Palette {
        /// The projection stage and canvas backdrop. Dark in every appearance.
        static let stage = SwiftUI.Color.black
        /// App background.
        static var base: SwiftUI.Color {
            isFocus ? adaptive(dark: ui(13, 15, 19), light: ui(242, 243, 245))
                    : adaptive(dark: ui(19, 18, 26), light: ui(243, 242, 248))
        }
        /// Panels and cards.
        static var panel: SwiftUI.Color {
            isFocus ? adaptive(dark: ui(20, 23, 28), light: ui(252, 252, 253))
                    : adaptive(dark: ui(30, 29, 36), light: ui(252, 252, 254))
        }
        /// Lighter square controls.
        static var raised: SwiftUI.Color {
            isFocus ? adaptive(dark: ui(34, 40, 49), light: ui(229, 231, 235))
                    : adaptive(dark: ui(44, 45, 55), light: ui(230, 229, 238))
        }
        static var chrome: SwiftUI.Color {
            isFocus ? adaptive(dark: ui(26, 32, 40), light: ui(236, 238, 241))
                    : adaptive(dark: ui(44, 43, 51), light: ui(236, 235, 242))
        }
        static var hairline: SwiftUI.Color { wash(0.10) }
        /// Primary actions and selection: Laser Volt in Focus, violet in Classic.
        /// Follows the person's accent colour when they picked one.
        static var action: SwiftUI.Color { accent }
        /// Text and icons drawn on a solid `action` fill.
        static var onAction: SwiftUI.Color { accentInk }
        /// Carets and selection in fields with a white background, where a light accent would vanish.
        static var onLightField: SwiftUI.Color { accentIsLight ? rgb(17, 22, 9) : action }
        /// The accent used as text, outline or icon on the interface: darkened in Light traits (including System
        /// when the device is in Light mode) until it clears 4.5:1 on a light panel. Fills keep the exact accent.
        static var accentOnSurface: SwiftUI.Color {
            let baseHex = accentHex ?? defaultAccentHex
            guard let darkC = AccentColor.components(baseHex),
                  let lightC = AccentColor.components(AccentColor.onLight(baseHex)) else { return action }
            return adaptive(
                dark: UIColor(red: darkC.r, green: darkC.g, blue: darkC.b, alpha: 1),
                light: UIColor(red: lightC.r, green: lightC.g, blue: lightC.b, alpha: 1)
            )
        }
        /// The shell's own accent, as the hex the accent tokens fall back to.
        private static var defaultAccentHex: String { isFocus ? "#D8FF3E" : "#5A4DE0" }
        /// Backing for a mark on a scene-coloured fill, so the mark keeps its contrast on dark swatches.
        static var markBacking: SwiftUI.Color { isFocus ? action : .clear }
        /// Secondary accent: Optic Cyan in Focus, mint in Classic. Always carries dark text when used as a fill.
        static var activeTab: SwiftUI.Color { isFocus ? rgb(34, 211, 238) : SwiftUI.Color(red: 0.42, green: 1, blue: 0.65) }
        /// Secondary accent used as text, icon or outline on an interface surface, darkened in Light mode for 4.5:1 contrast.
        static var activeTabOnSurface: SwiftUI.Color {
            isFocus ? adaptive(dark: ui(34, 211, 238), light: ui(12, 108, 134))
                    : adaptive(dark: UIColor(red: 0.42, green: 1, blue: 0.65, alpha: 1), light: ui(4, 120, 87))
        }
        static var destructive: SwiftUI.Color { isFocus ? rgb(255, 51, 85) : SwiftUI.Color(red: 1.0, green: 0.27, blue: 0.23) }
        /// On-air output.
        static var live: SwiftUI.Color { destructive }
        static var snap: SwiftUI.Color { isFocus ? rgb(34, 211, 238) : SwiftUI.Color(red: 1.0, green: 0.31, blue: 0.85) }

        // MARK: Interface ink. Follows the appearance.

        /// Full-strength text and icons on the interface background.
        static let ink = adaptive(dark: .white, light: ui(17, 19, 24))
        /// Interface ink at a given strength: white in dark, near-black in light.
        static func ink(_ opacity: CGFloat) -> SwiftUI.Color {
            adaptive(dark: UIColor.white.withAlphaComponent(opacity), light: ui(17, 19, 24, opacity))
        }
        /// A translucent fill, outline or divider on the interface: a white veil in dark, a dark one in light.
        static func wash(_ opacity: CGFloat) -> SwiftUI.Color {
            adaptive(dark: UIColor.white.withAlphaComponent(opacity), light: UIColor.black.withAlphaComponent(opacity))
        }
        static let textPrimary = adaptive(dark: UIColor.white.withAlphaComponent(0.92), light: ui(17, 19, 24))
        static let textSecondary = adaptive(dark: UIColor.white.withAlphaComponent(0.56), light: ui(63, 71, 83))
        static let textTertiary = adaptive(dark: UIColor.white.withAlphaComponent(0.32), light: ui(91, 102, 115))
        /// High-contrast pill fill on interface chrome: white in Dark mode, near-black in Light mode.
        static let inverseFill = ink
        /// Ink drawn on `inverseFill`: black in Dark mode, white in Light mode.
        static let onInverse = adaptive(dark: .black, light: .white)

        // MARK: Fixed colours. The same in every appearance.

        /// Ink drawn over the dark stage, a picture, or a saturated fill (red, scene colours). Always white.
        static let stageInk = SwiftUI.Color.white
        /// A white veil over the dark stage or a picture. Always white.
        static func stageWash(_ opacity: CGFloat) -> SwiftUI.Color { SwiftUI.Color.white.opacity(opacity) }
        /// Dark ink on a bright fixed fill such as cyan, mint or a white pill. Always black.
        static let darkInk = SwiftUI.Color.black
        /// Shadows, scrims and dimming over the stage or a picture. Always black.
        static func shade(_ opacity: CGFloat) -> SwiftUI.Color { SwiftUI.Color.black.opacity(opacity) }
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

    private static let classicQuadRing: [SwiftUI.Color] = [
        .init(red: 0.55, green: 0.36, blue: 1.0), .init(red: 0.40, green: 0.96, blue: 0.78),
        .init(red: 1.0, green: 0.62, blue: 0.20), .init(red: 0.30, green: 0.70, blue: 1.0),
        .init(red: 1.0, green: 0.36, blue: 0.56), .init(red: 0.95, green: 0.90, blue: 0.30),
        .init(red: 0.45, green: 0.90, blue: 0.35), .init(red: 0.85, green: 0.55, blue: 1.0),
    ]

    /// The same ring with its two purples swapped for Optic Cyan and a cool slate.
    private static let focusQuadRing: [SwiftUI.Color] = {
        var ring = classicQuadRing
        ring[0] = rgb(34, 211, 238)
        ring[7] = rgb(148, 163, 184)
        return ring
    }()

    private static var quadRing: [SwiftUI.Color] { isFocus ? focusQuadRing : classicQuadRing }

    /// Fixed hue per quad index, shared by canvas outline, layer chip and assignment strip.
    static func quadColor(index: Int) -> SwiftUI.Color {
        quadRing[((index % quadRing.count) + quadRing.count) % quadRing.count]
    }

    /// Scene colour swatches offered in the scene editor (index stored by the show model).
    static var sceneColors: [SwiftUI.Color] { quadRing }

    /// Factory mapping-surface colours are violet. In Focus an untouched factory colour is drawn as
    /// its cyan counterpart; the saved preference is left alone, so Classic still shows violet and
    /// any colour the person picked themselves is drawn exactly as picked.
    static func mappingHex(_ hex: String) -> String {
        guard isFocus else { return hex }
        switch hex.uppercased() {
        case "#4D469E": return "#0B5F73"
        case "#6259B8": return "#0E7C96"
        default: return hex
        }
    }

    static func sectionLabelFont() -> Font { .system(size: 11, weight: .semibold) }
    static func numberFont(_ size: CGFloat = 13) -> Font { .system(size: size, weight: .medium).monospacedDigit() }
}
