import SwiftUI

extension RemoteSession {
    var isRemote: Bool { selectedID != nil }
    var isFrozen: Bool { isRemote && !canEdit }
    var outputLabel: String {
        guard let size = snapshot?["output"] as? [String: Int],
            let w = size["x"], let h = size["y"]
        else { return "" }
        return "\(w) × \(h)"
    }
    func detail(for machine: RemoteMachine) -> String {
        guard selectedID == machine.id else { return machine.address }
        switch state {
        case "watching": return "View only"
        case "connected": return ping.map { "\($0) ms" } ?? "Connected"
        case "connecting", "syncing": return "Connecting…"
        default: return "Offline"
        }
    }
}

// The moulded chevron for issue #44. The navigation pill is poured, not assembled: its
// bottom edge rolls down under Play into a shallow lobe that cradles the target chevron.
// One continuous silhouette, one material, no seam and no second row.

/// Pill body plus the lobe under Play, drawn as a single path so the border never breaks.
struct FocusNavShell: Shape {
    /// How far the lobe drops below the pill body. 10 pt, per the approved V6.
    var drop: CGFloat = 10
    var lobeWidth: CGFloat = 64
    var radius: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let body = min(rect.height - drop, 44)
        let centre = rect.midX
        let half = lobeWidth / 2
        let right = rect.maxX
        let floor = rect.minY + body + drop
        let r = min(radius, body / 2, rect.width / 2)

        path.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        path.addLine(to: CGPoint(x: right - r, y: rect.minY))
        path.addArc(
            center: CGPoint(x: right - r, y: rect.minY + r), radius: r,
            startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: right, y: rect.minY + body - r))
        path.addArc(
            center: CGPoint(x: right - r, y: rect.minY + body - r), radius: r,
            startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)

        // Right shoulder of the lobe: concave fillet from the flat edge into the dip.
        path.addLine(to: CGPoint(x: centre + half, y: rect.minY + body))
        path.addCurve(
            to: CGPoint(x: centre + half * 0.42, y: floor),
            control1: CGPoint(x: centre + half * 0.74, y: rect.minY + body),
            control2: CGPoint(x: centre + half * 0.56, y: floor)
        )
        path.addLine(to: CGPoint(x: centre - half * 0.42, y: floor))
        path.addCurve(
            to: CGPoint(x: centre - half, y: rect.minY + body),
            control1: CGPoint(x: centre - half * 0.56, y: floor),
            control2: CGPoint(x: centre - half * 0.74, y: rect.minY + body)
        )

        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.minY + body))
        path.addArc(
            center: CGPoint(x: rect.minX + r, y: rect.minY + body - r), radius: r,
            startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addArc(
            center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r,
            startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// The thin chevron inside the lobe. Stroke only, so the lobe reads as a mould, not a button.
struct FocusLobeChevron: View {
    var tint: Color
    var glow: Bool

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 5, y: 5))
            path.addLine(to: CGPoint(x: 10, y: 0))
        }
        .stroke(tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        .frame(width: 10, height: 5)
        .shadow(color: glow ? tint.opacity(0.75) : .clear, radius: glow ? 4 : 0)
        .allowsHitTesting(false)
    }
}

/// Bottom status line. The machine name lives here, so the header stays the native one row.
struct FocusRemoteStatusLine: View {
    @ObservedObject var remote: RemoteSession
    var resolution: String

    private var tint: Color {
        if remote.isFrozen && remote.state != "watching" { return FocusTheme.Palette.amber }
        return remote.isRemote ? FocusTheme.Palette.cyanSurface : FocusTheme.Palette.textMuted
    }

    private var symbol: String {
        switch remote.state {
        case "watching": return "eye"
        case "offline", "revoked", "error", "connecting", "syncing": return "wifi.exclamationmark"
        default: return remote.isRemote ? "desktopcomputer" : "iphone"
        }
    }

    private var text: String {
        if let machine = remote.selectedMachine {
            switch remote.state {
            case "offline": return "\(machine.name) · Offline"
            case "revoked": return "Access revoked"
            case "watching": return "\(machine.name) · View only"
            case "connecting": return "\(machine.name) · Reconnecting"
            case "syncing": return "\(machine.name) · Syncing"
            case "error": return remote.message.isEmpty ? "Connection problem" : remote.message
            default:
                if let ping = remote.ping { return "\(machine.name) · \(ping) ms" }
                return machine.name
            }
        }
        return "This iPhone"
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(tint)
                .lineLimit(1)
            Spacer(minLength: 6)
            Text(resolution)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textMuted)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .frame(height: 30)
        .background(FocusTheme.Palette.obsidian)
        .overlay(alignment: .top) { FocusTheme.Palette.hairline.frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Control target: \(text)")
        .accessibilityAddTraits(.isStaticText)
    }
}

/// Quick swap. Targets only: no settings, no About, no version.
struct FocusTargetSwitcher: View {
    @ObservedObject var remote: RemoteSession
    let onPair: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("CONTROL TARGET")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)

                Button {
                    remote.select(nil)
                    dismiss()
                } label: {
                    row("This iPhone", detail: "", tint: FocusTheme.Palette.textPrimary, checked: !remote.isRemote)
                }
                .buttonStyle(ApexPressStyle())

                if !remote.machines.isEmpty {
                    Text("PAIRED MACHINES")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.textSecondary)
                        .padding(.top, 2)
                    ForEach(remote.machines) { machine in
                        Button {
                            // Always hand it to the session: it already guards live states and
                            // reconnects anything offline, revoked or in error.
                            remote.select(machine.id)
                            dismiss()
                        } label: {
                            row(
                                machine.name,
                                detail: remote.detail(for: machine),
                                tint: remote.selectedID == machine.id
                                    ? FocusTheme.Palette.cyanSurface : FocusTheme.Palette.textSecondary,
                                checked: remote.selectedID == machine.id
                            )
                        }
                        .buttonStyle(ApexPressStyle())

                    }
                }

                if remote.machines.isEmpty {
                    Text("No machines yet. Pair one in General Settings → Remote Connections.")
                        .font(.system(size: 13))
                        .foregroundStyle(FocusTheme.Palette.textSecondary)
                }

                Button {
                    dismiss()
                    onPair()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "qrcode")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Pair a machine")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                    .foregroundStyle(FocusTheme.Palette.voltInk)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .background(FocusTheme.Palette.volt, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(ApexPressStyle())
                .padding(.top, 4)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(FocusTheme.Palette.obsidian)
    }

    private func row(_ title: String, detail: String, tint: Color, checked: Bool) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(checked ? FocusTheme.Palette.volt : Color.clear)
                .overlay(Circle().stroke(checked ? Color.clear : FocusTheme.Palette.border, lineWidth: 1.5))
                .frame(width: 14, height: 14)
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textPrimary)
            Spacer(minLength: 8)
            if !detail.isEmpty {
                Text(detail)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(tint)
            }
            if checked {
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(FocusTheme.Palette.voltSurface)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
