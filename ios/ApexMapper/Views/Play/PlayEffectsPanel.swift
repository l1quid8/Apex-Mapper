import SwiftUI
import ApexCore

/// Effects panel matching Lazy Lighting v4.3:
/// `Pre-Crop | Post-Crop` segmented pill + mint-green `About Effects` button,
/// followed by a vertical list of rounded toggle cards (Tile, Slide, Kaleidoscope, Rotate, Zoom, Blur,
/// B&W, Invert, Color Cycle, plus CRT / Fisheye / Vintage). Enabled effects float to the top with
/// inline sliders and reorder controls when 2+ effects are active in the current bucket.
struct PlayEffectsPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot

    @State private var viewingPreCrop = true
    @State private var showAboutEffects = false
    @State private var activeUndoFXKey: String?

    /// Exact Lazy Lighting effect order first, followed by extra Apex FX.
    private static let orderedKinds: [PostFXKind] = [
        .tile, .slide, .kaleido, .rotate, .zoom, .gaussianBlur, .blackAndWhite, .invert, .colorCycle,
        .crt, .fisheye, .vintage
    ]

    private var split: Int { min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count) }

    private var bucketIndices: Range<Int> {
        viewingPreCrop ? (0..<split) : (split..<slot.fxStack.count)
    }

    var body: some View {
        let activeEntries: [(index: Int, item: FXItem)] = bucketIndices.map { ($0, slot.fxStack[$0]) }
        let activeKinds = Set(activeEntries.compactMap { $0.item.postFXKind })
        let inactiveKinds = Self.orderedKinds.filter { !activeKinds.contains($0) }
        let canReorder = activeEntries.count > 1

        VStack(spacing: 10) {
            topHeader

            // Active effects in execution order (top to bottom)
            ForEach(Array(activeEntries.enumerated()), id: \.element.index) { localPos, entry in
                activeEffectCard(
                    stackIndex: entry.index,
                    localPosition: localPos,
                    bucketCount: activeEntries.count,
                    item: entry.item,
                    showReorder: canReorder
                )
            }

            // Inactive effects ready to tap/toggle ON
            ForEach(inactiveKinds) { kind in
                inactiveEffectRow(kind: kind)
            }
        }
        .sheet(isPresented: $showAboutEffects) {
            AboutEffectsSheet()
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Top Segmented Bar + About Effects

    private var topHeader: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                bucketSegment("Pre-Crop", isSelected: viewingPreCrop) { viewingPreCrop = true }
                bucketSegment("Post-Crop", isSelected: !viewingPreCrop) { viewingPreCrop = false }
            }
            .padding(3)
            .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

            Button {
                showAboutEffects = true
            } label: {
                Text("About Effects")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.activeTab)
                    .lineLimit(1)
                    .frame(minHeight: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("About Effects")
        }
        .padding(.bottom, 4)
    }

    private func bucketSegment(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(isSelected ? ApexTheme.Palette.action : Color.clear, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Active Effect Card (Expanded with Inline Sliders)

    private func activeEffectCard(
        stackIndex: Int,
        localPosition: Int,
        bucketCount: Int,
        item: FXItem,
        showReorder: Bool
    ) -> some View {
        let kind = item.postFXKind
        let title = displayTitle(for: kind, fallback: item.kind)
        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                if showReorder {
                    Menu {
                        Button {
                            _ = store.moveFX(from: stackIndex, to: stackIndex - 1)
                        } label: {
                            Label("Move Up", systemImage: "arrow.up")
                        }
                        .disabled(localPosition == 0)
                        Button {
                            _ = store.moveFX(from: stackIndex, to: stackIndex + 1)
                        } label: {
                            Label("Move Down", systemImage: "arrow.down")
                        }
                        .disabled(localPosition + 1 >= bucketCount)
                        Divider()
                        Button {
                            store.moveFXAcrossCropBoundary(at: stackIndex)
                        } label: {
                            Label(viewingPreCrop ? "Move to Post-Crop" : "Move to Pre-Crop", systemImage: "arrow.left.arrow.right")
                        }
                        Button(role: .destructive) {
                            store.removeFX(at: stackIndex)
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(ApexTheme.Palette.textTertiary)
                            .frame(width: 24, height: 32)
                    }
                    .accessibilityLabel("Reorder \(title)")
                }

                Image(systemName: symbolName(for: kind))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.ink)
                    .frame(width: 22)

                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.ink)

                Spacer(minLength: 0)

                Toggle("", isOn: Binding(
                    get: { item.isEnabled },
                    set: { isOn in
                        if !isOn {
                            store.removeFX(at: stackIndex)
                        } else if !item.isEnabled {
                            store.toggleFXEnabled(at: stackIndex)
                        }
                    }
                ))
                .labelsHidden()
                .tint(ApexTheme.Palette.action)
                .accessibilityLabel(title)
            }

            if item.isEnabled, let kind {
                effectSliders(stackIndex: stackIndex, kind: kind, item: item)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func effectSliders(stackIndex: Int, kind: PostFXKind, item: FXItem) -> some View {
        switch kind {
        case .tile:
            nestedSliderRow(
                label: "Tiles",
                value: Binding(
                    get: { min(max(item.resolvedParam1, 2.0), 10.0) },
                    set: { store.setFXParam1(at: stackIndex, value: $0.rounded()) }
                ),
                range: 2.0...10.0,
                step: 1.0,
                display: "\(Int(min(max(item.resolvedParam1, 2.0), 10.0).rounded()))",
                undoKey: "tile-\(stackIndex)"
            )
        case .slide:
            SlideDirectionPadView(
                speedX: min(max(item.resolvedParam1, -1.0), 1.0),
                speedY: min(max(item.resolvedSlideSpeedY, -1.0), 1.0),
                onEditingChanged: { handleUndoEditing($0, key: "slide-\(stackIndex)") },
                onChange: { store.setFXSlideVelocity(at: stackIndex, speedX: $0, speedY: $1) }
            )
        case .kaleido:
            nestedSliderRow(
                label: "Slices",
                value: Binding(
                    get: { min(max(item.resolvedParam1, 2.0), 64.0) },
                    set: { store.setFXParam1(at: stackIndex, value: $0.rounded()) }
                ),
                range: 2.0...64.0,
                step: 1.0,
                display: "\(Int(min(max(item.resolvedParam1, 2.0), 64.0).rounded()))",
                undoKey: "kaleido-\(stackIndex)"
            )
        case .rotate:
            nestedSliderRow(
                label: "Speed",
                value: Binding(
                    get: { min(max(item.resolvedParam1, -1.0), 1.0) },
                    set: { store.setFXParam1(at: stackIndex, value: $0) }
                ),
                range: -1.0...1.0,
                step: nil,
                display: "\(Int((item.resolvedParam1 * 100).rounded()))",
                undoKey: "rotate-\(stackIndex)"
            )
        case .zoom:
            nestedSliderRow(
                label: "Amount",
                value: Binding(
                    get: { min(max(item.resolvedParam1, 0.5), 4.0) },
                    set: { store.setFXParam1(at: stackIndex, value: $0) }
                ),
                range: 0.5...4.0,
                step: nil,
                display: String(format: "%.1fx", min(max(item.resolvedParam1, 0.5), 4.0)),
                undoKey: "zoom-\(stackIndex)"
            )
        case .gaussianBlur:
            nestedSliderRow(
                label: "Blur",
                value: Binding(
                    get: { min(max(item.resolvedParam1, 0.0), 8.0) },
                    set: { store.setFXParam1(at: stackIndex, value: $0) }
                ),
                range: 0.0...8.0,
                step: nil,
                display: "\(Int((item.resolvedParam1 * 12.5).rounded()))",
                undoKey: "blur-\(stackIndex)"
            )
        case .blackAndWhite:
            nestedSliderRow(
                label: "Amount",
                value: Binding(
                    get: { item.resolvedIntensity },
                    set: { store.setFXIntensity(at: stackIndex, intensity: $0) }
                ),
                range: 0.0...1.0,
                step: nil,
                display: "\(Int((item.resolvedIntensity * 100).rounded()))",
                undoKey: "bw-\(stackIndex)"
            )
        case .invert:
            EmptyView()
        case .colorCycle:
            VStack(spacing: 8) {
                nestedSliderRow(
                    label: "Speed",
                    value: Binding(
                        get: { min(max(item.resolvedParam1, 0.0), 2.0) },
                        set: { store.setFXParam1(at: stackIndex, value: $0) }
                    ),
                    range: 0.0...2.0,
                    step: nil,
                    display: "\(Int((item.resolvedParam1 * 50).rounded()))",
                    undoKey: "cc-speed-\(stackIndex)"
                )
                nestedSliderRow(
                    label: "Amount",
                    value: Binding(
                        get: { item.resolvedIntensity },
                        set: { store.setFXIntensity(at: stackIndex, intensity: $0) }
                    ),
                    range: 0.0...1.0,
                    step: nil,
                    display: "\(Int((item.resolvedIntensity * 100).rounded()))",
                    undoKey: "cc-amt-\(stackIndex)"
                )
            }
        case .crt, .fisheye, .vintage:
            nestedSliderRow(
                label: "Amount",
                value: Binding(
                    get: { item.resolvedIntensity },
                    set: { store.setFXIntensity(at: stackIndex, intensity: $0) }
                ),
                range: 0.0...1.0,
                step: nil,
                display: "\(Int((item.resolvedIntensity * 100).rounded()))",
                undoKey: "fx-\(stackIndex)"
            )
        }
    }

    private func nestedSliderRow(
        label: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double?,
        display: String,
        undoKey: String
    ) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .frame(width: 72, alignment: .leading)

            Group {
                if let step {
                    Slider(value: value, in: range, step: step) { editing in
                        handleUndoEditing(editing, key: undoKey)
                    }
                } else {
                    Slider(value: value, in: range) { editing in
                        handleUndoEditing(editing, key: undoKey)
                    }
                }
            }
            .tint(ApexTheme.Palette.action)

            Text(display)
                .font(ApexTheme.numberFont(13))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 46)
        .background(ApexTheme.Palette.wash(0.03), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(ApexTheme.Palette.wash(0.10), lineWidth: 1)
        )
    }

    private func handleUndoEditing(_ editing: Bool, key: String) {
        if editing && activeUndoFXKey != key {
            activeUndoFXKey = key
            store.pushUndoSnapshot()
        } else if !editing && activeUndoFXKey == key {
            activeUndoFXKey = nil
        }
    }

    // MARK: - Inactive Effect Row

    private func inactiveEffectRow(kind: PostFXKind) -> some View {
        let title = displayTitle(for: kind, fallback: kind.displayName)
        return Button {
            store.setFXKindEnabled(kind, enabled: true, preCrop: viewingPreCrop)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: symbolName(for: kind))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .frame(width: 22)
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 52)
            .background(ApexTheme.Palette.panel.opacity(0.72), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Add \(title)")
        .accessibilityHint(viewingPreCrop ? "Adds to Pre-Crop effects" : "Adds to Post-Crop effects")
    }

    private func displayTitle(for kind: PostFXKind?, fallback: String) -> String {
        guard let kind else { return fallback }
        switch kind {
        case .kaleido: return "Kaleidoscope"
        default: return kind.displayName
        }
    }

    private func symbolName(for kind: PostFXKind?) -> String {
        guard let kind else { return "sparkles" }
        switch kind {
        case .tile: return "square.grid.3x3.fill"
        case .slide: return "arrow.up.and.down.and.arrow.left.and.right"
        case .kaleido: return "hexagon.fill"
        case .rotate: return "rotate.right"
        case .zoom: return "plus.magnifyingglass"
        case .gaussianBlur: return "drop"
        case .blackAndWhite: return "circle.lefthalf.filled"
        case .invert: return "circle.righthalf.filled"
        case .colorCycle: return "paintpalette.fill"
        default: return kind.symbolName
        }
    }
}

