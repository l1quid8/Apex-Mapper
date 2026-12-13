import SwiftUI
import AVKit
import ApexCore

/// Native AirPlay route picker allowing wireless output to an Apple TV / AirPlay receiver without leaving the app.
struct AirPlayRoutePickerView: UIViewRepresentable {
    var activeTintColor: UIColor = UIColor(red: 0.843, green: 1.0, blue: 0.243, alpha: 1.0)
    var tintColor: UIColor = UIColor.white.withAlphaComponent(0.92)

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.prioritizesVideoDevices = true
        picker.activeTintColor = activeTintColor
        picker.tintColor = tintColor
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.activeTintColor = activeTintColor
        uiView.tintColor = tintColor
    }
}

/// Projector output configuration sheet: display status, USB-C/HDMI & AirPlay routing, canvas aspect,
/// calibration test pattern toggle, and whole-mapping wall alignment nudge pad.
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

    private let surfaceBase = Color(red: 0.039, green: 0.043, blue: 0.051)
    private let surfacePanel = Color(red: 0.078, green: 0.086, blue: 0.102)
    private let surfaceRaised = Color(red: 0.118, green: 0.129, blue: 0.153)
    private let accentBeam = Color(red: 0.843, green: 1.0, blue: 0.243)
    private let liveRed = Color(red: 1.0, green: 0.271, blue: 0.227)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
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
                    .foregroundStyle(accentBeam)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var connectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle()
                    .fill(store.isExternalDisplayConnected ? liveRed : Color.white.opacity(0.28))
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
                                    .foregroundStyle(.white)
                            }
                        }
                        if let letterboxed = store.letterboxedOutputResolutionLabel {
                            Text("Projected area \(letterboxed) · black letterbox bars")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(Color.white.opacity(0.56))
                        } else {
                            Text("Clean full-frame output · zero editor chrome")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.56))
                        }
                    } else {
                        Text("No external display")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Plug in USB-C to HDMI or pick an AirPlay receiver below.")
                            .font(.caption)
                            .foregroundStyle(Color.white.opacity(0.56))
                    }
                }

                Spacer(minLength: 8)
            }

            Divider().overlay(Color.white.opacity(0.1))

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("AirPlay Display")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                    Text("Wired USB-C/HDMI connects automatically; AirPlay adds ~200 ms latency.")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.56))
                }

                Spacer(minLength: 8)

                AirPlayRoutePickerView()
                    .frame(width: 44, height: 44)
                    .background(surfaceRaised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .accessibilityLabel("Choose AirPlay display")
            }
        }
        .padding(14)
        .background(surfacePanel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var aspectSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CANVAS ASPECT")
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(Color.white.opacity(0.56))

            HStack(spacing: 8) {
                ForEach(CanvasAspect.allCases) { aspect in
                    let isSelected = store.projectionSettings.aspect == aspect
                    Button {
                        store.setProjectionAspect(aspect)
                    } label: {
                        Text(aspect.displayName)
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(
                                isSelected ? accentBeam : surfaceRaised,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                            .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.92))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Canvas aspect \(aspect.displayName)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }

            Text("Editor and projector lock to the same rectangle with true black bars outside the frame. Saved with the project.")
                .font(.caption)
                .foregroundStyle(Color.white.opacity(0.56))
        }
        .padding(14)
        .background(surfacePanel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var calibrationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("WALL ALIGNMENT")
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(Color.white.opacity(0.56))

            Button {
                store.toggleTestPattern()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "grid")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(store.projectionSettings.showsTestPattern ? Color.black : accentBeam)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Calibration Test Pattern")
                            .font(.subheadline.weight(.semibold))
                        Text("Throws a square grid, crosshair, and framing border instead of art.")
                            .font(.caption)
                            .opacity(0.78)
                    }

                    Spacer()

                    Text(store.projectionSettings.showsTestPattern ? "ON" : "OFF")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            store.projectionSettings.showsTestPattern
                                ? Color.black.opacity(0.18)
                                : Color.white.opacity(0.08),
                            in: Capsule()
                        )
                }
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(
                    store.projectionSettings.showsTestPattern ? accentBeam : surfaceRaised,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .foregroundStyle(store.projectionSettings.showsTestPattern ? Color.black : Color.white)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle calibration test pattern")
        }
        .padding(14)
        .background(surfacePanel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var nudgeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("NUDGE ALL QUADS")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(Color.white.opacity(0.56))

                Spacer()

                HStack(spacing: 6) {
                    ForEach(NudgeStep.allCases) { step in
                        let selected = nudgeStep == step
                        Button {
                            nudgeStep = step
                        } label: {
                            Text(step.label)
                                .font(.caption.weight(.semibold).monospacedDigit())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    selected ? accentBeam : surfaceRaised,
                                    in: Capsule()
                                )
                                .foregroundStyle(selected ? Color.black : Color.white.opacity(0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }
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

                        Button {
                            store.undo()
                        } label: {
                            Image(systemName: "arrow.uturn.backward")
                                .font(.subheadline.weight(.semibold))
                                .frame(width: 52, height: 44)
                                .background(surfaceRaised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .foregroundStyle(store.canUndo ? Color.white : Color.white.opacity(0.28))
                        }
                        .buttonStyle(.plain)
                        .disabled(!store.canUndo)
                        .accessibilityLabel("Undo nudge")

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
                        .foregroundStyle(.white)
                    Text("Moves every quad together and stops cleanly at the canvas boundary so nothing spills off the wall.")
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.56))
                }
            }
        }
        .padding(14)
        .background(surfacePanel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func nudgeButton(systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline.weight(.semibold))
                .frame(width: 52, height: 44)
                .background(surfaceRaised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
