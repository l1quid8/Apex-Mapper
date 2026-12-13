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
    var onOpenBrowser: (Bool) -> Void

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var compact: Bool { verticalSizeClass == .compact }
    @State private var panel: Panel = .shapes
    /// User-chosen preview height; `nil` uses the default proportion of the available height.
    @State private var previewHeight: CGFloat?
    @State private var gripBaseline: CGFloat?

    private static let minPreview: CGFloat = 120

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > geo.size.height {
                HStack(spacing: 0) {
                    preview.padding(8)
                    inspector.frame(width: min(geo.size.width * 0.52, 360))
                }
            } else {
                let maximum = max(Self.minPreview, min(geo.size.height - 235, geo.size.height * 0.6))
                let ideal = min((geo.size.width - 18) * 9/16, geo.size.height * 0.34)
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
            assignmentStrip
                .padding(.horizontal, 16)
                .padding(.top, compact ? 0 : 4)
                .padding(.bottom, compact ? 2 : 16)
                .background(ApexTheme.Palette.panel)

            ScrollView(.vertical, showsIndicators: false) {
                panelContent
                    .id(store.activeSlot?.slotID)
                    .padding(.horizontal, 16)
                    .padding(.top, compact ? 4 : (panel == .shapes ? 23 : 16))
                    .padding(.bottom, compact ? 4 : 16)
            }
            .frame(maxHeight: .infinity)

            VStack(spacing: 0) {
                panelTabs
                PlaySlotRail(store: store) { onOpenBrowser(true) }
            }
            .background(ApexTheme.Palette.chrome.ignoresSafeArea(edges: .bottom))
        }
    }

    // MARK: - Preview

    private var preview: some View {
        ZStack {
            ApexTheme.Palette.stage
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
        .overlay(alignment: .topTrailing) {
            StageHistory(store: store).padding(8)
        }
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
        return HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(warps.enumerated()), id: \.element.warpID) { index, warp in
                        let isOn = selected.contains(warp.warpID)
                        Button {
                            store.toggleWarpAssignmentInActiveSlot(warp.warpID)
                        } label: {
                            ShapeGlyph(points: warp.points)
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
                        .accessibilityLabel("Shape \(index + 1)")
                        .accessibilityValue(isOn ? "Assigned to active slot" : "Not assigned")
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
            Button(selected.isEmpty ? "All" : "Clear") {
                store.setAssignedShapes(selected.isEmpty ? Set(warps.map(\.warpID)) : [])
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 62, height: 44)
            .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 7))
        }
        .frame(height: 44)
        .disabled(store.activeSlot == nil)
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

/// Normalised quad outline scaled into its own frame.
struct ShapeGlyph: Shape {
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

    let add: () -> Void
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        let slots = store.document.play.slots
        HStack(spacing: 8) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(slots.enumerated()), id: \.element.slotID) { idx, slot in
                            tile(slot: slot, index: idx, isActive: idx == store.activeSlotIndex, canDelete: slots.count > 1)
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

    private func tile(slot: VisualSlot, index: Int, isActive: Bool, canDelete: Bool) -> some View {
        Button {
            store.selectSlot(at: index)
        } label: {
            ThumbnailView(subject: .render(.slot(slot)), renderSize: CGSize(width: 96, height: 54))
                .frame(width: 68, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 7))
                .overlay {
                    RoundedRectangle(cornerRadius: 7).stroke(isActive ? Color.white : Color.clear, lineWidth: 2)
                    if !slot.isVisible { Image(systemName: "eye.slash").foregroundStyle(.white) }
                }
                .frame(height: 44)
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
