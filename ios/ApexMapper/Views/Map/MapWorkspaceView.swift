import SwiftUI
import ApexCore

/// Active granular shape-editing tool in Map mode, matching Lazy Lighting v4.3.
enum MapShapeTool: Equatable {
    case none
    case rounded
    case addPoint
    case bend
    case flip
    case precision
}

/// Map-mode body matching Lazy Lighting v4.3:
/// Near-black workspace with fitted checkerboard/grid mapping canvas, Undo/Redo + Zoom pills,
/// Lazy Lighting contextual shape options (`Duplicate`, `Delete`, `|`, `Hide`, `Rounded` / `Sphere`,
/// `Add Point` / `Edges`, `Bend`, `Flip`, `Precision`, `Layers`, `Snap`), expandable tool sub-trays
/// (2x2 Rounded Corner Selector + Radius slider, Bend Curve slider, Flip Rotate/H/V/Reset bar,
/// Precision pad), and anchored shape deck with Add Shape sheet.
struct MapWorkspaceView: View {
    @ObservedObject var store: ProjectStore

    @State private var viewport = StageViewport.identity
    @State private var activeTool: MapShapeTool = .none
    @State private var selectedEdgePointID: String?
    @State private var precisionTarget: PrecisionTarget = .corner(0)
    @State private var showsLayers = false
    @State private var showsAddShape = false

    private static let quickZoom: CGFloat = 2

