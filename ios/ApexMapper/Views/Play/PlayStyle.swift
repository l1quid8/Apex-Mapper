import SwiftUI
import ApexCore
import ApexMedia

/// Lane-local styling helpers for the Play workspace, built only from `ApexTheme` tokens.
/// Prefixed `Play*` so they never collide with the shared `Views/Theme/Controls.swift` components.
enum PlayStyle {
    static let chipHeight: CGFloat = ApexTheme.minTarget

    /// Representative tile (gradient + SF Symbol) for a slot's source. Real thumbnails are owned elsewhere.
    static func sourceGradient(for input: VisualInput) -> LinearGradient {
        let colors: [Color]
        switch input.kind {
        case .shader:
            switch StarterShaderID(rawValue: input.name) {
            case .discoTexture:
                colors = [ApexTheme.quadColor(index: 4), ApexTheme.quadColor(index: 0)]
            case .flowGradient:
                colors = [ApexTheme.quadColor(index: 3), ApexTheme.quadColor(index: 1)]
            case .calibrationGrid:
                colors = [ApexTheme.Palette.raised, ApexTheme.Palette.panel]
            case .none:
                colors = [ApexTheme.Palette.raised, ApexTheme.Palette.panel]
            }
        case .video:
            colors = [ApexTheme.quadColor(index: 2), ApexTheme.quadColor(index: 4)]
        default:
            colors = [ApexTheme.Palette.raised, ApexTheme.Palette.panel]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static func sourceSymbol(for input: VisualInput) -> String {
        switch input.kind {
        case .shader:
            switch StarterShaderID(rawValue: input.name) {
            case .discoTexture: return "sparkles"
            case .flowGradient: return "water.waves"
            case .calibrationGrid: return "squareshape.split.3x3"
            case .none: return "wand.and.stars"
            }
        case .video: return "film"
        case .image: return "photo"
        case .camera: return "camera"
        default: return "questionmark.square.dashed"
        }
    }

    static func sourceTitle(for input: VisualInput) -> String {
        switch input.kind {
        case .shader:
            return StarterShaderID(rawValue: input.name)?.displayName ?? input.name
        case .video:
            if input.name == MediaAssetStore.demoLoopName { return "Demo Video" }
            return input.name
        default:
            return input.name
        }
    }

    static func sourceKindLabel(for input: VisualInput) -> String {
        switch input.kind {
        case .shader: return "SHADER"
        case .video: return "VIDEO"
        case .image: return "IMAGE"
        case .camera: return "CAMERA"
        default: return "SOURCE"
        }
    }
}

/// Small uppercase section label.
struct PlaySectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(ApexTheme.sectionLabelFont())
            .tracking(0.8)
            .foregroundStyle(ApexTheme.Palette.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Square-ish chip used for presets and actions; mint when active.
struct PlayChipLabel: View {
    let title: String
    var systemImage: String?
    var isActive: Bool = false
    var tint: Color = ApexTheme.Palette.textPrimary

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .semibold))
            }
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
        }
        .padding(.horizontal, ApexTheme.Space.m)
        .frame(minHeight: PlayStyle.chipHeight)
        .foregroundStyle(isActive ? Color.black : tint)
        .background(
            isActive ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised,
            in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
        )
        .contentShape(Rectangle())
    }
}