// MARK: - About Effects Sheet ("FX and Crop")

private struct AboutEffectsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    explainerBlock(
                        title: "Pre-Crop",
                        body: "Effects run on the whole visual first, then the crop cuts out your part, so the effect can get cut off at the crop edges.",
                        isPostCrop: false
                    )
                    explainerBlock(
                        title: "Post-Crop",
                        body: "The crop happens first, then effects run on just the cropped part, so the effect fits inside the crop.",
                        isPostCrop: true
                    )
                }
                .padding(20)
            }
            .background(ApexTheme.Palette.base.ignoresSafeArea())
            .navigationTitle("FX and Crop")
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
                    .accessibilityLabel("Close")
                }
            }
        }
        .preferredColorScheme(ApexTheme.colorScheme)
    }

    private func explainerBlock(title: String, body: String, isPostCrop: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(ApexTheme.Palette.ink)
            Text(body)
                .font(.system(size: 14))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(ApexTheme.Palette.stage)
                    .frame(height: 100)
                let spread: CGFloat = isPostCrop ? 18 : 42
                ZStack {
                    ForEach([(CGFloat(-1), CGFloat(-1)), (1, -1), (-1, 1), (1, 1)], id: \.0) { pair in
                        Circle()
                            .fill(ApexTheme.Palette.action.opacity(isPostCrop ? 0.9 : 0.45))
                            .overlay(Circle().stroke(ApexTheme.Palette.activeTab, lineWidth: 1.5).padding(4))
                            .frame(width: 34, height: 34)
                            .offset(x: pair.0 * spread, y: pair.1 * 20)
                    }
                    Rectangle()
                        .stroke(ApexTheme.Palette.stageInk, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                        .frame(width: 78, height: 78)
                }
            }
        }
    }
}
