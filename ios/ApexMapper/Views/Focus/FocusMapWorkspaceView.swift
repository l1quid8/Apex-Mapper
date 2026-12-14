import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import PhotosUI
import ApexCore

/// Focus Map Pad workspace: auto-fitted live mapping canvas on top + sibling dark control card
/// with surface chips, `Position | Warp | Mask | •••`, relative XY trackpad, inline Bend/Round/Flip
/// panels (kept open during Undo/Redo), and `Snap` / `Precision 10:1` toggles.
struct FocusMapWorkspaceView: View {
    @ObservedObject var store: ProjectStore
    let onHideHUD: () -> Void

    @State private var viewport = StageViewport.identity
    @State private var stageSize: CGSize = .zero
    @State private var hasAutoFitted = false
    @State private var isFittedCloseUp = true

    @State private var mode: MapPadMode = .position
    /// `0...3` = corner pins (or circle edges), `4` = whole surface.
    @State private var targetCorner: Int = 4
    /// `0=Top, 1=Right, 2=Bottom, 3=Left` for Warp mode.
    @State private var targetSide: Int = 0
    @State private var selectedEdgePointID: String?

    @State private var inlinePanel: MapPadInlinePanel = .none
    @State private var isAddingPointOnCanvas = false
    @State private var showingTargetPicker = false
    @State private var precisionMode = false

    @State private var padBaseline: (warp: WarpView, edgeID: String)?
    @State private var padCursor: CGPoint?

    @State private var showsLayers = false
    @State private var showsAddShape = false
    @State private var pickedPhotoItem: PhotosPickerItem?

    private static let stageInset: CGFloat = 10

    private var selectedWarp: WarpView? {
        store.selectedWarp
    }

    private func resolvedTargetCorner(from cornerIndex: Int?) -> Int {
        if let cornerIndex, (0..<4).contains(cornerIndex) {
            return cornerIndex
        }
        return 4
    }

    private var canvasActiveTool: MapShapeTool {
        if isAddingPointOnCanvas { return .addPoint }
        if inlinePanel == .bendCurve || mode == .warp { return .bend }
        if inlinePanel == .rounded { return .rounded }
        if inlinePanel == .flipUV { return .flip }
        return .none
    }

    private var hasClippedPins: Bool {
        guard let warp = selectedWarp else { return false }
        return FocusCameraMath.hasClippedPins(
            warp: warp,
            in: stageSize,
            aspect: store.effectiveCanvasAspectRatio,
            viewport: viewport,
            inset: Self.stageInset
        )
    }

