import SwiftUI

// Shell-only chrome: output pill, on-air banner and status banner.
// Owned by the shell lane; mode workspaces never render these themselves.

/// Compact output indicator. The live banner carries the full resolution.
struct OutputPill: View {
    @ObservedObject var store: ProjectStore
    let action: () -> Void

    var body: some View {
        let live = store.isExternalDisplayConnected
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(ApexTheme.Palette.wash(0.08))
                    .frame(width: 34, height: 34)
                Circle()
                    .stroke(ApexTheme.Palette.wash(live ? 0.35 : 0.16), lineWidth: 1)
                    .frame(width: 24, height: 24)
                Circle()
                    .fill(live ? ApexTheme.Palette.live : ApexTheme.Palette.ink)
                    .frame(width: 12, height: 12)
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .fixedSize()
        .accessibilityLabel(
            live
                ? "External display connected, open projector settings"
                : "No external display, open projector settings"
        )
    }
}

/// Persistent M3 on-air strip shown while an external display is attached, with the Grid toggle.
struct OnAirBanner: View {
    @ObservedObject var store: ProjectStore
    let openSettings: () -> Void

    var body: some View {
        HStack(spacing: ApexTheme.Space.s) {
            Button(action: openSettings) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(ApexTheme.Palette.live)
                        .frame(width: 7, height: 7)
                    Text("ON AIR")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(ApexTheme.Palette.live)
                    if let res = store.externalDisplayResolutionLabel {
                        Text(res)
                            .font(ApexTheme.numberFont(11))
                            .foregroundStyle(ApexTheme.Palette.textPrimary)
                    }
                    Text("· Edits live on projector")
                        .font(.system(size: 11))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .lineLimit(1)
                }
                .frame(minHeight: ApexTheme.minTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("On air, open projector settings")

            Spacer(minLength: ApexTheme.Space.xs)

            ApexChip("Grid", systemImage: "grid", isSelected: store.showsTestPattern) {
                store.toggleTestPattern()
            }
            .accessibilityLabel("Toggle projector test pattern")
        }
        .padding(.horizontal, ApexTheme.Space.m)
        .background(ApexTheme.Palette.live.opacity(0.12), in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                .stroke(ApexTheme.Palette.live.opacity(0.32), lineWidth: 1)
        )
    }
}

/// Dismissible one-line status message from the store.
struct StatusBanner: View {
    let message: String
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: ApexTheme.Space.s) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.accentOnSurface)
            Text(message)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(2)
            Spacer(minLength: ApexTheme.Space.xs)
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss message")
        }
        .padding(.leading, ApexTheme.Space.m)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
    }
}

/// Keep the same undo/redo targets on both surfaces, outside the projected frame.
struct StageHistory: View {
    @ObservedObject var store: ProjectStore

    var body: some View {
        HStack(spacing: 0) {
            Button(action: store.undo) {
                Image(systemName: "arrow.counterclockwise")
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .disabled(!store.canUndo)
            .accessibilityLabel("Undo")
            Button(action: store.redo) {
                Image(systemName: "arrow.clockwise")
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .disabled(!store.canRedo)
            .accessibilityLabel("Redo")
        }
        .font(.system(size: 16))
        .buttonStyle(.plain)
        .background(ApexTheme.Palette.raised.opacity(0.92), in: Capsule())
        .shadow(color: ApexTheme.Palette.shade(0.45), radius: 3, y: 2)
    }
}
