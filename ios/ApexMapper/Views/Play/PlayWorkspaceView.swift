import SwiftUI
import ApexCore
import ApexRender

/// Play-mode body matching Lazy Lighting v4.3:
/// - Inset live preview with Undo/Redo pill (Shapes/Fit) or 3-mode Projector/Visual/Split switcher (Adjust/Effects)
/// - Draggable preview resize grabber
/// - Shape assignment strip (shown in Shapes tab) with Background Fill toggle + shape tiles + All/Clear pill
/// - 4 bottom tabs: `Shapes` | `Adjust` | `Fit` | `Effects` (mint green active color + active dot on Effects)
/// - Bottom visual slot rail with `+` button
struct PlayWorkspaceView: View {
    enum Panel: String, CaseIterable, Identifiable {
        case shapes = "Shapes"
        case adjust = "Adjust"
        case fit = "Fit"
        case effects = "Effects"
        var id: String { rawValue }
    }

    enum PreviewDisplayMode: String, CaseIterable {
        case projector
        case visual
        case split
    }

    @ObservedObject var store: ProjectStore
    var onOpenBrowser: (Bool) -> Void

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var compact: Bool { verticalSizeClass == .compact }
    @State private var panel: Panel = .shapes
    @State private var previewMode: PreviewDisplayMode = .projector
    @State private var previewHeight: CGFloat?
    @State private var gripBaseline: CGFloat?

    private static let minPreview: CGFloat = 120

