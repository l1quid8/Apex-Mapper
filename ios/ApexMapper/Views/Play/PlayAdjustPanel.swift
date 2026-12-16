import SwiftUI
import ApexCore
import ApexRender

/// Adjust panel matching Lazy Lighting v4.3:
/// Presets pill strip (`+`, `Preset A`, `Preset B`, `Preset C`, custom presets, `Random`)
/// followed by rounded parameter slider cards (`Opacity`, `Speed`, `Density`, `Glow`, `Hue`, `Saturation`, `Brightness`).
/// Tapping any parameter label opens a focused detail sheet.
struct PlayAdjustPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot
    var onOpenBrowser: () -> Void

    @State private var activeUndoParam: String?
    @State private var inspectingParam: TimelineParamKind?

    var body: some View {
        let params = slot.adjustParams
        VStack(spacing: 10) {
            presetStrip

            sliderCard(
                param: .opacity,
                title: "Opacity",
                icon: "drop.halffull",
                value: Binding(
                    get: { slot.opacity },
                    set: { store.setActiveSlotOpacity($0) }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((slot.opacity * 100).rounded()))"
            )

            sliderCard(
                param: .speed,
                title: "Speed",
                icon: "speedometer",
                value: Binding(
                    get: { params.speed },
                    set: { v in store.updateActiveSlotAdjust { $0.speed = v } }
                ),
                range: -1.0...1.0,
                displayText: "\(Int((params.speed * 100).rounded()))"
            )

            sliderCard(
                param: .density,
                title: "Density",
                icon: "circle.grid.3x3",
                value: Binding(
                    get: { params.density },
                    set: { v in store.updateActiveSlotAdjust { $0.density = v } }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((params.density * 100).rounded()))"
            )

            sliderCard(
                param: .glow,
                title: "Glow",
                icon: "sparkles",
                value: Binding(
                    get: { params.glow },
                    set: { v in store.updateActiveSlotAdjust { $0.glow = v } }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((params.glow * 100).rounded()))"
            )

            sliderCard(
                param: .hue,
                title: "Hue",
                icon: "paintpalette",
                value: Binding(
                    get: { params.hue },
                    set: { v in store.updateActiveSlotAdjust { $0.hue = v } }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((params.hue * 360).rounded()))"
            )

            sliderCard(
                param: .saturation,
                title: "Saturation",
                icon: "dial.medium",
                value: Binding(
                    get: { params.saturation },
                    set: { v in store.updateActiveSlotAdjust { $0.saturation = v } }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((params.saturation * 100).rounded()))"
            )

            sliderCard(
                param: .brightness,
                title: "Brightness",
                icon: "sun.max",
                value: Binding(
                    get: { params.brightness },
                    set: { v in store.updateActiveSlotAdjust { $0.brightness = v } }
                ),
                range: 0.0...1.0,
                displayText: "\(Int((params.brightness * 100).rounded()))"
            )
        }
        .sheet(item: $inspectingParam) { param in
            ParameterDetailSheet(store: store, slot: slot, param: param)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Presets Strip

    private var presetStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    store.saveCurrentAsAdjustPreset()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.onAction)
                        .frame(width: 34, height: 34)
                        .background(ApexTheme.Palette.action, in: Circle())
                }
                .buttonStyle(ApexPressStyle())
                .accessibilityLabel("New Preset")

                ForEach(SlotAdjustPreset.builtInPresets + store.customAdjustPresets) { preset in
                    Button {
                        store.applyAdjustPreset(preset)
                    } label: {
                        Text(preset.name)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(ApexTheme.Palette.textPrimary)
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(ApexTheme.Palette.raised, in: Capsule())
                            .overlay(Capsule().stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1))
                    }
                    .buttonStyle(ApexPressStyle())
                }

                Button {
                    store.randomizeActiveSlotAdjustParams()
                } label: {
                    Text("Random")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(ApexTheme.Palette.raised, in: Capsule())
                        .overlay(Capsule().stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1))
                }
                .buttonStyle(ApexPressStyle())
            }
            .padding(.vertical, 2)
        }
    }

    // MARK: - Slider Card

    private func sliderCard(
        param: TimelineParamKind,
        title: String,
        icon: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        displayText: String
    ) -> some View {
        HStack(spacing: 10) {
            Button {
                inspectingParam = param
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .frame(width: 22)
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .lineLimit(1)
                }
                .frame(width: 108, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Slider(
                value: value,
                in: range,
                onEditingChanged: { editing in
                    if editing && activeUndoParam != param.rawValue {
                        activeUndoParam = param.rawValue
                        store.pushUndoSnapshot()
                    } else if !editing && activeUndoParam == param.rawValue {
                        activeUndoParam = nil
                    }
                }
            )
            .tint(ApexTheme.Palette.action)
            .accessibilityLabel(title)
            .accessibilityValue(displayText)

            Text(displayText)
                .font(ApexTheme.numberFont(13))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .frame(width: 38, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 56)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1)
        )
    }
}

