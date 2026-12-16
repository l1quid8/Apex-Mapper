import SwiftUI
import ApexCore

/// Projector output configuration sheet: display status, USB-C/HDMI & AirPlay setup guidance,
/// canvas aspect, calibration test pattern toggle, and whole-mapping wall alignment nudge pad.
struct ProjectorSettingsSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    enum NudgeStep: Double, CaseIterable, Identifiable {
        case fine = 1
        case medium = 5
        case coarse = 20

        var id: Double { rawValue }
        var label: String { "\(Int(rawValue)) px" }
    }

    @State private var nudgeStep: NudgeStep = .medium

    private let surfaceBase = ApexTheme.Palette.base
    private let surfaceRaised = ApexTheme.Palette.raised
    private let accentBeam = ApexTheme.Palette.activeTab
    private let accentBeamOnSurface = ApexTheme.Palette.activeTabOnSurface
    private let liveRed = ApexTheme.Palette.live
    private let textSecondary = ApexTheme.Palette.textSecondary

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ApexTheme.Space.l) {
                    connectionCard
                    aspectSection
                    calibrationSection
                    nudgeSection
                }
                .padding(16)
            }
            .background(surfaceBase.ignoresSafeArea())
            .navigationTitle("Projector Output")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(accentBeamOnSurface)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var connectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle()
                    .fill(store.isExternalDisplayConnected ? liveRed : ApexTheme.Palette.wash(0.28))
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 2) {
                    if store.isExternalDisplayConnected {
                        HStack(spacing: 6) {
                            Text("LIVE")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(liveRed)
                            if let resLabel = store.externalDisplayResolutionLabel {
                                Text(resLabel)
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(ApexTheme.Palette.ink)
                            }
                        }
                        if let letterboxed = store.letterboxedOutputResolutionLabel {
                            Text("Projected area \(letterboxed) · black letterbox bars")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(textSecondary)
                        } else {
                            Text("Clean full-frame output · zero editor chrome")
                                .font(.caption)
                                .foregroundStyle(textSecondary)
                        }
                    } else {
                        Text("No external display")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                        Text("Connect USB-C to HDMI or start Screen Mirroring over AirPlay.")
                            .font(.caption)
                            .foregroundStyle(textSecondary)
                    }
                }

                Spacer(minLength: 8)
            }

            Rectangle().fill(ApexTheme.Palette.hairline).frame(height: 1)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "cable.connector")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accentBeamOnSurface)
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("USB-C / HDMI (Recommended)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                        Text("Plug in a USB-C to HDMI cable or adapter. The dedicated projector window opens automatically with minimal lag.")
                            .font(.caption2)
                            .foregroundStyle(textSecondary)
                    }
                }

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "airplayvideo")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.ink(0.85))
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AirPlay / Apple TV")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                        Text("Open Control Center → Screen Mirroring and choose your Apple TV or AirPlay display (~200 ms latency).")
                            .font(.caption2)
                            .foregroundStyle(textSecondary)
                    }
                }
            }
        }
        .apexPanel()
    }

    private var aspectSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            ApexSectionLabel("Canvas Aspect")

            ApexSegmented(
                selection: Binding(
                    get: { store.projectionSettings.aspect },
                    set: { store.setProjectionAspect($0) }
                ),
                options: CanvasAspect.allCases,
                accessibilityPrefix: "Canvas aspect"
            ) { $0.displayName }

            Text("Editor and projector lock to the same rectangle with true black bars outside the frame. Saved with the project.")
                .font(.caption)
                .foregroundStyle(textSecondary)
        }
        .apexPanel()
    }

    private var calibrationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            ApexSectionLabel("Wall Alignment")

            Button {
                store.toggleTestPattern()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "grid")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(store.showsTestPattern ? ApexTheme.Palette.darkInk : accentBeamOnSurface)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Calibration Test Pattern")
                            .font(.subheadline.weight(.semibold))
                        Text("Throws a square grid, crosshair, and framing border instead of art.")
                            .font(.caption)
                            .opacity(0.78)
                    }

                    Spacer()

                    Text(store.showsTestPattern ? "ON" : "OFF")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            store.showsTestPattern
                                ? ApexTheme.Palette.shade(0.18)
                                : ApexTheme.Palette.hairline,
                            in: Capsule()
                        )
                }
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(
                    store.showsTestPattern ? accentBeam : surfaceRaised,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .foregroundStyle(store.showsTestPattern ? ApexTheme.Palette.darkInk : ApexTheme.Palette.ink)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle calibration test pattern")
        }
        .apexPanel()
    }

    private var nudgeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ApexSectionLabel("Nudge All Quads")

                Spacer()

                ApexSegmented(
                    selection: $nudgeStep,
                    options: NudgeStep.allCases,
                    accessibilityPrefix: "Nudge step"
                ) { $0.label }
                .frame(width: 180)
            }

            HStack(spacing: 16) {
                VStack(spacing: 8) {
                    nudgeButton(systemImage: "chevron.up", label: "Nudge mapping up") {
                        let d = store.normalizedNudgeDelta(pixelStep: nudgeStep.rawValue)
                        store.nudgeAllWarps(deltaX: 0, deltaY: -d.dy)
                    }

                    HStack(spacing: 8) {
                        nudgeButton(systemImage: "chevron.left", label: "Nudge mapping left") {
                            let d = store.normalizedNudgeDelta(pixelStep: nudgeStep.rawValue)
                            store.nudgeAllWarps(deltaX: -d.dx, deltaY: 0)
                        }

                        ApexIconButton(
                            systemImage: "arrow.uturn.backward",
                            accessibilityLabel: "Undo nudge",
                            isEnabled: store.canUndo
                        ) {
                            store.undo()
                        }

                        nudgeButton(systemImage: "chevron.right", label: "Nudge mapping right") {
                            let d = store.normalizedNudgeDelta(pixelStep: nudgeStep.rawValue)
                            store.nudgeAllWarps(deltaX: d.dx, deltaY: 0)
                        }
                    }

                    nudgeButton(systemImage: "chevron.down", label: "Nudge mapping down") {
                        let d = store.normalizedNudgeDelta(pixelStep: nudgeStep.rawValue)
                        store.nudgeAllWarps(deltaX: 0, deltaY: d.dy)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Shift entire scene")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                    Text("Moves every quad together and stops cleanly at the canvas boundary so nothing spills off the wall.")
                        .font(.caption)
                        .foregroundStyle(textSecondary)
                }
            }
        }
        .apexPanel()
    }

    private func nudgeButton(systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        ApexIconButton(systemImage: systemImage, accessibilityLabel: label, action: action)
    }
}