    private var showsPrecision: Bool { activeTool == .precision }

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            Group {
                if isLandscape {
                    HStack(spacing: 0) {
                        workspace
                        ScrollView {
                            controls(isLandscape: true)
                        }
                        .frame(width: ApexTheme.inspectorWidth)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .background(ApexTheme.Palette.panel)
                        .overlay(alignment: .leading) {
                            Rectangle().fill(ApexTheme.Palette.hairline).frame(width: 1)
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        workspace
                        if showsPrecision {
                            ScrollView {
                                controls(isLandscape: false)
                            }
                            .frame(height: min(geo.size.height * 0.61, 435))
                            .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .bottom))
                        } else {
                            controls(isLandscape: false)
                                .fixedSize(horizontal: false, vertical: true)
                                .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .bottom))
                        }
                    }
                }
            }
        }
        .background(ApexTheme.Palette.base)
        .sheet(isPresented: $showsLayers) {
            LayersSheet(store: store)
        }
        .sheet(isPresented: $showsAddShape) {
            AddShapeSheet(store: store)
                .presentationDetents([.medium, .large])
        }
        .onChange(of: store.selectedWarpID) { _, id in
            selectedEdgePointID = nil
            if id == nil {
                activeTool = .none
            } else if let warp = store.selectedWarp, warp.kind == .sphere,
                      (activeTool == .rounded || activeTool == .addPoint || activeTool == .bend) {
                activeTool = .none
            }
        }
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: store.selectedWarpID == nil)
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: activeTool)
    }

    // MARK: - Workspace

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var workspace: some View {
        ZStack(alignment: .topTrailing) {
            MappingCanvasView(
                store: store,
                viewport: $viewport,
                highlightedCorner: showsPrecision ? precisionTarget.cornerIndex : nil,
                activeTool: activeTool,
                selectedEdgePointID: $selectedEdgePointID
            )
            .padding(.top, verticalSizeClass == .compact ? 0 : (showsPrecision ? 36 : (store.selectedWarp != nil ? 44 : 0)))
            .clipped()

            HStack(spacing: ApexTheme.Space.s) {
                StageHistory(store: store)
                zoomButton
            }
            .padding(ApexTheme.Space.s)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ApexTheme.Palette.base)
        .clipped()
    }

    private var zoomButton: some View {
        let zoom = viewport.zoom
        let isZoomed = !viewport.isIdentity
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if isZoomed {
                    viewport = .identity
                } else {
                    viewport = StageViewport(zoom: Self.quickZoom, offset: .zero)
                }
            }
        } label: {
            Image(systemName: isZoomed ? "minus.magnifyingglass" : "plus.magnifyingglass")
                .font(.system(size: 16))
                .foregroundStyle(ApexTheme.Palette.ink)
                .frame(width: 44, height: 44)
                .background(ApexTheme.Palette.raised, in: Circle())
                .shadow(color: ApexTheme.Palette.shade(0.45), radius: 3, y: 2)
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Stage zoom")
        .accessibilityValue("\(Int((zoom * 100).rounded())) percent")
    }

    // MARK: - Controls

    @ViewBuilder
    private func controls(isLandscape: Bool) -> some View {
        VStack(spacing: 0) {
            if isLandscape { Spacer(minLength: 0) }
            if let selected = store.selectedWarp {
                toolSubTray(for: selected)
                toolRow(selected: selected)
                    .transition(.opacity)
                Rectangle().fill(ApexTheme.Palette.hairline).frame(height: 1)
            }
            ShapeThumbnailStrip(store: store) {
                showsAddShape = true
            }
        }
    }

    @ViewBuilder
    private func toolSubTray(for selected: WarpView) -> some View {
        switch activeTool {
        case .precision:
            PrecisionPad(store: store, target: $precisionTarget)
                .padding(.horizontal, ApexTheme.Space.m)
                .padding(.top, ApexTheme.Space.s)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .rounded:
            roundedSubTray(for: selected)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .bend:
            bendSubTray(for: selected)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .flip:
            flipSubTray(for: selected)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .none, .addPoint:
            EmptyView()
        }
    }

    /// Lazy Lighting-style 2x2 corner toggle grid + continuous Corner Radius slider.
    private func roundedSubTray(for selected: WarpView) -> some View {
        let mask = selected.shapeGeometry.roundedCorners
        let radiusBinding = Binding<Double>(
            get: { selected.cornerRadius },
            set: { store.setSelectedWarpCornerRadius($0, recordUndo: false) }
        )
        return HStack(spacing: 16) {
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    cornerMaskTile(index: 0, isOn: mask.indices.contains(0) ? mask[0] : true, label: "Round top left")
                    cornerMaskTile(index: 1, isOn: mask.indices.contains(1) ? mask[1] : true, label: "Round top right")
                }
                HStack(spacing: 4) {
                    cornerMaskTile(index: 3, isOn: mask.indices.contains(3) ? mask[3] : true, label: "Round bottom left")
                    cornerMaskTile(index: 2, isOn: mask.indices.contains(2) ? mask[2] : true, label: "Round bottom right")
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Corner Radius")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                    Spacer()
                    Text("\(Int((selected.cornerRadius * 200).rounded()))%")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                }
                Slider(value: radiusBinding, in: 0.0...0.5) { editing in
                    if editing {
                        store.pushUndoSnapshot()
                    } else {
                        store.endInteractiveDrag()
                    }
                }
                .tint(ApexTheme.Palette.action)
                .accessibilityLabel("Corner radius")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    private func cornerMaskTile(index: Int, isOn: Bool, label: String) -> some View {
        Button {
            store.toggleSelectedWarpRoundedCorner(index: index)
        } label: {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(isOn ? ApexTheme.Palette.action.opacity(0.45) : ApexTheme.Palette.wash(0.06))
                .overlay {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(isOn ? ApexTheme.Palette.action : ApexTheme.Palette.wash(0.28), lineWidth: 1.5)
                }
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Lazy Lighting-style `Curve` slider controlling the selected bend point's cubic Bezier tension.
    private func bendSubTray(for selected: WarpView) -> some View {
        let edgePoints = selected.shapeGeometry.edgePoints
        let activePoint = edgePoints.first(where: { $0.id == selectedEdgePointID })
        let curveBinding = Binding<Double>(
            get: { activePoint?.curve ?? 0.0 },
            set: { newVal in
                guard let pid = activePoint?.id else { return }
                store.setEdgeControlPointCurve(warpID: selected.warpID, pointID: pid, curve: newVal, recordUndo: false)
            }
        )
        return HStack(spacing: 14) {
            Text("Curve")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(activePoint != nil ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.textSecondary)
                .frame(width: 56, alignment: .leading)

            Slider(value: curveBinding, in: 0.0...1.0) { editing in
                if editing, activePoint != nil {
                    store.pushUndoSnapshot()
                } else {
                    store.endInteractiveDrag()
                }
            }
            .tint(ApexTheme.Palette.action)
            .disabled(activePoint == nil)
            .opacity(activePoint == nil ? 0.45 : 1.0)
            .accessibilityLabel("Curve")
            .accessibilityValue("\(Int(((activePoint?.curve ?? 0) * 100).rounded()))%")

            Text("\(Int(((activePoint?.curve ?? 0) * 100).rounded()))%")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundStyle(activePoint != nil ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.textTertiary)
                .frame(width: 38, alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    /// Lazy Lighting-style Flip sub-bar: `Rotate | Flip H | Flip V | Reset`.
    private func flipSubTray(for selected: WarpView) -> some View {
        let geom = selected.shapeGeometry
        return HStack(spacing: 14) {
            Spacer(minLength: 0)
            flipSubButton("Rotate", systemImage: "rotate.right", isActive: geom.uvRotationQuarterTurns != 0) {
                store.rotateSelectedWarpUV90()
            }
            flipSubButton("Flip H", systemImage: "arrow.left.arrow.right", isActive: geom.uvFlipH) {
                store.flipSelectedWarpHorizontal()
            }
            flipSubButton("Flip V", systemImage: "arrow.up.arrow.down", isActive: geom.uvFlipV) {
                store.flipSelectedWarpVertical()
            }
            flipSubButton("Reset", systemImage: "arrow.counterclockwise", isEnabled: geom.hasUVTransform) {
                store.resetSelectedWarpFlipAndRotation()
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    private func flipSubButton(
        _ title: String,
        systemImage: String,
        isEnabled: Bool = true,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .regular))
                Text(title)
                    .font(.system(size: 11, weight: .regular))
            }
            .foregroundStyle(isActive ? ApexTheme.Palette.activeTabOnSurface : ApexTheme.Palette.textPrimary)
            .frame(minWidth: 56, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.35)
        .accessibilityLabel(title)
    }

    private func toolRow(selected: WarpView) -> some View {
        let warps = store.document.mapping.warpViews
        let canDuplicate = QuadDuplicator.duplicatedCopy(
            of: selected.points,
            canvasRect: store.document.mapping.canvasRect
        ) != nil
        let isCircle = selected.kind == .sphere
        let isRoundedOn = activeTool == .rounded
        let isAddPointOn = activeTool == .addPoint
        let isBendOn = activeTool == .bend
        let isFlipOn = activeTool == .flip

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                toolButton("Duplicate", systemImage: "square.on.square", isEnabled: canDuplicate) {
                    store.duplicateSelectedQuad()
                }
                toolButton("Delete", systemImage: "trash", isEnabled: warps.count > 1, isDestructive: true) {
                    store.deleteSelectedQuad()
                }
                Rectangle()
                    .fill(ApexTheme.Palette.wash(0.16))
                    .frame(width: 1, height: 28)
                    .padding(.horizontal, 2)
                toolButton(
                    selected.isVisible ? "Hide" : "Show",
                    systemImage: selected.isVisible ? "eye.slash" : "eye"
                ) {
                    store.toggleVisibilityForSelectedQuad()
                }
                if isCircle {
                    toolButton("Sphere", systemImage: "rotate.3d", isActive: selected.isSphere) {
                        store.toggleSelectedWarpSphere()
                    }
                    toolButton(
                        "Edges",
                        systemImage: "circle.grid.cross.fill",
                        isActive: selected.shapeGeometry.circleEdgesMode
                    ) {
                        store.toggleSelectedCircleEdgesMode()
                    }
                } else {
                    toolButton("Rounded", systemImage: "square.dashed", isActive: isRoundedOn) {
                        activeTool = isRoundedOn ? .none : .rounded
                    }
                    toolButton("Add Point", systemImage: "plus.circle", isActive: isAddPointOn) {
                        activeTool = isAddPointOn ? .none : .addPoint
                    }
                    toolButton("Bend", systemImage: "point.topleft.down.to.point.bottomright.curvepath", isActive: isBendOn) {
                        if isBendOn {
                            activeTool = .none
                        } else {
                            activeTool = .bend
                            // Auto-select the first existing edge point if one exists so the Curve slider is immediately live
                            if selectedEdgePointID == nil, let first = selected.shapeGeometry.edgePoints.first {
                                selectedEdgePointID = first.id
                            }
                        }
                    }
                }
                toolButton("Flip", systemImage: "arrow.left.arrow.right", isActive: isFlipOn) {
                    activeTool = isFlipOn ? .none : .flip
                }
                toolButton("Precision", systemImage: "scope", isActive: showsPrecision) {
                    activeTool = showsPrecision ? .none : .precision
                }
                toolButton("Layers", systemImage: "square.3.layers.3d") {
                    showsLayers = true
                }
                toolButton("Snap", systemImage: "dot.squareshape.split.2x2", isActive: store.isSnappingEnabled) {
                    store.isSnappingEnabled.toggle()
                }
            }
            .padding(.horizontal, ApexTheme.Space.m)
            .padding(.vertical, 8)
        }
    }

    private func toolButton(
        _ title: String,
        systemImage: String,
        isEnabled: Bool = true,
        isActive: Bool = false,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        let foreground: Color = isActive
            ? ApexTheme.Palette.onAction
            : (isDestructive ? ApexTheme.Palette.destructive : ApexTheme.Palette.textPrimary)
        return Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .regular))
                Text(title)
                    .font(.system(size: 11, weight: .regular))
                    .lineLimit(1)
            }
            .foregroundStyle(foreground)
            .frame(minWidth: 56, minHeight: 62)
            .padding(.horizontal, isActive ? 4 : 0)
            .background(
                isActive ? ApexTheme.Palette.action : Color.clear,
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.35)
        .accessibilityLabel(title == "Delete" || title == "Duplicate" ? "\(title) quad" : title)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