// MARK: - Parameter Detail Sheet (Lazy Lighting tap-parameter sheet)

private struct ParameterDetailSheet: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot
    let param: TimelineParamKind
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false

    private var currentValue: Double {
        param.normalizedValue(from: store.activeSlot ?? slot)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                ApexMetalView(
                    document: store.presentationDocument,
                    selectedWarpID: nil,
                    mode: .sourcePreview,
                    videoPool: store.videoPool,
                    showsTestPattern: false,
                    renderClock: store.renderClock,
                    syncVideoPool: false,
                    watermark: store.previewWatermark
                )
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .frame(maxHeight: 150)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(Int((currentValue * 100).rounded()))%")
                        .font(ApexTheme.numberFont(13))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(ApexTheme.Palette.raised, in: Capsule())

                    Slider(
                        value: Binding(
                            get: { currentValue },
                            set: { v in
                                guard var active = store.activeSlot else { return }
                                param.apply(normalizedValue: v, to: &active)
                                if param == .opacity {
                                    store.setActiveSlotOpacity(active.opacity)
                                } else {
                                    store.setActiveSlotAdjustParams(active.adjustParams, recordUndo: false)
                                }
                            }
                        ),
                        in: 0.0...1.0,
                        onEditingChanged: { editing in
                            if editing && !isEditing { store.pushUndoSnapshot() }
                            isEditing = editing
                        }
                    )
                    .tint(ApexTheme.Palette.action)
                }
                .padding(16)
                .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                if let clip = store.clips.first(where: { $0.sceneID == store.activeSceneID }) {
                    Button {
                        store.addClipParamLane(clipID: clip.id, slotID: slot.slotID, param: param)
                        store.statusMessage = "Added \(param.displayName) curve to Timeline"
                        dismiss()
                    } label: {
                        Label("Animate \(param.displayName) in Timeline", systemImage: "waveform.path.ecg")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.onAction)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(ApexPressStyle())
                }

                Spacer(minLength: 0)
            }
            .padding(16)
            .background(ApexTheme.Palette.base.ignoresSafeArea())
            .navigationTitle(param.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 32, height: 32)
                            .background(ApexTheme.Palette.raised, in: Circle())
                    }
                }
            }
        }
        .preferredColorScheme(ApexTheme.colorScheme)
    }
}

// MARK: - Preserved Crop Math Helper (used by PlayFitPanel & tests)

struct PlayCropEditor: View {
    enum Handle: Hashable, CaseIterable {
        case topLeft, top, topRight, right, bottomRight, bottom, bottomLeft, left, body
    }

    @ObservedObject var store: ProjectStore
    let input: VisualInput
    let crop: NormalizedRect

    private static let minSize = 0.05

    var body: some View {
        EmptyView()
    }

    /// Moves the dragged edges of `base` by `(dx, dy)` while the opposite edges stay pinned.
    static func resize(_ base: NormalizedRect, handle: Handle, dx: Double, dy: Double) -> NormalizedRect {
        var minX = base.minX, maxX = base.maxX, minY = base.minY, maxY = base.maxY

        if handle == .body {
            let x = min(max(base.x + dx, 0), 1 - base.w)
            let y = min(max(base.y + dy, 0), 1 - base.h)
            return NormalizedRect(x: x, y: y, w: base.w, h: base.h)
        }

        let movesLeft = [.topLeft, .left, .bottomLeft].contains(handle)
        let movesRight = [.topRight, .right, .bottomRight].contains(handle)
        let movesTop = [.topLeft, .top, .topRight].contains(handle)
        let movesBottom = [.bottomLeft, .bottom, .bottomRight].contains(handle)

        if movesLeft { minX = min(max(base.minX + dx, 0), base.maxX - minSize) }
        if movesRight { maxX = max(min(base.maxX + dx, 1), base.minX + minSize) }
        if movesTop { minY = min(max(base.minY + dy, 0), base.maxY - minSize) }
        if movesBottom { maxY = max(min(base.maxY + dy, 1), base.minY + minSize) }

        return NormalizedRect(x: minX, y: minY, w: maxX - minX, h: maxY - minY)
    }
}