    private var showsPreviewModeSwitcher: Bool {
        panel == .adjust || panel == .effects
    }

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > geo.size.height {
                HStack(spacing: 0) {
                    preview.padding(8)
                    inspector.frame(width: min(geo.size.width * 0.52, 360))
                }
            } else {
                let maximum = max(Self.minPreview, min(geo.size.height - 235, geo.size.height * 0.6))
                let ideal = min((geo.size.width - 18) * 9 / 16, geo.size.height * 0.34)
                let height = min(max(previewHeight ?? ideal, Self.minPreview), maximum)
                VStack(spacing: 0) {
                    preview
                        .frame(height: height)
                        .padding(.horizontal, 9)
                        .padding(.top, 8)
                        .background(ApexTheme.Palette.panel)
                    grip(currentHeight: height, maxHeight: maximum)
                        .background(ApexTheme.Palette.panel)
                    inspector
                }
            }
        }
        .background(ApexTheme.Palette.base)
    }

    private var inspector: some View {
        VStack(spacing: 0) {
            if panel == .shapes {
                assignmentStrip
                    .padding(.horizontal, 16)
                    .padding(.top, compact ? 0 : 4)
                    .padding(.bottom, compact ? 2 : 12)
                    .background(ApexTheme.Palette.panel)
            }

            ScrollView(.vertical, showsIndicators: false) {
                panelContent
                    .id("\(store.activeSlot?.slotID ?? "none")-\(panel.rawValue)")
                    .padding(.horizontal, 16)
                    .padding(.top, compact ? 4 : (panel == .shapes ? 18 : 12))
                    .padding(.bottom, compact ? 4 : 16)
            }
            .frame(maxHeight: .infinity)

            VStack(spacing: 0) {
                panelTabs
                PlaySlotRail(
                    store: store,
                    onReplace: { onOpenBrowser(false) },
                    add: { onOpenBrowser(true) }
                )
            }
            .background(ApexTheme.Palette.chrome.ignoresSafeArea(edges: .bottom))
        }
    }

    // MARK: - Preview

    private var preview: some View {
        ZStack {
            ApexTheme.Palette.stage
            if showsPreviewModeSwitcher {
                switch previewMode {
                case .projector:
                    projectorMetalView
                case .visual:
                    sourceMetalView
                case .split:
                    HStack(spacing: 2) {
                        projectorMetalView
                        sourceMetalView
                    }
                }
            } else {
                projectorMetalView
            }
        }
        .overlay(alignment: .topTrailing) {
            if showsPreviewModeSwitcher {
                HStack(alignment: .top, spacing: 6) {
                    StageHistory(store: store)
                    previewModeSwitcher
                }
                .padding(8)
            } else {
                StageHistory(store: store).padding(8)
            }
        }
    }

    private var projectorMetalView: some View {
        ApexMetalView(
            document: store.presentationDocument,
            selectedWarpID: nil,
            mode: .externalOutput,
            videoPool: store.videoPool,
            showsTestPattern: store.showsTestPattern,
            renderClock: store.renderClock,
            syncVideoPool: false
        )
        .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Live preview")
    }

    private var sourceMetalView: some View {
        ApexMetalView(
            document: store.presentationDocument,
            selectedWarpID: nil,
            mode: .sourcePreview,
            videoPool: store.videoPool,
            showsTestPattern: false,
            renderClock: store.renderClock,
            syncVideoPool: false
        )
        .aspectRatio(16.0 / 9.0, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Visual source preview")
    }

    private var previewModeSwitcher: some View {
        VStack(spacing: 4) {
            VStack(spacing: 0) {
                modeIconButton("videoprojector.fill", label: "Projector preview", active: previewMode == .projector) {
                    previewMode = .projector
                }
                modeIconButton("photo", label: "Visual preview", active: previewMode == .visual) {
                    previewMode = .visual
                }
            }
            .background(ApexTheme.Palette.raised.opacity(0.92), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            modeIconButton("square.split.2x1", label: "Split preview", active: previewMode == .split) {
                previewMode = .split
            }
            .background(ApexTheme.Palette.raised.opacity(0.92), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .shadow(color: .black.opacity(0.45), radius: 3, y: 2)
    }

    private func modeIconButton(_ icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(active ? ApexTheme.Palette.action : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func grip(currentHeight: CGFloat, maxHeight: CGFloat) -> some View {
        Capsule()
            .fill(ApexTheme.Palette.textTertiary)
            .frame(width: 40, height: 5)
            .frame(maxWidth: .infinity)
            .frame(height: 26)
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

    private var assignmentStrip: some View {
        let warps = store.document.mapping.warpViews
        let selected = store.activeSlot?.assignedIDs(in: warps) ?? []
        let bgFillOn = store.activeSlot?.fillViewEnabled == true
        return HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    // Lazy Lighting's Background Fill toggle button on the far left of the shape row
                    Button {
                        store.toggleActiveSlotBackgroundFill()
                    } label: {
                        Image(systemName: "rectangle.inset.filled")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(bgFillOn ? .white : Color.white.opacity(0.75))
                            .frame(width: 56, height: 40)
                            .background(
                                bgFillOn ? ApexTheme.Palette.action.opacity(0.35) : ApexTheme.Palette.raised,
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(bgFillOn ? ApexTheme.Palette.action : Color.clear, lineWidth: 2)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Background fill")
                    .accessibilityAddTraits(bgFillOn ? .isSelected : [])

                    ForEach(Array(warps.enumerated()), id: \.element.warpID) { index, warp in
                        let isOn = selected.contains(warp.warpID)
                        Button {
                            store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                        } label: {
                            ShapeGlyph(
                                points: WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 8),
                                isCircle: warp.kind == .sphere
                            )
                                .fill(.white.opacity(isOn ? 1 : 0.45))
                                .frame(width: 28, height: 28)
                                .frame(width: 40, height: 40)
                                .background(
                                    isOn ? ApexTheme.Palette.action.opacity(0.32) : ApexTheme.Palette.raised,
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(isOn ? ApexTheme.Palette.action : Color.clear, lineWidth: 2)
                                }
                                .frame(width: 44, height: 44)
                                .opacity(warp.isVisible ? 1 : 0.5)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                store.setAssignedShapes([warp.warpID])
                            } label: {
                                Label("Solo on Shape \(index + 1)", systemImage: "scope")
                            }
                            Button {
                                store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                            } label: {
                                Label(isOn ? "Unassign Shape" : "Assign Shape", systemImage: isOn ? "minus.circle" : "plus.circle")
                            }
                            Button {
                                store.toggleWarpVisibility(id: warp.warpID)
                            } label: {
                                Label(warp.isVisible ? "Hide Shape" : "Show Shape", systemImage: warp.isVisible ? "eye.slash" : "eye")
                            }
                            Divider()
                            Button {
                                store.setAssignedShapes(Set(warps.map(\.warpID)))
                            } label: {
                                Label("Assign All Shapes", systemImage: "square.grid.2x2")
                            }
                            Button {
                                store.setAssignedShapes([])
                            } label: {
                                Label("Clear Assigned Shapes", systemImage: "xmark.circle")
                            }
                        }
                        .accessibilityLabel("Shape \(index + 1)")
                        .accessibilityValue(isOn ? "Assigned to active slot" : "Not assigned")
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
            Button(selected.count == warps.count && !warps.isEmpty ? "Clear" : "All") {
                let allSelected = selected.count == warps.count && !warps.isEmpty
                store.setAssignedShapes(allSelected ? [] : Set(warps.map(\.warpID)))
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 62, height: 40)
            .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 8))
        }
        .frame(height: 44)
        .disabled(store.activeSlot == nil)
    }

    // MARK: - 4-Tab Panel Bar (`Shapes | Adjust | Fit | Effects`)

    private var panelTabs: some View {
        let hasActiveFX = store.activeSlot?.fxStack.contains(where: \.isEnabled) == true
        return HStack(spacing: 4) {
            ForEach(Panel.allCases) { item in
                let selected = panel == item
                Button {
                    panel = item
                } label: {
                    HStack(spacing: 4) {
                        Text(item.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                        if item == .effects && hasActiveFX {
                            Circle()
                                .fill(ApexTheme.Palette.activeTab)
                                .frame(width: 6, height: 6)
                                .offset(y: -4)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: ApexTheme.minTarget)
                    .foregroundStyle(selected ? ApexTheme.Palette.activeTab : ApexTheme.Palette.textSecondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
    }

    @ViewBuilder
    private var panelContent: some View {
        if let slot = store.activeSlot {
            switch panel {
            case .shapes:
                PlayShapesPanel(store: store, slot: slot) { onOpenBrowser(false) }
            case .adjust:
                PlayAdjustPanel(store: store, slot: slot) { onOpenBrowser(false) }
            case .fit:
                PlayFitPanel(store: store, slot: slot)
            case .effects:
                PlayEffectsPanel(store: store, slot: slot)
            }
        } else {
            VStack(spacing: ApexTheme.Space.m) {
                Text("No visual slots yet.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Button {
                    onOpenBrowser(true)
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

/// The visual commands apply to the active slot, not the shared mapping.
struct PlayShapesPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot
    let replace: () -> Void
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var controlSide: CGFloat { verticalSizeClass == .compact ? 44 : 49 }

    var body: some View {
        let index = store.activeSlotIndex
        let count = store.document.play.slots.count
        VStack(spacing: verticalSizeClass == .compact ? 4 : 8) {
            HStack(spacing: 8) {
                HStack(spacing: 0) {
                    segmentedCommand("square.2.layers.3d.bottom.filled", "Send backward", enabled: index > 0) {
                        store.moveSlot(from: index, to: index - 1)
                    }
                    Rectangle()
                        .fill(Color.white.opacity(0.14))
                        .frame(width: 1, height: 22)
                    segmentedCommand("square.2.layers.3d.top.filled", "Bring forward", enabled: index + 1 < count) {
                        store.moveSlot(from: index, to: index + 1)
                    }
                }
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                Spacer(minLength: 0)
                command(!slot.isVisible ? "eye" : "eye.slash", !slot.isVisible ? "Show visual" : "Hide visual") {
                    store.toggleActiveSlotVisibility()
                }
                command("plus.square.on.square", "Duplicate visual") { store.duplicateSlot(id: slot.slotID) }
                command("trash", "Delete visual", enabled: count > 1, destructive: true) { store.deleteActiveSlot() }
            }
            HStack(spacing: 8) {
                row("Replace Visual", "arrow.left.arrow.right", action: replace)
                command("arrow.left", "Previous visual") { store.cycleShader(by: -1) }
                command("arrow.right", "Next visual") { store.cycleShader(by: 1) }
            }
            row("Reset Visual", "arrow.counterclockwise", action: store.resetActiveSlotAdjustments)
        }
    }

    private func segmentedCommand(_ icon: String, _ name: String, enabled: Bool = true,
                                  action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(Color.white)
                .opacity(enabled ? 1 : 0.28)
                .frame(width: controlSide, height: controlSide)
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel(name)
        .disabled(!enabled)
    }

    private func command(_ icon: String, _ name: String, enabled: Bool = true, destructive: Bool = false,
                         action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(destructive ? ApexTheme.Palette.destructive : Color.white)
                .opacity(enabled ? 1 : 0.28)
                .frame(width: controlSide, height: controlSide)
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel(name)
        .disabled(!enabled)
    }

    private func row(_ label: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity, minHeight: controlSide, alignment: .leading)
                .padding(.horizontal, 16)
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(ApexPressStyle())
    }
}

/// Normalised quad or circle outline scaled into its own frame.
struct ShapeGlyph: Shape {
    let points: [NormalizedPoint]
    var isCircle: Bool = false

    func path(in rect: CGRect) -> Path {
        if isCircle {
            return Path(ellipseIn: rect.insetBy(dx: 1, dy: 1))
        }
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

/// Bottom rail of slot tiles with selection, add, and Lazy Lighting's 7-action detailed submenu
/// (available on BOTH hold-down `.contextMenu` on any slot thumbnail AND tapping the active slot thumbnail).
struct PlaySlotRail: View {
    @ObservedObject var store: ProjectStore

    var onReplace: (() -> Void)? = nil
    let add: () -> Void
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        let slots = store.document.play.slots
        HStack(spacing: 8) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(slots.enumerated()), id: \.element.slotID) { idx, slot in
                            tile(
                                slot: slot,
                                index: idx,
                                totalCount: slots.count,
                                isActive: idx == store.activeSlotIndex,
                                canDelete: slots.count > 1
                            )
                            .id(slot.slotID)
                        }
                    }
                    .padding(.horizontal, 2)
                }
                .onChange(of: store.activeSlot?.slotID, initial: true) { _, id in
                    if let id { proxy.scrollTo(id, anchor: .center) }
                }
            }
            Button(action: add) {
                Image(systemName: "plus")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.white)
                    .frame(width: 68, height: 40)
                    .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: 7))
                    .frame(height: 44)
            }
            .accessibilityLabel("Add Visual Slot")
        }
        .frame(height: 44)
        .padding(.horizontal, 12)
        .padding(.top, verticalSizeClass == .compact ? 0 : 6)
        .padding(.bottom, verticalSizeClass == .compact ? 0 : 4)
    }

    @ViewBuilder
    private func slotSubmenuItems(
        slot: VisualSlot,
        index: Int,
        totalCount: Int,
        canDelete: Bool
    ) -> some View {
        if let onReplace {
            Button {
                store.selectSlot(at: index)
                onReplace()
            } label: {
                Label("Replace Visual", systemImage: "arrow.left.arrow.right")
            }
        }
        Button {
            store.duplicateSlot(id: slot.slotID)
        } label: {
            Label("Duplicate", systemImage: "plus.square.on.square")
        }
        Button {
            store.selectSlot(at: index)
            store.toggleActiveSlotVisibility()
        } label: {
            Label(slot.isVisible ? "Hide" : "Show", systemImage: slot.isVisible ? "eye.slash" : "eye")
        }
        Button {
            store.selectSlot(at: index)
            store.resetActiveSlotAdjustments()
        } label: {
            Label("Reset Visual", systemImage: "arrow.counterclockwise")
        }
        Divider()
        Button {
            store.moveSlot(from: index, to: index - 1)
        } label: {
            Label("Move Backward", systemImage: "square.2.layers.3d.bottom.filled")
        }
        .disabled(index <= 0)
        Button {
            store.moveSlot(from: index, to: index + 1)
        } label: {
            Label("Move Forward", systemImage: "square.2.layers.3d.top.filled")
        }
        .disabled(index + 1 >= totalCount)
        Divider()
        Button(role: .destructive) {
            store.selectSlot(at: index)
            store.deleteActiveSlot()
        } label: {
            Label("Delete", systemImage: "trash")
        }
        .disabled(!canDelete)
    }

    private func tileGraphic(slot: VisualSlot, isActive: Bool) -> some View {
        ThumbnailView(subject: .render(.slot(slot)), renderSize: CGSize(width: 96, height: 54))
            .frame(width: 56, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .overlay {
                RoundedRectangle(cornerRadius: 7).stroke(isActive ? Color.white : Color.clear, lineWidth: 2)
                if !slot.isVisible { Image(systemName: "eye.slash").foregroundStyle(.white) }
            }
            .frame(height: 44)
            .contentShape(Rectangle())
    }

    @ViewBuilder
    private func tile(
        slot: VisualSlot,
        index: Int,
        totalCount: Int,
        isActive: Bool,
        canDelete: Bool
    ) -> some View {
        Group {
            if isActive {
                // Tapping the active slot opens the exact 7-item Lazy Lighting submenu immediately
                Menu {
                    slotSubmenuItems(slot: slot, index: index, totalCount: totalCount, canDelete: canDelete)
                } label: {
                    tileGraphic(slot: slot, isActive: true)
                }
                .menuOrder(.fixed)
            } else {
                Button {
                    store.selectSlot(at: index)
                } label: {
                    tileGraphic(slot: slot, isActive: false)
                }
                .buttonStyle(.plain)
            }
        }
        .contextMenu {
            slotSubmenuItems(slot: slot, index: index, totalCount: totalCount, canDelete: canDelete)
        }
        .accessibilityLabel(slot.name.isEmpty ? "Slot \(index + 1)" : slot.name)
        .accessibilityValue(PlayStyle.sourceTitle(for: slot.input))
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityAction(named: "Duplicate") {
            store.duplicateSlot(id: slot.slotID)
        }
        .accessibilityAction(named: "Delete") {
            guard canDelete else { return }
            store.selectSlot(at: index)
            store.deleteActiveSlot()
        }
    }
}
