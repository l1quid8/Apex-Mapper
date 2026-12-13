import SwiftUI

// Shell-only chrome: output pill, on-air banner and status banner.
// Owned by the shell lane; mode workspaces never render these themselves.

/// "No output" / "● LIVE W×H" pill. Tapping opens projector settings.
struct OutputPill: View {
    @ObservedObject var store: ProjectStore
    let action: () -> Void

    var body: some View {
        let live = store.isExternalDisplayConnected
        Button(action: action) {
            HStack(spacing: 6) {
                Circle()
                    .fill(live ? ApexTheme.Palette.live : ApexTheme.Palette.textTertiary)
                    .frame(width: 7, height: 7)
                if live {
                    Text(store.externalDisplayResolutionLabel.map { "LIVE \($0)" } ?? "LIVE")
                        .font(.system(size: 12, weight: .bold).monospacedDigit())
                        .foregroundStyle(ApexTheme.Palette.live)
                        .lineLimit(1)
                } else {
                    Text("No output")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, ApexTheme.Space.m)
            .frame(height: 32)
            .background(
                live ? ApexTheme.Palette.live.opacity(0.16) : ApexTheme.Palette.raised,
                in: Capsule()
            )
            .overlay(
                Capsule().stroke(live ? ApexTheme.Palette.live.opacity(0.4) : ApexTheme.Palette.hairline, lineWidth: 1)
            )
            .frame(minHeight: ApexTheme.minTarget)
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
                .foregroundStyle(ApexTheme.Palette.action)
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
