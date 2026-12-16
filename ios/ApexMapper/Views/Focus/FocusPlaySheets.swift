import SwiftUI
import ApexCore
import ApexRender

/// Sub-tools opened from the Focus Play source strip (`Layers`, `FX`, `••• More`).
enum FocusPlaySheet: String, Identifiable {
    case more
    case mixer
    case crop
    case assign
    case layers
    case effects

    var id: String { rawValue }
}

/// Preview monitor options shared by Play Mixer / Effects sheets.
enum FocusPreviewMonitor: String, CaseIterable, Identifiable {
    case projector = "Projector"
    case source = "Source"
    case split = "Split"

    var id: String { rawValue }
}

/// `•••` More Tools sheet mirroring `FocusMore.tsx` cleanly in native SwiftUI.
struct FocusMoreSheetView: View {
    @ObservedObject var store: ProjectStore
    let onSelectTool: (FocusPlaySheet) -> Void
    let onOpenBrowser: () -> Void
    let onOpenScenes: () -> Void
    @Environment(\.dismiss) private var dismiss

    private struct ToolRow: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let systemImage: String
        let action: () -> Void
    }

    var body: some View {
        let slotName = store.activeSlot.map { PlayStyle.sourceTitle(for: $0.input) } ?? "No active visual"
        let rows: [ToolRow] = [
            ToolRow(id: "mixer", title: "Mixer", subtitle: "Fine sliders, presets, and randomize", systemImage: "slider.horizontal.3") {
                onSelectTool(.mixer)
            },
            ToolRow(id: "crop", title: "Crop", subtitle: "Frame the source visual or configure mask", systemImage: "crop") {
                onSelectTool(.crop)
            },
            ToolRow(id: "assign", title: "Assign surfaces", subtitle: "Choose which mapped shapes show this layer", systemImage: "square.on.square.intersection.dashed") {
                onSelectTool(.assign)
            },
            ToolRow(id: "layers", title: "Layers", subtitle: "Add, hide, duplicate, or reorder visuals", systemImage: "square.3.layers.3d") {
                onSelectTool(.layers)
            },
            ToolRow(id: "visuals", title: "Visuals", subtitle: "Browse 49 shaders, solid color, or import media", systemImage: "square.grid.2x2") {
                onOpenBrowser()
            },
            ToolRow(id: "effects", title: "Effects", subtitle: "Add pre-crop or post-crop real-time FX", systemImage: "waveform.path.ecg") {
                onSelectTool(.effects)
            },
            ToolRow(
                id: "scenes",
                title: "Scenes",
                subtitle: "Active: \(store.activeScene?.name ?? "Scene 1") · Capture, recall, rename, or delete",
                systemImage: "film.stack"
            ) {
                onOpenScenes()
            }
        ]

        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(rows) { row in
                        Button {
                            row.action()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: row.systemImage)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(FocusTheme.Palette.voltSurface)
                                    .frame(width: 34, height: 34)
                                    .background(FocusTheme.Palette.volt.opacity(0.10), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(row.title)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(ApexTheme.Palette.ink)
                                    Text(row.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundStyle(FocusTheme.Palette.textSecondary)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(FocusTheme.Palette.textMuted)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(ApexPressStyle())
                    }
                }
                .padding(16)
            }
            .background(FocusTheme.Palette.obsidian.ignoresSafeArea())
            .navigationTitle("More Tools")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text("More Tools")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                        Text(slotName)
                            .font(.system(size: 11))
                            .foregroundStyle(FocusTheme.Palette.textSecondary)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 32, height: 32)
                            .background(FocusTheme.Palette.chip, in: Circle())
                    }
                    .accessibilityLabel("Close more tools")
                }
            }
        }
        .preferredColorScheme(ApexTheme.colorScheme)
    }
}

