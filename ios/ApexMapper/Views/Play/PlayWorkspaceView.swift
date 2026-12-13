import SwiftUI
import ApexCore
import ApexRender

/// Play-mode body under the shell header: inset live preview, resize grip, shape assignment strip,
/// contextual Shapes / Adjust / Effects panels and the bottom slot rail.
struct PlayWorkspaceView: View {
    enum Panel: String, CaseIterable, Identifiable {
        case shapes = "Shapes"
        case adjust = "Adjust"
        case effects = "Effects"
        var id: String { rawValue }
    }

    @ObservedObject var store: ProjectStore
    var onOpenBrowser: () -> Void

    @State private var panel: Panel = .adjust
    /// User-chosen preview height; `nil` uses the default proportion of the available height.
    @State private var previewHeight: CGFloat?
    @State private var gripBaseline: CGFloat?

    private static let minPreview: CGFloat = 120

    var body: some View {
        GeometryReader { geo in
            let available = geo.size.height
            let maxPreview = max(Self.minPreview, available * 0.6)
            let height = min(max(previewHeight ?? available * 0.3, Self.minPreview), maxPreview)

            VStack(spacing: 0) {
                preview
                    .frame(height: height)
                    .padding(.horizontal, ApexTheme.Space.m)
                    .padding(.top, ApexTheme.Space.s)

                grip(currentHeight: height, maxHeight: maxPreview)

                assignmentStrip
                    .padding(.bottom, ApexTheme.Space.s)

                panelTabs
                    .padding(.horizontal, ApexTheme.Space.m)
                    .padding(.bottom, ApexTheme.Space.s)

                ScrollView(.vertical, showsIndicators: false) {
                    panelContent
                        .padding(.horizontal, ApexTheme.Space.m)
                        .padding(.bottom, ApexTheme.Space.m)
                }
                .frame(maxHeight: .infinity)

                Rectangle()
                    .fill(ApexTheme.Palette.hairline)
                    .frame(height: 1)

                PlaySlotRail(store: store)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(ApexTheme.Palette.base)
    }

    // MARK: - Preview

    private var preview: some View {
        ZStack {
            ApexTheme.Palette.stage
            ApexMetalView(
                document: store.document,
                selectedWarpID: nil,
                mode: .editor,
                videoPool: store.videoPool,
                showsTestPattern: store.showsTestPattern
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Live preview")
    }

    private func grip(currentHeight: CGFloat, maxHeight: CGFloat) -> some View {
        Capsule()
            .fill(ApexTheme.Palette.textTertiary)
            .frame(width: 40, height: 5)
            .frame(maxWidth: .infinity)
            .frame(height: 28)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        let base = gripBaseline ?? currentHeight
                        if gripBaseline == nil { gripBaseline = currentHeight }
                        previewHeight = min(max(base + value.translation.height, Self.minPreview), maxHeight)
                    }
                    .onEnded { _ in gripBaseline = nil }
            )
            .accessibilityElement()
            .accessibilityLabel("Preview size")
            .accessibilityValue("\(Int(currentHeight)) points")
            .accessibilityAdjustableAction { direction in
                let step: CGFloat = 40
                switch direction {
                case .increment:
                    previewHeight = min(currentHeight + step, maxHeight)
                case .decrement:
                    previewHeight = max(currentHeight - step, Self.minPreview)
                @unknown default:
                    break
                }
            }
    }

    // MARK: - Assignment strip

    private var assignedIDs: Set<String> {
        Set(store.activeSlot?.selectedWarpIDs ?? [])
    }

    private var assignmentStrip: some View {
        let assigned = assignedIDs
        let warps = store.document.mapping.warpViews
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                ForEach(Array(warps.enumerated()), id: \.element.warpID) { idx, warp in
                    let isOn = assigned.contains(warp.warpID)
                    let color = ApexTheme.quadColor(index: idx)
                    Button {
                        store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isOn ? "checkmark" : "square.dashed")
                                .font(.system(size: 11, weight: .bold))
                            Text("Shape \(idx + 1)")
                                .font(ApexTheme.numberFont(13))
                        }
                        .padding(.horizontal, ApexTheme.Space.m)
                        .frame(minHeight: ApexTheme.minTarget)
                        .foregroundStyle(isOn ? Color.black : color)
                        .background(
                            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                                .fill(isOn ? color : ApexTheme.Palette.panel)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                                .stroke(color.opacity(isOn ? 0 : 0.7), lineWidth: 1.5)
                        )
                        .opacity(warp.isVisible ? 1 : 0.5)
                    }
                    .buttonStyle(.plain)
                    .disabled(store.activeSlot == nil)
                    .accessibilityLabel("Shape \(idx + 1)")
                    .accessibilityValue(isOn ? "Assigned to active slot" : "Not assigned")
                    .accessibilityHint("Toggles whether the active slot plays on this shape")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.horizontal, ApexTheme.Space.m)
        }
    }

    // MARK: - Panel tabs

    private var panelTabs: some View {
        HStack(spacing: 4) {
            ForEach(Panel.allCases) { item in
                let selected = panel == item
                Button {
                    panel = item
                } label: {
                    HStack(spacing: 4) {
                        Text(item.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                        if item == .effects, let count = store.activeSlot?.fxStack.count, count > 0 {
                            Text("\(count)")
                                .font(ApexTheme.numberFont(11))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(
                                    selected ? Color.black.opacity(0.2) : ApexTheme.Palette.raised,
                                    in: Capsule()
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: ApexTheme.minTarget - 4)
                    .foregroundStyle(selected ? Color.black : ApexTheme.Palette.textSecondary)
                    .background(
                        RoundedRectangle(cornerRadius: ApexTheme.Radius.s - 2, style: .continuous)
                            .fill(selected ? ApexTheme.Palette.activeTab : Color.clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(
            ApexTheme.Palette.panel,
            in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
        )
    }

    @ViewBuilder
    private var panelContent: some View {
        if let slot = store.activeSlot {
            switch panel {
            case .shapes:
                PlayShapesPanel(store: store, slot: slot)
            case .adjust:
                PlayAdjustPanel(store: store, slot: slot, onOpenBrowser: onOpenBrowser)
            case .effects:
                PlayEffectsPanel(store: store, slot: slot)
            }
        } else {
            VStack(spacing: ApexTheme.Space.m) {
                Text("No visual slots yet.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Button {
                    store.addSlot()
                } label: {
                    PlayChipLabel(title: "Add Slot", systemImage: "plus", tint: ApexTheme.Palette.action)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add Visual Slot")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, ApexTheme.Space.xl)
        }
    }
}

// MARK: - Shapes panel

/// Detailed per-shape assignment list for the active slot.
struct PlayShapesPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot

    var body: some View {
        let warps = store.document.mapping.warpViews
        let assigned = Set(slot.selectedWarpIDs)
        let count = warps.filter { assigned.contains($0.warpID) }.count

        VStack(spacing: ApexTheme.Space.s) {
            HStack {
                PlaySectionLabel(text: "Plays on")
                Text("\(count) of \(warps.count)")
                    .font(ApexTheme.numberFont(12))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: ApexTheme.Space.s)], spacing: ApexTheme.Space.s) {
                ForEach(Array(warps.enumerated()), id: \.element.warpID) { idx, warp in
                    let isOn = assigned.contains(warp.warpID)
                    let color = ApexTheme.quadColor(index: idx)
                    Button {
                        store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                    } label: {
                        HStack(spacing: ApexTheme.Space.s) {
                            ShapeGlyph(points: warp.points)
                                .stroke(color, lineWidth: 1.5)
                                .background(ShapeGlyph(points: warp.points).fill(color.opacity(isOn ? 0.35 : 0)))
                                .frame(width: 28, height: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Shape \(idx + 1)")
                                    .font(ApexTheme.numberFont(13))
                                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                                Text(warp.isVisible ? (isOn ? "Assigned" : "Off") : "Hidden")
                                    .font(.system(size: 11))
                                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(isOn ? ApexTheme.Palette.activeTab : ApexTheme.Palette.textTertiary)
                        }
                        .padding(.horizontal, ApexTheme.Space.m)
                        .frame(minHeight: 52)
                        .background(
                            ApexTheme.Palette.panel,
                            in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                                .stroke(isOn ? color.opacity(0.8) : ApexTheme.Palette.hairline, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Shape \(idx + 1)")
                    .accessibilityValue(isOn ? "Assigned to active slot" : "Not assigned")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }

            Text("Tap shapes to choose where this slot plays. Geometry is edited in Map.")
                .font(.system(size: 12))
                .foregroundStyle(ApexTheme.Palette.textTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Normalised quad outline scaled into its own frame.
private struct ShapeGlyph: Shape {
    let points: [NormalizedPoint]

    func path(in rect: CGRect) -> Path {
        guard points.count >= 3 else { return Path(rect) }
        let xs = points.map(\.x), ys = points.map(\.y)
        let minX = xs.min() ?? 0, maxX = xs.max() ?? 1
        let minY = ys.min() ?? 0, maxY = ys.max() ?? 1
        let span = max(maxX - minX, maxY - minY, 1e-6)
        let ox = (span - (maxX - minX)) / 2, oy = (span - (maxY - minY)) / 2
        var path = Path()
        for (i, p) in points.enumerated() {
            let pt = CGPoint(
                x: rect.minX + CGFloat((p.x - minX + ox) / span) * rect.width,
                y: rect.minY + CGFloat((p.y - minY + oy) / span) * rect.height
            )
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Slot rail

/// Bottom rail of slot tiles with selection, add and context-menu delete.
struct PlaySlotRail: View {
    @ObservedObject var store: ProjectStore

    var body: some View {
        let slots = store.document.play.slots
        let active = store.activeSlotIndex
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ApexTheme.Space.s) {
                    ForEach(Array(slots.enumerated()), id: \.element.slotID) { idx, slot in
                        tile(slot: slot, index: idx, isActive: idx == active, canDelete: slots.count > 1)
                            .id(slot.slotID)
                    }

                    Button {
                        store.addSlot()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 56, height: 56)
                            .background(
                                ApexTheme.Palette.action,
                                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Add Visual Slot")
                }
                .padding(.horizontal, ApexTheme.Space.m)
                .padding(.vertical, ApexTheme.Space.s)
            }
            .onChange(of: store.document.play.slots.count) {
                if let id = store.activeSlot?.slotID {
                    withAnimation { proxy.scrollTo(id, anchor: .center) }
                }
            }
        }
        .background(ApexTheme.Palette.panel)
    }

    private func tile(slot: VisualSlot, index: Int, isActive: Bool, canDelete: Bool) -> some View {
        Button {
            store.selectSlot(at: index)
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                        .fill(PlayStyle.sourceGradient(for: slot.input))
                    Image(systemName: PlayStyle.sourceSymbol(for: slot.input))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                    if !slot.fxStack.isEmpty {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.white)
                            .padding(3)
                            .background(Color.black.opacity(0.5), in: Circle())
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            .padding(4)
                    }
                }
                .frame(width: 56, height: 56)
                .overlay(
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                        .stroke(isActive ? ApexTheme.Palette.activeTab : ApexTheme.Palette.hairline,
                                lineWidth: isActive ? 2.5 : 1)
                )
                Text(slot.name.isEmpty ? "Slot \(index + 1)" : slot.name)
                    .font(ApexTheme.numberFont(10))
                    .foregroundStyle(isActive ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.textSecondary)
                    .lineLimit(1)
                    .frame(width: 60)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                store.selectSlot(at: index)
                store.deleteActiveSlot()
            } label: {
                Label("Delete Slot", systemImage: "trash")
            }
            .disabled(!canDelete)
        }
        .accessibilityLabel(slot.name.isEmpty ? "Slot \(index + 1)" : slot.name)
        .accessibilityValue(PlayStyle.sourceTitle(for: slot.input))
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityAction(named: "Delete Slot") {
            guard canDelete else { return }
            store.selectSlot(at: index)
            store.deleteActiveSlot()
        }
    }
}