    private var showsFullFrameButton: Bool {
        isFittedCloseUp && !viewport.isIdentity && !hasClippedPins
    }

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            if isLandscape {
                HStack(spacing: 8) {
                    previewColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    controlCard
                        .frame(width: min(max(geo.size.width * 0.46, 320), 420))
                        .frame(maxHeight: .infinity)
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
            } else {
                let controlsHeight = min(max(geo.size.height * 0.48, 280), 455)
                VStack(spacing: 6) {
                    previewColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    controlCard
                        .frame(height: controlsHeight)
                }
            }
        }
        .background(FocusTheme.Palette.obsidian)
        .sheet(isPresented: $showsLayers) {
            LayersSheet(store: store)
        }
        .sheet(isPresented: $showsAddShape) {
            AddShapeSheet(store: store)
                .presentationDetents([.medium, .large])
        }
        .onChange(of: pickedPhotoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        store.setMappingBackgroundImage(data: data)
                    }
                }
                await MainActor.run { pickedPhotoItem = nil }
            }
        }
        .onAppear {
            if store.selectedWarpID == nil, let firstID = store.document.mapping.warpViews.first?.warpID {
                store.selectWarp(firstID)
            }
            targetCorner = resolvedTargetCorner(from: store.selectedCornerIndex)
        }
        .onChange(of: store.selectedWarpID) { _, newID in
            showingTargetPicker = false
            if newID == nil {
                inlinePanel = .none
                isAddingPointOnCanvas = false
                selectedEdgePointID = nil
            }
            syncEdgeSelectionForCurrentSide()
            if let w = selectedWarp, w.kind == .sphere {
                if mode == .warp { mode = .position }
                if inlinePanel == .rounded || inlinePanel == .bendCurve { inlinePanel = .none }
                isAddingPointOnCanvas = false
            }
        }
        .onChange(of: store.selectedCornerIndex) { _, cornerIndex in
            let next = resolvedTargetCorner(from: cornerIndex)
            if targetCorner != next {
                targetCorner = next
            }
            if cornerIndex != nil {
                showingTargetPicker = false
            }
        }
        .onChange(of: store.document.name) { _, _ in
            hasAutoFitted = false
            fitSurfaces(animated: false)
        }
        .onChange(of: selectedEdgePointID) { _, newID in
            if let newID,
               let warp = selectedWarp,
               let ep = warp.shapeGeometry.edgePoints.first(where: { $0.id == newID }) {
                targetSide = ep.side
            }
        }
    }

    // MARK: - Live Mapping Preview Column

    private var previewColumn: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                MappingCanvasView(
                    store: store,
                    viewport: $viewport,
                    highlightedCorner: (mode == .position && targetCorner < 4) ? targetCorner : nil,
                    highlightedEdgeSide: (mode == .warp && selectedWarp?.kind != .sphere) ? targetSide : nil,
                    activeTool: canvasActiveTool,
                    selectedEdgePointID: $selectedEdgePointID,
                    stageInset: Self.stageInset
                )
                .clipped()
                .onAppear {
                    stageSize = geo.size
                    if !hasAutoFitted {
                        hasAutoFitted = true
                        fitSurfaces(animated: false)
                    }
                }
                .onChange(of: geo.size) { _, newSize in
                    stageSize = newSize
                    if !hasAutoFitted && newSize.width > 1 && newSize.height > 1 {
                        hasAutoFitted = true
                        fitSurfaces(animated: false)
                    }
                }
            }
            .background(Color.black)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            actionBar
                .frame(height: 44)
        }
    }

    private func fitSurfaces(animated: Bool) {
        guard stageSize.width > 1, stageSize.height > 1 else { return }
        let target = FocusCameraMath.viewportFittingSurfaces(
            in: stageSize,
            aspect: store.effectiveCanvasAspectRatio,
            warps: store.document.mapping.warpViews,
            inset: Self.stageInset,
            coverage: 0.84,
            includePins: true
        )
        let apply = {
            viewport = target
            isFittedCloseUp = !target.isIdentity
        }
        if animated && !store.preferences.disableAppAnimations {
            withAnimation(.easeInOut(duration: 0.2)) { apply() }
        } else {
            apply()
        }
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                Button(action: store.undo) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(store.canUndo ? .white : FocusTheme.Palette.textMuted.opacity(0.45))
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!store.canUndo)
                .accessibilityLabel("Undo")

                Button(action: store.redo) {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(store.canRedo ? .white : FocusTheme.Palette.textMuted.opacity(0.45))
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!store.canRedo)
                .accessibilityLabel("Redo")
            }

            Spacer(minLength: 4)

            Button {
                if showsFullFrameButton {
                    let reset = {
                        viewport = .identity
                        isFittedCloseUp = false
                    }
                    if store.preferences.disableAppAnimations {
                        reset()
                    } else {
                        withAnimation(.easeInOut(duration: 0.2)) { reset() }
                    }
                } else {
                    fitSurfaces(animated: true)
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: showsFullFrameButton ? "viewfinder" : "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 12, weight: .semibold))
                    Text(showsFullFrameButton ? "Full frame" : "Fit surfaces")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(FocusTheme.Palette.textSecondary)
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(FocusTheme.Palette.navPill, in: Capsule())
                .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(showsFullFrameButton ? "Show full frame" : "Fit mapped surfaces")

            Spacer(minLength: 4)

            Button(action: onHideHUD) {
                Image(systemName: "arrow.down.left.and.arrow.up.right")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Hide HUD")
        }
        .padding(.horizontal, 10)
    }

    // MARK: - Bottom Control Card

    private var controlCard: some View {
        VStack(spacing: 6) {
            surfaceStrip

            if let warp = selectedWarp {
                if inlinePanel != .none {
                    inlineSubPanel(for: warp)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    modeRow(for: warp)
                    targetOrMaskRow(for: warp)
                    if showingTargetPicker {
                        targetPickerGrid(for: warp)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        relativeTrackpad(for: warp)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    switchRow(for: warp)
                }
            } else {
                Spacer()
                if store.document.mapping.warpViews.isEmpty {
                    Text("Tap + to add a projection surface")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FocusTheme.Palette.textSecondary)
                } else {
                    VStack(spacing: 6) {
                        Text("No surface selected")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("Tap a surface chip above or a shape on the canvas to edit.")
                            .font(.system(size: 13))
                            .foregroundStyle(FocusTheme.Palette.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 16)
                }
                Spacer()
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .frame(maxWidth: 564)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: FocusTheme.Radius.deck,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: FocusTheme.Radius.deck,
                style: .continuous
            )
            .fill(FocusTheme.Palette.deckCard)
            .ignoresSafeArea(edges: .bottom)
        )
    }

    // MARK: - Surface Chips Strip

    private var surfaceStrip: some View {
        let warps = store.document.mapping.warpViews
        let selectedID = selectedWarp?.warpID
        return HStack(spacing: 6) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(warps.enumerated()), id: \.element.warpID) { index, warp in
                            let isSelected = warp.warpID == selectedID
                            let label = FocusTheme.surfaceLabel(
                                for: warp,
                                index: index,
                                totalCount: warps.count,
                                documentName: store.document.name
                            )
                            Button {
                                store.selectWarp(warp.warpID)
                                store.selectCorner(nil)
                                showingTargetPicker = false
                                if inlinePanel == .toolsMenu { inlinePanel = .none }
                            } label: {
                                HStack(spacing: 6) {
                                    if warp.isVisible {
                                        ShapeGlyph(warp: warp, canvasAspect: store.effectiveCanvasAspectRatio)
                                            .fill(isSelected ? FocusTheme.Palette.voltInk : Color.white.opacity(0.75))
                                            .frame(width: 16, height: 16)
                                    } else {
                                        Image(systemName: "eye.slash")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(isSelected ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textMuted)
                                    }
                                    Text(label)
                                        .font(.system(size: 13, weight: isSelected ? .bold : .semibold))
                                        .foregroundStyle(isSelected ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(
                                    isSelected ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                                    in: RoundedRectangle(cornerRadius: FocusTheme.Radius.chip, style: .continuous)
                                )
                            }
                            .buttonStyle(.plain)
                            .id(warp.warpID)
                            .accessibilityLabel(label)
                            .accessibilityAddTraits(isSelected ? .isSelected : [])
                        }
                    }
                }
                .onChange(of: selectedID) { _, id in
                    if let id {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            proxy.scrollTo(id, anchor: .center)
                        }
                    }
                }
            }

            Button {
                showsAddShape = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: FocusTheme.Radius.chip, style: .continuous))
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel("Add shape")
        }
        .padding(.bottom, 6)
        .overlay(alignment: .bottom) {
            Rectangle().fill(FocusTheme.Palette.hairline).frame(height: 1)
        }
    }

    // MARK: - Mode Row (`Position | Warp | Mask | •••`)

    private func modeRow(for warp: WarpView) -> some View {
        let isCircle = warp.kind == .sphere
        return HStack(spacing: 4) {
            ForEach(MapPadMode.allCases) { item in
                let isDisabled = (item == .warp && isCircle)
                let isSelected = mode == item
                Button {
                    guard !isDisabled else { return }
                    mode = item
                    showingTargetPicker = false
                    isAddingPointOnCanvas = false
                    if item == .warp {
                        syncEdgeSelectionForCurrentSide()
                    }
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    #endif
                } label: {
                    Text(item.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(isSelected ? FocusTheme.Palette.volt : FocusTheme.Palette.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(
                            isSelected ? FocusTheme.Palette.volt.opacity(0.10) : Color.clear,
                            in: RoundedRectangle(cornerRadius: FocusTheme.Radius.chip, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                .opacity(isDisabled ? 0.35 : 1.0)
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }

            Button {
                showingTargetPicker = false
                inlinePanel = .toolsMenu
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isAddingPointOnCanvas ? FocusTheme.Palette.volt : FocusTheme.Palette.textSecondary)
                    .frame(width: 40, height: 38)
                    .background(
                        isAddingPointOnCanvas ? FocusTheme.Palette.volt.opacity(0.12) : Color.clear,
                        in: RoundedRectangle(cornerRadius: FocusTheme.Radius.chip, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("More surface tools")
        }
    }

    // MARK: - Target Selector / Mask Row

    @ViewBuilder
    private func targetOrMaskRow(for warp: WarpView) -> some View {
        if mode == .mask {
            let slot = store.activeSlot
            let isMasked = slot?.maskWarpIDs.contains(warp.warpID) == true
            let currentMask: ProjectStore.SurfaceMaskMode = !isMasked
                ? .off
                : (slot?.maskInverse == true ? .cutout : .inside)

            HStack(spacing: 6) {
                ForEach(ProjectStore.SurfaceMaskMode.allCases) { m in
                    let isOn = currentMask == m
                    Button {
                        store.setActiveSlotSurfaceMaskMode(warpID: warp.warpID, mode: m)
                    } label: {
                        Text(m.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(isOn ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: 32)
                            .background(
                                isOn ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mask \(m.rawValue)")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .frame(height: 34)
        } else {
            let pt = MapPadGeometryMath.readoutPoint(
                warp: warp,
                mode: mode,
                cornerIndex: targetCorner,
                sideIndex: targetSide,
                selectedEdgePointID: selectedEdgePointID
            )
            let targetTitle = activeTargetTitle(for: warp)

            HStack {
                Button {
                    showingTargetPicker.toggle()
                } label: {
                    HStack(spacing: 5) {
                        Text(targetTitle)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                        Image(systemName: showingTargetPicker ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(FocusTheme.Palette.textMuted)
                    }
                    .padding(.horizontal, 8)
                    .frame(minHeight: 32)
                    .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Select target, \(targetTitle)")

                Spacer()

                Text("X \(Int((pt.x * 100).rounded()))%   Y \(Int((pt.y * 100).rounded()))%")
                    .font(ApexTheme.numberFont(12))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
            }
            .frame(height: 34)
        }
    }

    private func activeTargetTitle(for warp: WarpView) -> String {
        if mode == .warp && warp.kind != .sphere {
            return "\(MapPadGeometryMath.sideLabels[targetSide % 4]) edge"
        }
        if targetCorner == 4 {
            return "Surface"
        }
        if warp.kind == .sphere && warp.shapeGeometry.circleEdgesMode {
            return "\(MapPadGeometryMath.sideLabels[targetCorner % 4]) edge"
        }
        return MapPadGeometryMath.cornerLabels[min(max(targetCorner, 0), 4)]
    }

    // MARK: - Inline Target Picker

    private func targetPickerGrid(for warp: WarpView) -> some View {
        let isWarp = mode == .warp && warp.kind != .sphere
        let options: [(Int, String)] = isWarp
            ? (0..<4).map { ($0, "\(MapPadGeometryMath.sideLabels[$0]) edge") }
            : (warp.kind == .sphere && warp.shapeGeometry.circleEdgesMode
                ? (0..<4).map { ($0, "\(MapPadGeometryMath.sideLabels[$0]) edge") } + [(4, "Surface")]
                : [(4, "Surface"), (0, "Corner 1 (TL)"), (1, "Corner 2 (TR)"), (2, "Corner 3 (BR)"), (3, "Corner 4 (BL)")])

        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], spacing: 8) {
            ForEach(options, id: \.0) { index, label in
                let isSelected = isWarp ? (targetSide == index) : (targetCorner == index)
                Button {
                    if isWarp {
                        targetSide = index
                        syncEdgeSelectionForCurrentSide()
                    } else {
                        targetCorner = index
                        store.selectCorner(index < 4 ? index : nil)
                    }
                    showingTargetPicker = false
                } label: {
                    Text(label)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(isSelected ? FocusTheme.Palette.voltInk : .white)
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(
                            isSelected ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Relative XY Trackpad

    private func relativeTrackpad(for warp: WarpView) -> some View {
        let accent = mode == .warp ? FocusTheme.Palette.cyan : FocusTheme.Palette.volt
        let pt = MapPadGeometryMath.readoutPoint(
            warp: warp,
            mode: mode,
            cornerIndex: targetCorner,
            sideIndex: targetSide,
            selectedEdgePointID: selectedEdgePointID
        )
        let hintText: String = {
            if !warp.isVisible { return "Hidden · Show in Layers" }
            if mode == .warp { return "Drag to bend \(MapPadGeometryMath.sideLabels[targetSide % 4].lowercased()) edge" }
            if mode == .mask { return "Drag to move surface" }
            return targetCorner == 4 ? "Drag to move surface" : "Drag to align corner"
        }()

        return GeometryReader { geo in
            let center = CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.5)
            let puck = padCursor ?? center
            let active = padBaseline != nil

            ZStack {
                LinearGradient(
                    colors: [
                        mode == .warp
                            ? Color(red: 14/255, green: 26/255, blue: 34/255)
                            : Color(red: 20/255, green: 24/255, blue: 31/255),
                        Color(red: 13/255, green: 16/255, blue: 21/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Subtle 16pt dot grid
                Canvas { ctx, size in
                    let step: CGFloat = 16
                    var x: CGFloat = step
                    while x < size.width {
                        var y: CGFloat = step
                        while y < size.height {
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x - 0.75, y: y - 0.75, width: 1.5, height: 1.5)),
                                with: .color(Color.white.opacity(0.20))
                            )
                            y += step
                        }
                        x += step
                    }
                }
                .allowsHitTesting(false)

                // Hairline crosshairs
                Path { p in
                    p.move(to: CGPoint(x: puck.x, y: 0))
                    p.addLine(to: CGPoint(x: puck.x, y: geo.size.height))
                    p.move(to: CGPoint(x: 0, y: puck.y))
                    p.addLine(to: CGPoint(x: geo.size.width, y: puck.y))
                }
                .stroke(accent.opacity(active ? 0.32 : 0.14), lineWidth: 1)
                .allowsHitTesting(false)

                // Crosshair puck
                ZStack {
                    Circle()
                        .fill(accent.opacity(active ? 0.28 : 0.12))
                        .frame(width: active ? 38 : 28, height: active ? 38 : 28)
                    Circle()
                        .stroke(accent, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    Circle()
                        .fill(accent)
                        .frame(width: 6, height: 6)
                }
                .position(puck)
                .allowsHitTesting(false)

                if !active {
                    Text(hintText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(FocusTheme.Palette.textMuted)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(FocusTheme.Palette.obsidian.opacity(0.72), in: Capsule())
                        .offset(y: min(geo.size.height * 0.28, 34))
                        .allowsHitTesting(false)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: FocusTheme.Radius.pad, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: FocusTheme.Radius.pad, style: .continuous)
                    .stroke(Color.white.opacity(active ? 0.28 : 0.13), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 1)
                    .onChanged { value in
                        guard warp.isVisible, store.selectedWarpID == warp.warpID else { return }
                        if padBaseline == nil {
                            let existingEdge = MapPadGeometryMath.activeEdgePoint(
                                in: warp,
                                side: targetSide,
                                preferredID: selectedEdgePointID
                            )
                            let edgeID = existingEdge?.id ?? UUID().uuidString
                            padBaseline = (warp, edgeID)
                            store.beginUndoGroup()
                        }
                        guard let base = padBaseline else { return }

                        let clampedCursor = CGPoint(
                            x: min(max(value.location.x, 14), max(geo.size.width - 14, 14)),
                            y: min(max(value.location.y, 14), max(geo.size.height - 14, 14))
                        )
                        padCursor = clampedCursor

                        // Scale pad translation to normalized canvas coordinates using the active stage size.
                        let fitted = FocusCameraMath.fittedFullFrame(
                            in: stageSize.width > 1 ? stageSize : CGSize(width: 360, height: 202),
                            aspect: store.effectiveCanvasAspectRatio,
                            inset: Self.stageInset
                        )
                        let map = StageMapping(fitted: fitted, viewport: viewport)
                        let denomW = max(Double(map.width), 120.0)
                        let denomH = max(Double(map.height), 120.0)
                        let dx = Double(value.translation.width) / denomW
                        let dy = Double(value.translation.height) / denomH

                        if let result = MapPadGeometryMath.applyingPadDelta(
                            to: base.warp,
                            mode: mode,
                            cornerIndex: targetCorner,
                            sideIndex: targetSide,
                            edgePointID: base.edgeID,
                            deltaX: dx,
                            deltaY: dy,
                            allWarps: store.document.mapping.warpViews,
                            canvasRect: store.document.mapping.canvasRect,
                            snapEnabled: store.isSnappingEnabled,
                            precision: precisionMode,
                            zoom: viewport.zoom
                        ) {
                            store.activeSnapTarget = result.snapTarget
                            if let edgeID = result.activeEdgeID {
                                selectedEdgePointID = edgeID
                            }
                            store.replaceWarpGeometry(result.warp)
                        }
                    }
                    .onEnded { _ in
                        if padBaseline != nil {
                            padBaseline = nil
                            padCursor = nil
                            store.activeSnapTarget = nil
                            store.endUndoGroup()
                        }
                    }
            )
        }
        .frame(minHeight: 112)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(activeTargetTitle(for: warp)) trackpad")
        .accessibilityValue("X \(Int((pt.x * 100).rounded())) percent, Y \(Int((pt.y * 100).rounded())) percent")
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 0.02 : -0.02
            nudgeFromAccessibility(dx: step, dy: 0, warp: warp)
        }
        .accessibilityAction(named: "Nudge Right") {
            nudgeFromAccessibility(dx: 0.02, dy: 0, warp: warp)
        }
        .accessibilityAction(named: "Nudge Left") {
            nudgeFromAccessibility(dx: -0.02, dy: 0, warp: warp)
        }
        .accessibilityAction(named: "Nudge Down") {
            nudgeFromAccessibility(dx: 0, dy: 0.02, warp: warp)
        }
        .accessibilityAction(named: "Nudge Up") {
            nudgeFromAccessibility(dx: 0, dy: -0.02, warp: warp)
        }
    }

    private func nudgeFromAccessibility(dx: Double, dy: Double, warp: WarpView) {
        guard warp.isVisible, store.selectedWarpID == warp.warpID else { return }
        let existingEdge = MapPadGeometryMath.activeEdgePoint(
            in: warp,
            side: targetSide,
            preferredID: selectedEdgePointID
        )
        let edgeID = existingEdge?.id ?? UUID().uuidString
        guard let result = MapPadGeometryMath.applyingPadDelta(
            to: warp,
            mode: mode,
            cornerIndex: targetCorner,
            sideIndex: targetSide,
            edgePointID: edgeID,
            deltaX: dx,
            deltaY: dy,
            allWarps: store.document.mapping.warpViews,
            canvasRect: store.document.mapping.canvasRect,
            snapEnabled: store.isSnappingEnabled,
            precision: precisionMode,
            zoom: viewport.zoom
        ) else {
            return
        }
        store.beginUndoGroup()
        store.activeSnapTarget = nil
        if let activeEdgeID = result.activeEdgeID {
            selectedEdgePointID = activeEdgeID
        }
        store.replaceWarpGeometry(result.warp)
        store.endUndoGroup()
    }

    // MARK: - Bottom Switches (`Snap`, `Curve`, `Precision`)

    private func switchRow(for warp: WarpView) -> some View {
        let activeEdge = MapPadGeometryMath.activeEdgePoint(
            in: warp,
            side: targetSide,
            preferredID: selectedEdgePointID
        )
        return HStack(spacing: 8) {
            Button {
                store.isSnappingEnabled.toggle()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "dot.squareshape.split.2x2")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Snap")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(store.isSnappingEnabled ? FocusTheme.Palette.volt : FocusTheme.Palette.textSecondary)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(
                    store.isSnappingEnabled ? FocusTheme.Palette.volt.opacity(0.12) : FocusTheme.Palette.chip,
                    in: Capsule()
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Snap corners")
            .accessibilityAddTraits(store.isSnappingEnabled ? .isSelected : [])

            Spacer(minLength: 4)

            if mode == .warp, let ep = activeEdge {
                Button {
                    selectedEdgePointID = ep.id
                    inlinePanel = .bendCurve
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Curve")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(FocusTheme.Palette.cyan)
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(FocusTheme.Palette.cyan.opacity(0.14), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Adjust bend curve")
            }

            Button {
                precisionMode.toggle()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "scope")
                        .font(.system(size: 13, weight: .semibold))
                    Text(precisionMode ? "Precision 10:1" : "Precision")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(precisionMode ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(
                    precisionMode ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                    in: Capsule()
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Precision mode")
            .accessibilityAddTraits(precisionMode ? .isSelected : [])
        }
        .frame(height: 38)
    }

    // MARK: - Inline Sub-Panels (Never obscure the live preview; stay open across Undo/Redo)

    @ViewBuilder
    private func inlineSubPanel(for warp: WarpView) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text(inlinePanelTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    inlinePanel = .none
                    isAddingPointOnCanvas = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(FocusTheme.Palette.chip, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close panel")
            }

            switch inlinePanel {
            case .toolsMenu:
                toolsMenuBody(for: warp)
            case .rounded:
                roundedInlineBody(for: warp)
            case .bendCurve:
                bendCurveInlineBody(for: warp)
            case .flipUV:
                flipUVInlineBody(for: warp)
            case .none:
                EmptyView()
            }
        }
    }

    private var inlinePanelTitle: String {
        switch inlinePanel {
        case .toolsMenu: return "Surface Tools"
        case .rounded: return "Round Corners"
        case .bendCurve: return "Bend Curve"
        case .flipUV: return "Flip & Rotate UV"
        case .none: return ""
        }
    }

    private func toolsMenuBody(for warp: WarpView) -> some View {
        let isCircle = warp.kind == .sphere
        let hasReferenceWall = store.mappingBackgroundImage != nil
        let canDelete = store.document.mapping.warpViews.count > 1
        let canDuplicate = QuadDuplicator.duplicatedCopy(
            of: warp.points,
            canvasRect: store.document.mapping.canvasRect
        ) != nil

        return ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 8)], spacing: 8) {
                if isCircle {
                    toolTile("Sphere", icon: "rotate.3d", active: warp.isSphere) {
                        store.toggleSelectedWarpSphere()
                    }
                    toolTile("Edges", icon: "circle.grid.cross.fill", active: warp.shapeGeometry.circleEdgesMode) {
                        store.toggleSelectedCircleEdgesMode()
                    }
                } else {
                    toolTile("Round", icon: "square.dashed", active: warp.cornerRadius > 0.01) {
                        inlinePanel = .rounded
                    }
                    toolTile("Bend", icon: "point.topleft.down.to.point.bottomright.curvepath", active: !warp.shapeGeometry.edgePoints.isEmpty) {
                        syncEdgeSelectionForCurrentSide()
                        inlinePanel = .bendCurve
                    }
                    toolTile("Add Point", icon: "plus.circle", active: isAddingPointOnCanvas) {
                        isAddingPointOnCanvas.toggle()
                        inlinePanel = .none
                    }
                }
                toolTile("Flip / UV", icon: "arrow.left.arrow.right", active: warp.shapeGeometry.hasUVTransform) {
                    inlinePanel = .flipUV
                }
                toolTile("Layers", icon: "square.3.layers.3d") {
                    inlinePanel = .none
                    showsLayers = true
                }
                PhotosPicker(selection: $pickedPhotoItem, matching: .images) {
                    VStack(spacing: 5) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 16, weight: .semibold))
                        Text(hasReferenceWall ? "Change Wall" : "Ref Wall")
                            .font(.system(size: 12, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(hasReferenceWall ? FocusTheme.Palette.cyan : .white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                if hasReferenceWall {
                    toolTile("Clear Wall", icon: "xmark.circle") {
                        store.clearMappingBackgroundImage()
                    }
                }

                toolTile("Duplicate", icon: "square.on.square", enabled: canDuplicate) {
                    store.duplicateSelectedQuad()
                    inlinePanel = .none
                }
                toolTile(warp.isVisible ? "Hide" : "Show", icon: warp.isVisible ? "eye.slash" : "eye") {
                    store.toggleVisibilityForSelectedQuad()
                }
                toolTile("Delete", icon: "trash", enabled: canDelete, destructive: true) {
                    store.deleteSelectedQuad()
                    inlinePanel = .none
                }
            }
        }
    }

    private func toolTile(
        _ title: String,
        icon: String,
        enabled: Bool = true,
        active: Bool = false,
        destructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(
                destructive ? FocusTheme.Palette.crimson
                    : (active ? FocusTheme.Palette.voltInk : .white)
            )
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(
                active ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }

    private func roundedInlineBody(for warp: WarpView) -> some View {
        let mask = warp.shapeGeometry.roundedCorners
        let radiusBinding = Binding<Double>(
            get: { warp.cornerRadius },
            set: { store.setSelectedWarpCornerRadius($0, recordUndo: false) }
        )
        return VStack(spacing: 14) {
            HStack(spacing: 16) {
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        roundCornerToggle(index: 0, isOn: mask.indices.contains(0) ? mask[0] : true, label: "TL")
                        roundCornerToggle(index: 1, isOn: mask.indices.contains(1) ? mask[1] : true, label: "TR")
                    }
                    HStack(spacing: 6) {
                        roundCornerToggle(index: 3, isOn: mask.indices.contains(3) ? mask[3] : true, label: "BL")
                        roundCornerToggle(index: 2, isOn: mask.indices.contains(2) ? mask[2] : true, label: "BR")
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Corner Radius")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(FocusTheme.Palette.textSecondary)
                        Spacer()
                        Text("\(Int((warp.cornerRadius * 200).rounded()))%")
                            .font(ApexTheme.numberFont(13))
                            .foregroundStyle(.white)
                    }
                    Slider(value: radiusBinding, in: 0.0...0.5) { editing in
                        if editing {
                            store.beginUndoGroup()
                        } else {
                            store.endUndoGroup()
                        }
                    }
                    .tint(FocusTheme.Palette.volt)
                    .accessibilityLabel("Corner radius")
                }
            }
            .padding(14)
            .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            Spacer(minLength: 0)
        }
    }

    private func roundCornerToggle(index: Int, isOn: Bool, label: String) -> some View {
        Button {
            store.toggleSelectedWarpRoundedCorner(index: index)
        } label: {
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(isOn ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                .frame(width: 34, height: 34)
                .background(
                    isOn ? FocusTheme.Palette.volt : FocusTheme.Palette.chip,
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Round \(label) corner")
    }

    private func bendCurveInlineBody(for warp: WarpView) -> some View {
        let activePoint = MapPadGeometryMath.activeEdgePoint(
            in: warp,
            side: targetSide,
            preferredID: selectedEdgePointID
        ) ?? warp.shapeGeometry.edgePoints.first
        let curveBinding = Binding<Double>(
            get: { activePoint?.curve ?? 0.0 },
            set: { newVal in
                guard let pid = activePoint?.id else { return }
                store.setEdgeControlPointCurve(warpID: warp.warpID, pointID: pid, curve: newVal, recordUndo: false)
            }
        )

        return VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(activePoint != nil ? "\(MapPadGeometryMath.sideLabels[activePoint!.side % 4]) Edge Curve" : "No Bend Point Selected")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(FocusTheme.Palette.textSecondary)
                    Spacer()
                    Text("\(Int(((activePoint?.curve ?? 0) * 100).rounded()))%")
                        .font(ApexTheme.numberFont(13))
                        .foregroundStyle(.white)
                }
                Slider(value: curveBinding, in: 0.0...1.0) { editing in
                    if editing, activePoint != nil {
                        store.beginUndoGroup()
                    } else {
                        store.endUndoGroup()
                    }
                }
                .tint(FocusTheme.Palette.cyan)
                .disabled(activePoint == nil)
                .opacity(activePoint == nil ? 0.4 : 1.0)
                .accessibilityLabel("Bend curve")
            }
            .padding(14)
            .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            if let ep = activePoint {
                Button(role: .destructive) {
                    selectedEdgePointID = nil
                    store.deleteEdgeControlPoint(warpID: warp.warpID, pointID: ep.id)
                } label: {
                    Label("Delete Bend Point", systemImage: "trash")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.crimson)
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background(FocusTheme.Palette.crimson.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Text("Tap a + handle on the canvas or drag in Warp mode to add a bend point.")
                    .font(.system(size: 12))
                    .foregroundStyle(FocusTheme.Palette.textMuted)
                    .multilineTextAlignment(.center)
            }
            Spacer(minLength: 0)
        }
    }

    private func flipUVInlineBody(for warp: WarpView) -> some View {
        let geom = warp.shapeGeometry
        return VStack(spacing: 12) {
            HStack(spacing: 8) {
                toolTile("Rotate 90°", icon: "rotate.right", active: geom.uvRotationQuarterTurns != 0) {
                    store.rotateSelectedWarpUV90()
                }
                toolTile("Flip H", icon: "arrow.left.arrow.right", active: geom.uvFlipH) {
                    store.flipSelectedWarpHorizontal()
                }
                toolTile("Flip V", icon: "arrow.up.arrow.down", active: geom.uvFlipV) {
                    store.flipSelectedWarpVertical()
                }
                toolTile("Reset", icon: "arrow.counterclockwise", enabled: geom.hasUVTransform) {
                    store.resetSelectedWarpFlipAndRotation()
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func syncEdgeSelectionForCurrentSide() {
        guard let warp = selectedWarp else {
            selectedEdgePointID = nil
            return
        }
        selectedEdgePointID = MapPadGeometryMath.activeEdgePoint(
            in: warp,
            side: targetSide,
            preferredID: selectedEdgePointID
        )?.id
    }
}