/// Hosts Mixer, Crop, Assign Surfaces, Layers, or Effects inside a focused sheet with live controls.
struct FocusPlayToolSheet: View {
    @ObservedObject var store: ProjectStore
    let tool: FocusPlaySheet
    @Binding var monitor: FocusPreviewMonitor
    let onOpenBrowser: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if tool == .mixer || tool == .effects {
                        monitorBar
                    }
                    toolBody
                }
                .padding(16)
            }
            .background(FocusTheme.Palette.obsidian.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 32, height: 32)
                            .background(FocusTheme.Palette.chip, in: Circle())
                    }
                    .accessibilityLabel("Done")
                }
            }
        }
        .preferredColorScheme(ApexTheme.colorScheme)
    }

    private var title: String {
        switch tool {
        case .more: return "More Tools"
        case .mixer: return "Mixer"
        case .crop: return "Crop & Fit"
        case .assign: return "Assign Surfaces"
        case .layers: return "Visual Layers"
        case .effects: return "Effects"
        }
    }

    private var monitorBar: some View {
        HStack(spacing: 4) {
            ForEach(FocusPreviewMonitor.allCases) { item in
                let isSelected = monitor == item
                Button {
                    monitor = item
                } label: {
                    Text(item.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(isSelected ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            isSelected ? FocusTheme.Palette.volt : Color.clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    @ViewBuilder
    private var toolBody: some View {
        switch tool {
        case .mixer:
            if let slot = store.activeSlot {
                PlayAdjustPanel(store: store, slot: slot) {
                    dismiss()
                    onOpenBrowser(false)
                }
            }
        case .crop:
            if let slot = store.activeSlot {
                PlayFitPanel(store: store, slot: slot)
            }
        case .effects:
            if let slot = store.activeSlot {
                PlayEffectsPanel(store: store, slot: slot)
            }
        case .assign:
            assignSurfacesContent
        case .layers:
            layersContent
        case .more:
            EmptyView()
        }
    }

    // MARK: - Assign Surfaces

    private var assignSurfacesContent: some View {
        let warps = store.document.mapping.warpViews
        let assigned = store.activeSlot?.assignedIDs(in: warps) ?? []
        let bgFill = store.activeSlot?.fillViewEnabled == true
        let allSelected = assigned.count == warps.count && !warps.isEmpty

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Button {
                    store.toggleActiveSlotBackgroundFill()
                } label: {
                    Label("Background Fill", systemImage: "rectangle.inset.filled")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(bgFill ? FocusTheme.Palette.voltInk : ApexTheme.Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(
                            bgFill ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }
                .buttonStyle(.plain)

                Button {
                    store.setAssignedShapes(allSelected ? [] : Set(warps.map(\.warpID)))
                } label: {
                    Text(allSelected ? "Clear All" : "Select All")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                ForEach(Array(warps.enumerated()), id: \.element.warpID) { index, warp in
                    let isOn = assigned.contains(warp.warpID)
                    let label = FocusTheme.surfaceLabel(
                        for: warp,
                        index: index,
                        totalCount: warps.count,
                        documentName: store.document.name
                    )
                    Button {
                        store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                    } label: {
                        VStack(spacing: 8) {
                            ShapeGlyph(warp: warp, canvasAspect: store.effectiveCanvasAspectRatio)
                                .fill(isOn ? FocusTheme.Palette.volt : ApexTheme.Palette.ink(0.45))
                                .frame(width: 34, height: 34)
                            Text(label)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(isOn ? ApexTheme.Palette.ink : FocusTheme.Palette.textSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, minHeight: 82)
                        .background(
                            isOn ? FocusTheme.Palette.volt.opacity(0.14) : FocusTheme.Palette.navPill,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(isOn ? FocusTheme.Palette.voltSurface : FocusTheme.Palette.hairline, lineWidth: isOn ? 1.8 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(label)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
    }

    // MARK: - Visual Layers (Slots)

    private var layersContent: some View {
        let slots = store.document.play.slots
        return VStack(spacing: 10) {
            Button {
                dismiss()
                onOpenBrowser(true)
            } label: {
                Label("Add Visual Layer", systemImage: "plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.voltInk)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(FocusTheme.Palette.volt, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(ApexPressStyle())

            ForEach(Array(slots.enumerated()), id: \.element.slotID) { idx, slot in
                let isActive = idx == store.activeSlotIndex
                HStack(spacing: 12) {
                    Button {
                        store.selectSlot(at: idx)
                    } label: {
                        HStack(spacing: 12) {
                            ThumbnailView(subject: .render(.slot(slot)), renderSize: CGSize(width: 96, height: 54))
                                .frame(width: 52, height: 40)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(isActive ? FocusTheme.Palette.voltSurface : FocusTheme.Palette.hairline, lineWidth: isActive ? 2 : 1)
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(PlayStyle.sourceTitle(for: slot.input))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(ApexTheme.Palette.ink)
                                    .lineLimit(1)
                                Text("Layer \(idx + 1) · \(Int((slot.opacity * 100).rounded()))%")
                                    .font(.system(size: 12))
                                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                            }
                            Spacer(minLength: 4)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.toggleSlotVisibility(id: slot.slotID)
                    } label: {
                        Image(systemName: slot.isVisible ? "eye" : "eye.slash")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(slot.isVisible ? ApexTheme.Palette.ink : FocusTheme.Palette.textMuted)
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(slot.isVisible ? "Hide layer" : "Show layer")

                    Menu {
                        Button {
                            store.selectSlot(at: idx)
                            dismiss()
                            onOpenBrowser(false)
                        } label: {
                            Label("Replace Visual", systemImage: "arrow.left.arrow.right")
                        }
                        Button {
                            store.duplicateSlot(id: slot.slotID)
                        } label: {
                            Label("Duplicate", systemImage: "plus.square.on.square")
                        }
                        Button {
                            store.moveSlot(from: idx, to: idx - 1)
                        } label: {
                            Label("Move Backward", systemImage: "arrow.up")
                        }
                        .disabled(idx <= 0)
                        Button {
                            store.moveSlot(from: idx, to: idx + 1)
                        } label: {
                            Label("Move Forward", systemImage: "arrow.down")
                        }
                        .disabled(idx + 1 >= slots.count)
                        Button {
                            store.selectSlot(at: idx)
                            store.resetActiveSlotAdjustments()
                        } label: {
                            Label("Reset Layer", systemImage: "arrow.counterclockwise")
                        }
                        Divider()
                        Button(role: .destructive) {
                            store.removeSlot(id: slot.slotID)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .disabled(slots.count <= 1)
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(FocusTheme.Palette.textSecondary)
                            .frame(width: 36, height: 36)
                    }
                    .accessibilityLabel("Layer options")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isActive ? FocusTheme.Palette.chip : FocusTheme.Palette.navPill,
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isActive ? FocusTheme.Palette.voltSurface.opacity(0.65) : FocusTheme.Palette.hairline, lineWidth: 1)
                )
            }
        }
    }
}
