import SwiftUI
import ApexCore

/// Effects panel: one ordered FX chain with a fixed crop marker (pre-crop left, post-crop right),
/// a detail card for the tapped effect and an add-effect grid of every `PostFXKind`.
struct PlayEffectsPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot

    @State private var selectedIndex: Int?
    @State private var addBeforeCrop = false
    @State private var isEditingIntensity = false

    private var split: Int { min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count) }

    private var validSelection: Int? {
        guard let selectedIndex, slot.fxStack.indices.contains(selectedIndex) else { return nil }
        return selectedIndex
    }

    var body: some View {
        VStack(spacing: ApexTheme.Space.l) {
            VStack(spacing: ApexTheme.Space.s) {
                HStack {
                    PlaySectionLabel(text: "Chain")
                    Text("\(slot.fxStack.count)")
                        .font(ApexTheme.numberFont(12))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                }
                chain
            }

            if let index = validSelection {
                detailCard(index: index, item: slot.fxStack[index])
            }

            addGrid
        }
        .onChange(of: slot.slotID) { selectedIndex = nil }
    }

    // MARK: Chain

    private var chain: some View {
        let split = split
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                if split == 0 {
                    emptySide("Before crop")
                }
                ForEach(0..<split, id: \.self) { idx in
                    chainChip(index: idx, item: slot.fxStack[idx], isPreCrop: true)
                }

                cropMarker

                ForEach(split..<slot.fxStack.count, id: \.self) { idx in
                    chainChip(index: idx, item: slot.fxStack[idx], isPreCrop: false)
                }
                if split == slot.fxStack.count {
                    emptySide("After crop")
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var cropMarker: some View {
        VStack(spacing: 2) {
            Image(systemName: "scissors")
                .font(.system(size: 14, weight: .bold))
            Text("CROP")
                .font(.system(size: 9, weight: .heavy))
                .tracking(0.8)
        }
        .foregroundStyle(ApexTheme.Palette.activeTab)
        .frame(width: 48, height: 56)
        .background(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                .stroke(ApexTheme.Palette.activeTab.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Crop boundary. Effects to the left run before the crop, to the right after it.")
    }

    private func emptySide(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(ApexTheme.Palette.textTertiary)
            .padding(.horizontal, ApexTheme.Space.m)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .stroke(ApexTheme.Palette.hairline, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            )
            .accessibilityHidden(true)
    }

    private func chainChip(index: Int, item: FXItem, isPreCrop: Bool) -> some View {
        let selected = validSelection == index
        let kind = item.postFXKind
        return Button {
            selectedIndex = selected ? nil : index
        } label: {
            VStack(spacing: 4) {
                Image(systemName: kind?.symbolName ?? "questionmark.square.dashed")
                    .font(.system(size: 16, weight: .semibold))
                Text(kind?.displayName ?? item.kind)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(item.isEnabled ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.textTertiary)
            .frame(minWidth: 64, minHeight: 56)
            .padding(.horizontal, ApexTheme.Space.xs)
            .background(
                ApexTheme.Palette.raised.opacity(item.isEnabled ? 1 : 0.5),
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .stroke(selected ? ApexTheme.Palette.activeTab : Color.clear, lineWidth: 2)
            )
            .overlay(alignment: .topTrailing) {
                if !item.isEnabled {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .padding(3)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(kind?.displayName ?? item.kind)
        .accessibilityValue(
            "\(isPreCrop ? "Before crop" : "After crop"), \(item.isEnabled ? "on" : "off"), intensity \(Int((item.resolvedIntensity * 100).rounded())) percent"
        )
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: Detail

    private func detailCard(index: Int, item: FXItem) -> some View {
        let isPreCrop = index < split
        let name = item.postFXKind?.displayName ?? item.kind
        return VStack(spacing: ApexTheme.Space.s) {
            HStack(spacing: ApexTheme.Space.s) {
                Image(systemName: item.postFXKind?.symbolName ?? "questionmark.square.dashed")
                    .foregroundStyle(ApexTheme.Palette.activeTab)
                Text(name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Text(isPreCrop ? "BEFORE CROP" : "AFTER CROP")
                    .font(ApexTheme.sectionLabelFont())
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Spacer(minLength: 0)
                Toggle("", isOn: Binding(
                    get: { item.isEnabled },
                    set: { newValue in
                        if newValue != item.isEnabled { store.toggleFXEnabled(at: index) }
                    }
                ))
                .labelsHidden()
                .tint(ApexTheme.Palette.action)
                .accessibilityLabel(item.isEnabled ? "Disable effect" : "Enable effect")
            }
            .frame(minHeight: ApexTheme.minTarget)

            HStack(spacing: ApexTheme.Space.m) {
                Text("Intensity")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Slider(
                    value: Binding(
                        get: { item.resolvedIntensity },
                        set: { store.setFXIntensity(at: index, intensity: $0) }
                    ),
                    in: 0.0...1.0,
                    onEditingChanged: { editing in
                        if editing && !isEditingIntensity {
                            store.pushUndoSnapshot()
                        }
                        isEditingIntensity = editing
                    }
                )
                .tint(ApexTheme.Palette.action)
                .disabled(!item.isEnabled)
                .frame(minHeight: ApexTheme.minTarget)
                .accessibilityLabel("Effect intensity")
                .accessibilityValue("\(Int((item.resolvedIntensity * 100).rounded())) percent")
                Text("\(Int((item.resolvedIntensity * 100).rounded()))%")
                    .font(ApexTheme.numberFont(12))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .frame(width: 40, alignment: .trailing)
            }

            HStack {
                Button {
                    if store.moveFX(from: index, to: index - 1) { selectedIndex = index - 1 }
                } label: {
                    Label("Earlier", systemImage: "arrow.left").frame(maxWidth: .infinity, minHeight: 44)
                }
                .disabled(index <= (isPreCrop ? 0 : split))
                Button {
                    if store.moveFX(from: index, to: index + 1) { selectedIndex = index + 1 }
                } label: {
                    Label("Later", systemImage: "arrow.right").frame(maxWidth: .infinity, minHeight: 44)
                }
                .disabled(index + 1 >= (isPreCrop ? split : slot.fxStack.count))
            }
            .font(.footnote.weight(.medium))
            .buttonStyle(.plain)
            HStack(spacing: ApexTheme.Space.s) {
                Button {
                    let currentSplit = split
                    store.moveFXAcrossCropBoundary(at: index)
                    // Pre-crop items land first after the crop; post-crop items land last before it.
                    selectedIndex = isPreCrop ? max(currentSplit - 1, 0) : currentSplit
                } label: {
                    PlayChipLabel(
                        title: isPreCrop ? "Move After Crop" : "Move Before Crop",
                        systemImage: isPreCrop ? "arrow.right" : "arrow.left"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Switch between Pre-Crop and Post-Crop")
                .accessibilityValue(isPreCrop ? "Pre-Crop" : "Post-Crop")

                Button {
                    store.removeFX(at: index)
                    selectedIndex = nil
                } label: {
                    PlayChipLabel(title: "Remove", systemImage: "trash", tint: ApexTheme.Palette.destructive)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove effect")
            }
        }
        .padding(ApexTheme.Space.m)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
    }

    // MARK: Add grid

    private var addGrid: some View {
        VStack(spacing: ApexTheme.Space.s) {
            HStack(spacing: ApexTheme.Space.s) {
                PlaySectionLabel(text: "Add effect")
                placementPicker
            }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: ApexTheme.Space.s), count: 3),
                spacing: ApexTheme.Space.s
            ) {
                ForEach(PostFXKind.allCases) { kind in
                    Button {
                        add(kind)
                    } label: {
                        VStack(spacing: 4) {
                            ThumbnailView(subject: .render(.fxPreview(
                                input: slot.input, cropRect: addBeforeCrop ? .unit : slot.cropRect,
                                fx: FXItem.make(kind)
                            )), renderSize: CGSize(width: 116, height: 66))
                            .aspectRatio(16.0 / 9, contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            Text(kind.displayName)
                                .font(.system(size: 11, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.bottom, 6)
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(
                            ApexTheme.Palette.panel,
                            in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Add \(kind.displayName)")
                    .accessibilityHint(addBeforeCrop ? "Adds before the crop" : "Adds after the crop")
                }
            }
        }
    }

    private var placementPicker: some View {
        HStack(spacing: 2) {
            placementButton(title: "Before", value: true)
            placementButton(title: "After", value: false)
        }
        .padding(2)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous))
        .fixedSize()
    }

    private func placementButton(title: String, value: Bool) -> some View {
        let selected = addBeforeCrop == value
        return Button {
            addBeforeCrop = value
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, ApexTheme.Space.m)
                .frame(minHeight: ApexTheme.minTarget - 4)
                .foregroundStyle(selected ? Color.black : ApexTheme.Palette.textSecondary)
                .background(
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.s - 2, style: .continuous)
                        .fill(selected ? ApexTheme.Palette.activeTab : Color.clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add \(title.lowercased()) crop")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func add(_ kind: PostFXKind) {
        let insertAt = split
        store.addFXToActiveSlot(kind, preCrop: addBeforeCrop)
        if addBeforeCrop {
            selectedIndex = insertAt
        } else {
            selectedIndex = (store.activeSlot?.fxStack.count ?? 1) - 1
        }
    }
}
