import SwiftUI
import ApexCore
import ApexRender

/// Interactive touch mapping canvas overlaid on the live Metal preview canvas.
///
/// Supports:
/// - Zero-jump relative corner pin dragging (extending freely past `canvasRect`, clipped at projector output)
/// - Whole-shape interior body dragging and direct single-edge dragging for fast stretching/skewing
/// - `Add Point` segment `[+]` insertion, draggable rounded-square vertices, and floating delete badge
/// - `Bend` cubic Bezier curve editing with draggable white circular tangent handles & live Coons-patch distortion
/// - Circle `Edges` mode (N/E/S/W ellipse handles)
/// - Unrestricted Rotate and Scale purple grips that transform corners, added points, and Bezier tangents together
struct MappingCanvasView: View {
    @ObservedObject var store: ProjectStore
    private let viewport: Binding<StageViewport>?
    /// Corner index emphasised by the precision pad, if open.
    private let highlightedCorner: Int?
    /// Optional edge index (`0=Top, 1=Right, 2=Bottom, 3=Left`) emphasised by Focus Map Pad in Warp mode.
    private let highlightedEdgeSide: Int?
    private let activeTool: MapShapeTool
    private let selectedEdgePointID: Binding<String?>?
    /// Optional explicit inset around the fitted stage frame (defaults to Classic `min(width * 0.1, 54)`).
    private let stageInset: CGFloat?

    @State private var cornerDragBaseline: (warpID: String, index: Int, startPoint: NormalizedPoint)?
    @State private var circleEdgeDragBaseline: (warpID: String, side: Int, baselineWarp: WarpView)?
    @State private var edgePointDragBaseline: (warpID: String, pointID: String, startPoint: NormalizedPoint)?
    @State private var tangentDragBaseline: (warpID: String, pointID: String, isOut: Bool, startHandle: NormalizedPoint)?
    @State private var canvasDragMode: CanvasDragMode?
    @State private var gripBaseline: GripBaseline?
    @State private var magnifyBaseline: StageViewport?

    /// Named canvas space so drag deltas are measured cleanly in unscaled overlay coordinates.
    private static let canvasSpace = "mappingCanvas"
    private let cornerLabels = ["TL", "TR", "BR", "BL"]
    private let circleEdgeLabels = ["Top", "Right", "Bottom", "Left"]

    init(
        store: ProjectStore,
        viewport: Binding<StageViewport>? = nil,
        highlightedCorner: Int? = nil,
        highlightedEdgeSide: Int? = nil,
        activeTool: MapShapeTool = .none,
        selectedEdgePointID: Binding<String?>? = nil,
        stageInset: CGFloat? = nil
    ) {
        self.store = store
        self.viewport = viewport
        self.highlightedCorner = highlightedCorner
        self.highlightedEdgeSide = highlightedEdgeSide
        self.activeTool = activeTool
        self.selectedEdgePointID = selectedEdgePointID
        self.stageInset = stageInset
    }

    private enum CanvasDragMode {
        case panStage(startOffset: CGSize)
        case moveBody(warpID: String, baselineWarp: WarpView)
        case moveEdge(warpID: String, side: Int, baselineWarp: WarpView)
    }

    private struct GripBaseline {
        let warpID: String
        let warp: WarpView
        let center: NormalizedPoint
        let centerScreen: CGPoint
        let startAngle: Double
        let startDistance: Double
        var didPushUndo: Bool
    }

    private var activeEdgePointID: String? {
        selectedEdgePointID?.wrappedValue
    }

    private func setSelectedEdgePoint(_ id: String?) {
        selectedEdgePointID?.wrappedValue = id
    }

    var body: some View {
        if viewport == nil {
            canvas
                .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(ApexTheme.Palette.stageWash(0.14), lineWidth: 1)
                )
        } else {
            canvas
        }
    }

    private var currentViewport: StageViewport { viewport?.wrappedValue ?? .identity }

    private func fittedRect(in size: CGSize) -> CGRect {
        guard viewport != nil else { return CGRect(origin: .zero, size: size) }
        let inset = stageInset ?? min(size.width * 0.1, 54)
        let availW = max(size.width - inset * 2, 1)
        let availH = max(size.height - inset * 2, 1)
        let aspect = CGFloat(max(store.effectiveCanvasAspectRatio, 0.01))
        var w = availW
        var h = w / aspect
        if h > availH {
            h = availH
            w = h * aspect
        }
        return CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h)
    }

    private var canvas: some View {
        GeometryReader { geo in
            let size = geo.size
            let fitted = fittedRect(in: size)
            let vp = currentViewport
            let map = StageMapping(fitted: fitted, viewport: vp)
            ZStack(alignment: .topLeading) {
                // Live Metal renderer locally, or low-latency desktop preview stream when remote,
                // scaled as a whole by the editor-local viewport.
                Group {
                    if let remoteSession = store.remoteSession {
                        RemoteStagePreviewView(remote: remoteSession, store: store)
                    } else {
                        ApexMetalView(
                            document: store.presentationDocument,
                            selectedWarpID: nil,
                            mode: .editor,
                            videoPool: store.videoPool,
                            showsTestPattern: store.showsTestPattern,
                            renderClock: store.renderClock,
                            syncVideoPool: false,
                            watermark: store.previewWatermark
                        )
                    }
                }
                .frame(width: fitted.width, height: fitted.height)
                .overlay {
                    if viewport != nil {
                        #if canImport(UIKit)
                        if let bgImage = store.mappingBackgroundImage {
                            Image(uiImage: bgImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: fitted.width, height: fitted.height)
                                .clipped()
                                .opacity(0.45)
                        }
                        #endif
                        if !store.showsTestPattern {
                            Canvas { context, size in
                                let pitch = max(size.width / 16, 4)
                                var lines = Path()
                                for x in stride(from: pitch, to: size.width, by: pitch) {
                                    lines.move(to: CGPoint(x: x, y: 0))
                                    lines.addLine(to: CGPoint(x: x, y: size.height))
                                }
                                for y in stride(from: pitch, to: size.height, by: pitch) {
                                    lines.move(to: CGPoint(x: 0, y: y))
                                    lines.addLine(to: CGPoint(x: size.width, y: y))
                                }
                                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ApexTheme.Palette.stageWash(0.06)))
                                context.stroke(lines, with: .color(ApexTheme.Palette.stageWash(0.10)), lineWidth: 0.6)
                            }
                        }
                        Rectangle()
                            .stroke(
                                store.preferences.showBorder ? ApexTheme.Palette.stageInk : ApexTheme.Palette.stageWash(0.16),
                                lineWidth: (store.preferences.showBorder ? 2.0 : 1.0) / max(vp.zoom, 1)
                            )
                    }
                }
                .scaleEffect(vp.zoom)
                .position(x: fitted.midX + vp.offset.width, y: fitted.midY + vp.offset.height)
                .allowsHitTesting(false)

                // Interactive vector overlays (Mapping mode only)
                if store.editorMode == .mapping, map.isUsable {
                    editorOverlay(map: map)
                }
            }
            .frame(width: size.width, height: size.height)
            .coordinateSpace(name: Self.canvasSpace)
            .contentShape(Rectangle())
            .onTapGesture { location in
                guard store.editorMode == .mapping, map.isUsable else { return }
                let norm = map.normalized(location)
                setSelectedEdgePoint(nil)
                store.selectWarp(hitTestWarp(at: norm))
                store.selectCorner(nil)
            }
            .gesture(canvasDragGesture(fitted: fitted, map: map), including: .all)
            .simultaneousGesture(magnifyGesture(fitted: fitted), including: viewport != nil ? .all : .subviews)
        }
    }

    // MARK: - Unified Canvas Drag (Body Drag, Single-Edge Stretch/Skew, Stage Pan)

    private func canvasDragGesture(fitted: CGRect, map: StageMapping) -> some Gesture {
        DragGesture(minimumDistance: 5, coordinateSpace: .named(Self.canvasSpace))
            .onChanged { value in
                guard magnifyBaseline == nil, map.isUsable else { return }
                if canvasDragMode == nil {
                    canvasDragMode = resolveCanvasDragMode(startScreen: value.startLocation, map: map)
                }
                guard let mode = canvasDragMode else { return }
                let dx = Double(value.translation.width / map.width)
                let dy = Double(value.translation.height / map.height)

                switch mode {
                case .panStage(let startOffset):
                    guard let viewport, viewport.wrappedValue.zoom > 1.001 else { return }
                    viewport.wrappedValue.offset = StageViewport.clampedOffset(
                        CGSize(width: startOffset.width + value.translation.width, height: startOffset.height + value.translation.height),
                        zoom: viewport.wrappedValue.zoom,
                        fitted: fitted
                    )
                case .moveBody(let warpID, let baselineWarp):
                    store.translateWarp(
                        warpID: warpID,
                        deltaX: dx,
                        deltaY: dy,
                        baselinePoints: baselineWarp.points,
                        bounds: QuadTransformMath.workspaceBounds,
                        baselineWarp: baselineWarp
                    )
                case .moveEdge(let warpID, let side, let baselineWarp):
                    applySideEdgeDrag(warpID: warpID, side: side, dx: dx, dy: dy, baselineWarp: baselineWarp)
                }
            }
            .onEnded { _ in
                let wasGeometry = if case .panStage = canvasDragMode { false } else { canvasDragMode != nil }
                canvasDragMode = nil
                if wasGeometry {
                    store.endInteractiveDrag()
                }
            }
    }

    private func resolveCanvasDragMode(startScreen: CGPoint, map: StageMapping) -> CanvasDragMode? {
        guard store.editorMode == .mapping else { return nil }
        let startNorm = map.normalized(startScreen)

        // 1. If a warp is selected, check if the touch started directly on one of its 4 straight edges (not in AddPoint/Bend mode).
        if let selected = store.selectedWarp, selected.isVisible, selected.points.count == 4,
           selected.kind != .sphere, activeTool != .addPoint, activeTool != .bend {
            if let hitSide = hitTestStraightEdge(screenPoint: startScreen, warp: selected, map: map) {
                store.pushUndoSnapshot()
                return .moveEdge(warpID: selected.warpID, side: hitSide, baselineWarp: selected)
            }
            if WarpMeshBuilder.hitTest(point: startNorm, warp: selected) {
                store.pushUndoSnapshot()
                return .moveBody(warpID: selected.warpID, baselineWarp: selected)
            }
        }

        // 2. If zoomed in and touching empty background, pan the zoomed stage.
        if let viewport, viewport.wrappedValue.zoom > 1.001 {
            if hitTestWarp(at: startNorm) == nil {
                return .panStage(startOffset: viewport.wrappedValue.offset)
            }
        }

        // 3. Touch landed inside another visible shape: select and drag it.
        if let hitID = hitTestWarp(at: startNorm),
           let hitWarp = store.document.warpView(id: hitID) {
            store.selectWarp(hitID)
            setSelectedEdgePoint(nil)
            store.pushUndoSnapshot()
            return .moveBody(warpID: hitID, baselineWarp: hitWarp)
        }

        // 4. Fallback pan when zoomed in.
        if let viewport, viewport.wrappedValue.zoom > 1.001 {
            return .panStage(startOffset: viewport.wrappedValue.offset)
        }
        return nil
    }

    private func hitTestStraightEdge(screenPoint: CGPoint, warp: WarpView, map: StageMapping) -> Int? {
        guard warp.points.count == 4 else { return nil }
        let cornerPts = warp.points.map { map.screen($0) }
        let cornerExclusion: CGFloat = 24
        for pt in cornerPts {
            if hypot(screenPoint.x - pt.x, screenPoint.y - pt.y) < cornerExclusion {
                return nil
            }
        }
        var best: (side: Int, dist: CGFloat)?
        for side in 0..<4 {
            let a = cornerPts[side]
            let b = cornerPts[(side + 1) % 4]
            let dist = screenDistanceToSegment(p: screenPoint, a: a, b: b)
            if dist <= 16 {
                if let cur = best {
                    if dist < cur.dist { best = (side, dist) }
                } else {
                    best = (side, dist)
                }
            }
        }
        return best?.side
    }

    private func screenDistanceToSegment(p: CGPoint, a: CGPoint, b: CGPoint) -> CGFloat {
        let abx = b.x - a.x
        let aby = b.y - a.y
        let len2 = abx * abx + aby * aby
        guard len2 > 1e-4 else { return hypot(p.x - a.x, p.y - a.y) }
        let t = min(max(((p.x - a.x) * abx + (p.y - a.y) * aby) / len2, 0), 1)
        let proj = CGPoint(x: a.x + abx * t, y: a.y + aby * t)
        return hypot(p.x - proj.x, p.y - proj.y)
    }

    private func applySideEdgeDrag(
        warpID: String,
        side: Int,
        dx: Double,
        dy: Double,
        baselineWarp: WarpView
    ) {
        var next = baselineWarp
        let i0 = side % 4
        let i1 = (side + 1) % 4
        let bounds = QuadTransformMath.workspaceBounds
        next.points[i0] = ProjectionGeometry.clamp(
            NormalizedPoint(x: baselineWarp.points[i0].x + dx, y: baselineWarp.points[i0].y + dy),
            to: bounds
        )
        next.points[i1] = ProjectionGeometry.clamp(
            NormalizedPoint(x: baselineWarp.points[i1].x + dx, y: baselineWarp.points[i1].y + dy),
            to: bounds
        )
        var geom = baselineWarp.shapeGeometry
        for idx in geom.edgePoints.indices where geom.edgePoints[idx].side == side {
            let p = geom.edgePoints[idx].position
            geom.edgePoints[idx].position = ProjectionGeometry.clamp(
                NormalizedPoint(x: p.x + dx, y: p.y + dy),
                to: bounds
            )
        }
        next.shapeGeometry = geom
        if QuadTransformMath.isValidWarp(next, in: bounds) {
            store.replaceWarpGeometry(next)
        }
    }

    // MARK: - Stage zoom (editor-local)

    private func magnifyGesture(fitted: CGRect) -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                guard let viewport else { return }
                if magnifyBaseline == nil { magnifyBaseline = viewport.wrappedValue }
                guard let base = magnifyBaseline else { return }
                let range = StageViewport.zoomRange
                let zoom = min(max(base.zoom * value.magnification, range.lowerBound), range.upperBound)
                let anchor = value.startLocation
                let k = zoom / max(base.zoom, 0.001)
                let ax = anchor.x - fitted.midX
                let ay = anchor.y - fitted.midY
                let offset = CGSize(
                    width: ax - (ax - base.offset.width) * k,
                    height: ay - (ay - base.offset.height) * k
                )
                viewport.wrappedValue = StageViewport(
                    zoom: zoom,
                    offset: StageViewport.clampedOffset(offset, zoom: zoom, fitted: fitted)
                )
            }
            .onEnded { _ in magnifyBaseline = nil }
    }

    // MARK: - Overlay

    @ViewBuilder
    private func editorOverlay(map: StageMapping) -> some View {
        ZStack(alignment: .topLeading) {
            if let snapTarget = store.activeSnapTarget {
                snapGuideOverlay(for: snapTarget, map: map)
            }

            // All shapes: Coons-patch checkerboard / grid / fill + crisp borders
            ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { index, warp in
                let isSelected = warp.warpID == store.selectedWarpID
                quadOutline(warp: warp, index: index, isSelected: isSelected, map: map)
            }

            // Active shape interactive handles
            if let selected = store.selectedWarp, selected.isVisible, selected.points.count == 4 {
                if let side = highlightedEdgeSide, (0..<4).contains(side), selected.kind != .sphere {
                    highlightedEdgeOverlay(for: selected, side: side, map: map)
                }

                transformGrips(for: selected, map: map)

                // Circle `Edges` mode vs standard 4-corner pins
                if selected.kind == .sphere && selected.shapeGeometry.circleEdgesMode {
                    ForEach(0..<4, id: \.self) { side in
                        circleEdgeHandle(warp: selected, side: side, map: map)
                    }
                } else {
                    ForEach(0..<4, id: \.self) { cornerIndex in
                        cornerHandle(
                            warpID: selected.warpID,
                            cornerIndex: cornerIndex,
                            point: selected.points[cornerIndex],
                            map: map
                        )
                    }
                }

                // Segment midpoint `[+]` insertion buttons in Add Point or Bend modes
                if selected.kind != .sphere && (activeTool == .addPoint || activeTool == .bend) {
                    segmentInsertionHandles(for: selected, map: map)
                }

                // Added / Bend rounded-square control points (always visible on selected shape)
                if selected.kind != .sphere {
                    edgeControlPointHandles(for: selected, map: map)
                }
            }
        }
    }

    private func quadOutline(
        warp: WarpView,
        index: Int,
        isSelected: Bool,
        map: StageMapping
    ) -> some View {
        let style = store.preferences.deviceMappingStyle
        let primaryColor = Color(studioHex: ApexTheme.mappingHex(style.primaryColorHex))
        let secondaryColor = Color(studioHex: ApexTheme.mappingHex(style.secondaryColorHex))
        let borderColor = Color(studioHex: style.borderColorHex)
        let contourPts = WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 16).map { map.screen($0) }
        let cornerPts = warp.points.map { map.screen($0) }

        let shapePath = Path { path in
            if warp.kind == .sphere, let bb = warp.boundingBox {
                let tl = map.screen(NormalizedPoint(x: bb.minX, y: bb.minY))
                let br = map.screen(NormalizedPoint(x: bb.maxX, y: bb.maxY))
                path.addEllipse(in: CGRect(x: min(tl.x, br.x), y: min(tl.y, br.y), width: abs(br.x - tl.x), height: abs(br.y - tl.y)))
            } else {
                guard let first = contourPts.first else { return }
                path.move(to: first)
                for pt in contourPts.dropFirst() {
                    path.addLine(to: pt)
                }
                path.closeSubpath()
            }
        }

        let quadFramePath = Path { path in
            guard let first = cornerPts.first else { return }
            path.move(to: first)
            for pt in cornerPts.dropFirst() { path.addLine(to: pt) }
            path.closeSubpath()
        }

        return ZStack(alignment: .topLeading) {
            if warp.isVisible && warp.points.count == 4 {
                Canvas { ctx, _ in
                    ctx.clip(to: shapePath)
                    let n = max(2, style.checkerboardSections)
                    let geom = warp.shapeGeometry

                    switch style.pattern {
                    case .fill:
                        ctx.fill(shapePath, with: .color(primaryColor.opacity(style.opacity * 0.88)))

                    case .grid:
                        ctx.fill(shapePath, with: .color(primaryColor.opacity(style.opacity * 0.65)))
                        var grid = Path()
                        let samples = max(n * 2, 16)
                        for i in 1..<n {
                            let frac = Double(i) / Double(n)
                            for s in 0...samples {
                                let t = Double(s) / Double(samples)
                                let pV = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: frac, v: t, corners: warp.points, geometry: geom))
                                if s == 0 { grid.move(to: pV) } else { grid.addLine(to: pV) }
                            }
                            for s in 0...samples {
                                let t = Double(s) / Double(samples)
                                let pH = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: t, v: frac, corners: warp.points, geometry: geom))
                                if s == 0 { grid.move(to: pH) } else { grid.addLine(to: pH) }
                            }
                        }
                        ctx.stroke(grid, with: .color(secondaryColor.opacity(style.opacity)), lineWidth: 1.0)

                    case .checkerboard:
                        // Perspective & Coons-patch curved checkerboard cells matching Lazy Lighting
                        let sub = geom.hasCustomContour ? 2 : 1
                        let total = n * sub
                        for r in 0..<total {
                            let v0 = Double(r) / Double(total)
                            let v1 = Double(r + 1) / Double(total)
                            let checkR = r / sub
                            for c in 0..<total {
                                let u0 = Double(c) / Double(total)
                                let u1 = Double(c + 1) / Double(total)
                                let checkC = c / sub
                                let p00 = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: u0, v: v0, corners: warp.points, geometry: geom))
                                let p10 = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: u1, v: v0, corners: warp.points, geometry: geom))
                                let p11 = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: u1, v: v1, corners: warp.points, geometry: geom))
                                let p01 = map.screen(WarpMeshBuilder.evaluateCoonsPatch(u: u0, v: v1, corners: warp.points, geometry: geom))
                                var cell = Path()
                                cell.move(to: p00)
                                cell.addLine(to: p10)
                                cell.addLine(to: p11)
                                cell.addLine(to: p01)
                                cell.closeSubpath()
                                let fillColor = (checkR + checkC).isMultiple(of: 2) ? primaryColor : secondaryColor
                                ctx.fill(cell, with: .color(fillColor.opacity(style.opacity * 0.90)))
                            }
                        }
                    }
                }
                .allowsHitTesting(false)
            }

            shapePath
                .stroke(
                    borderColor.opacity(isSelected ? 1.0 : 0.45),
                    style: StrokeStyle(
                        lineWidth: isSelected ? 1.8 : 1.0,
                        dash: warp.isVisible ? [] : [5, 5]
                    )
                )
                .allowsHitTesting(false)

            // For circles not in Edges mode, show the 4-corner bounding frame when selected
            if isSelected && warp.kind == .sphere && !warp.shapeGeometry.circleEdgesMode {
                quadFramePath
                    .stroke(borderColor.opacity(0.85), lineWidth: 1.3)
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Zero-Jump Corner Pins

    private func cornerHandle(
        warpID: String,
        cornerIndex: Int,
        point: NormalizedPoint,
        map: StageMapping
    ) -> some View {
        let pos = map.screen(point)
        let isHighlighted = highlightedCorner == cornerIndex
        let style = store.preferences.deviceMappingStyle
        let pinDiameter = CGFloat(style.pinSize)
        let borderColor = Color(studioHex: style.borderColorHex)
        let isSnappedToPeer = store.document.mapping.warpViews.contains { other in
            other.warpID != warpID && other.points.contains { $0.distance(to: point) < 0.008 }
        }
        let zoomScale = Double(max(currentViewport.zoom, 1))
        let snapThreshold = 0.018 / zoomScale

        return ZStack {
            Circle()
                .stroke(isHighlighted ? ApexTheme.Palette.activeTab : borderColor, lineWidth: isHighlighted ? 3.0 : 2.0)
                .background(Circle().fill(ApexTheme.Palette.shade(0.08)))
                .frame(width: pinDiameter, height: pinDiameter)
                .shadow(color: ApexTheme.Palette.shade(0.7), radius: 2)
            if isSnappedToPeer {
                Circle()
                    .fill(ApexTheme.Palette.action)
                    .frame(width: min(pinDiameter * 0.48, 18), height: min(pinDiameter * 0.48, 18))
            }
        }
        .frame(width: max(44, pinDiameter + 8), height: max(44, pinDiameter + 8))
        .contentShape(Circle())
        .position(pos)
        .accessibilityLabel("Quad corner \(cornerLabels[cornerIndex])")
        .accessibilityAddTraits(isHighlighted ? .isSelected : [])
        .onTapGesture {
            setSelectedEdgePoint(nil)
            store.selectWarp(warpID)
            store.selectCorner(cornerIndex)
        }
        .highPriorityGesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .named(Self.canvasSpace))
                .onChanged { value in
                    if cornerDragBaseline == nil || cornerDragBaseline?.warpID != warpID || cornerDragBaseline?.index != cornerIndex {
                        setSelectedEdgePoint(nil)
                        store.pushUndoSnapshot()
                        let startPt = store.document.warpView(id: warpID)?.points[cornerIndex] ?? point
                        cornerDragBaseline = (warpID, cornerIndex, startPt)
                    }
                    guard let base = cornerDragBaseline, map.isUsable else { return }
                    let nextPt = NormalizedPoint(
                        x: base.startPoint.x + Double(value.translation.width / map.width),
                        y: base.startPoint.y + Double(value.translation.height / map.height)
                    )
                    store.updateCorner(
                        warpID: warpID,
                        cornerIndex: cornerIndex,
                        rawPoint: nextPt,
                        threshold: snapThreshold,
                        clampToCanvas: false
                    )
                }
                .onEnded { _ in
                    cornerDragBaseline = nil
                    store.endInteractiveDrag()
                }
        )
    }

    // MARK: - Circle `Edges` Mode Handles (N / E / S / W)

    private func circleEdgeHandle(warp: WarpView, side: Int, map: StageMapping) -> some View {
        let p0 = warp.points[side % 4]
        let p1 = warp.points[(side + 1) % 4]
        let mid = NormalizedPoint(x: (p0.x + p1.x) * 0.5, y: (p0.y + p1.y) * 0.5)
        let isHighlighted = highlightedCorner == side
        let style = store.preferences.deviceMappingStyle
        let pinDiameter = CGFloat(style.pinSize)
        let borderColor = Color(studioHex: style.borderColorHex)

        return Circle()
            .stroke(isHighlighted ? ApexTheme.Palette.activeTab : borderColor, lineWidth: isHighlighted ? 3.0 : 2.0)
            .background(Circle().fill(ApexTheme.Palette.shade(0.08)))
            .frame(width: pinDiameter, height: pinDiameter)
            .shadow(color: ApexTheme.Palette.shade(0.7), radius: 2)
            .frame(width: max(44, pinDiameter + 8), height: max(44, pinDiameter + 8))
            .contentShape(Circle())
            .position(map.screen(mid))
            .accessibilityLabel("Circle \(circleEdgeLabels[side]) edge")
            .accessibilityAddTraits(isHighlighted ? .isSelected : [])
            .onTapGesture {
                setSelectedEdgePoint(nil)
                store.selectWarp(warp.warpID)
                store.selectCorner(side)
            }
            .highPriorityGesture(
                DragGesture(minimumDistance: 2, coordinateSpace: .named(Self.canvasSpace))
                    .onChanged { value in
                        if circleEdgeDragBaseline == nil || circleEdgeDragBaseline?.warpID != warp.warpID || circleEdgeDragBaseline?.side != side {
                            store.selectCorner(side)
                            store.pushUndoSnapshot()
                            circleEdgeDragBaseline = (warp.warpID, side, warp)
                        }
                        guard let base = circleEdgeDragBaseline, map.isUsable else { return }
                        let dx = Double(value.translation.width / map.width)
                        let dy = Double(value.translation.height / map.height)
                        applySideEdgeDrag(warpID: warp.warpID, side: side, dx: dx, dy: dy, baselineWarp: base.baselineWarp)
                    }
                    .onEnded { _ in
                        circleEdgeDragBaseline = nil
                        store.endInteractiveDrag()
                    }
            )
    }

    // MARK: - Segment `[+]` Insertion Buttons (`Add Point` & `Bend`)

    @ViewBuilder
    private func segmentInsertionHandles(for warp: WarpView, map: StageMapping) -> some View {
        let midpoints = WarpMeshBuilder.segmentMidpoints(for: warp)
        ForEach(midpoints) { seg in
            // In Bend mode, show `+` on straight segments (curved segments already have their rounded-square handle)
            if activeTool == .addPoint || !seg.isCurvedSegment {
                Button {
                    let initialCurve = activeTool == .bend ? 0.65 : 0.0
                    if let newID = store.addEdgeControlPoint(
                        warpID: warp.warpID,
                        side: seg.side,
                        insertIndex: seg.insertIndex,
                        position: seg.position,
                        initialCurve: initialCurve
                    ) {
                        setSelectedEdgePoint(newID)
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.onAction)
                        .frame(width: 28, height: 28)
                        .background(
                            ApexTheme.Palette.action.opacity(0.65),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(ApexTheme.Palette.stageWash(0.72), lineWidth: 1.4)
                        }
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(map.screen(seg.position))
                .accessibilityLabel(activeTool == .bend ? "Add bend point on edge \(seg.side + 1)" : "Add point on edge \(seg.side + 1)")
            }
        }
    }

    // MARK: - Added / Bend Rounded-Square Control Points & Bezier Tangent Handles

    @ViewBuilder
    private func edgeControlPointHandles(for warp: WarpView, map: StageMapping) -> some View {
        let edgePoints = warp.shapeGeometry.edgePoints
        let style = store.preferences.deviceMappingStyle
        let pinSide = CGFloat(min(max(style.pinSize * 0.92, 28), 42))
        let zoomScale = Double(max(currentViewport.zoom, 1))
        let snapThreshold = 0.018 / zoomScale

        ForEach(edgePoints) { ep in
            let isSelected = activeEdgePointID == ep.id
            let pos = map.screen(ep.position)
            let neighbors = WarpMeshBuilder.neighbors(for: ep.id, in: warp)

            // 1. Cubic Bezier tangent connector line + 2 white circular handles when selected in Bend mode (or curved + selected)
            if isSelected, (activeTool == .bend || ep.isCurved), let n = neighbors {
                let handles = ep.resolvedHandles(prev: n.prev, next: n.next)
                let inPos = map.screen(handles.inHandle)
                let outPos = map.screen(handles.outHandle)

                Path { path in
                    path.move(to: inPos)
                    path.addLine(to: pos)
                    path.addLine(to: outPos)
                }
                .stroke(ApexTheme.Palette.action, lineWidth: 2.2)
                .allowsHitTesting(false)

                bezierTangentHandle(
                    warpID: warp.warpID,
                    pointID: ep.id,
                    isOut: false,
                    handlePoint: handles.inHandle,
                    screenPos: inPos,
                    map: map
                )
                bezierTangentHandle(
                    warpID: warp.warpID,
                    pointID: ep.id,
                    isOut: true,
                    handlePoint: handles.outHandle,
                    screenPos: outPos,
                    map: map
                )
            }

            // 2. Floating red trash badge directly above the selected added/bend point (matching Lazy Lighting)
            if isSelected {
                Button {
                    setSelectedEdgePoint(nil)
                    store.deleteEdgeControlPoint(warpID: warp.warpID, pointID: ep.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.destructive)
                        .frame(width: 32, height: 32)
                        .background(Color(white: 0.16).opacity(0.94), in: Circle())
                        .overlay(Circle().stroke(ApexTheme.Palette.stageWash(0.14), lineWidth: 1))
                        .shadow(color: ApexTheme.Palette.shade(0.55), radius: 3, y: 2)
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .position(CGPoint(x: pos.x, y: max(26, pos.y - pinSide * 0.5 - 26)))
                .accessibilityLabel("Delete control point")
            }

            // 3. Rounded-square control point itself (white ring when idle, indigo filled with white border when selected)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isSelected ? ApexTheme.Palette.action : ApexTheme.Palette.shade(0.12))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(ApexTheme.Palette.stageInk, lineWidth: 2.0)
                }
                .frame(width: pinSide, height: pinSide)
                .shadow(color: ApexTheme.Palette.shade(0.65), radius: 2)
                .frame(width: max(44, pinSide + 8), height: max(44, pinSide + 8))
                .contentShape(Rectangle())
                .position(pos)
                .accessibilityLabel(ep.isCurved ? "Bend control point" : "Added edge point")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .onTapGesture {
                    setSelectedEdgePoint(isSelected ? nil : ep.id)
                }
                .highPriorityGesture(
                    DragGesture(minimumDistance: 2, coordinateSpace: .named(Self.canvasSpace))
                        .onChanged { value in
                            if edgePointDragBaseline == nil || edgePointDragBaseline?.pointID != ep.id {
                                setSelectedEdgePoint(ep.id)
                                store.pushUndoSnapshot()
                                edgePointDragBaseline = (warp.warpID, ep.id, ep.position)
                            }
                            guard let base = edgePointDragBaseline, map.isUsable else { return }
                            let nextPos = NormalizedPoint(
                                x: base.startPoint.x + Double(value.translation.width / map.width),
                                y: base.startPoint.y + Double(value.translation.height / map.height)
                            )
                            store.updateEdgeControlPoint(
                                warpID: warp.warpID,
                                pointID: ep.id,
                                rawPosition: nextPos,
                                threshold: snapThreshold
                            )
                        }
                        .onEnded { _ in
                            edgePointDragBaseline = nil
                            store.endInteractiveDrag()
                        }
                )
        }
    }

    private func bezierTangentHandle(
        warpID: String,
        pointID: String,
        isOut: Bool,
        handlePoint: NormalizedPoint,
        screenPos: CGPoint,
        map: StageMapping
    ) -> some View {
        Circle()
            .fill(ApexTheme.Palette.stageInk)
            .overlay(Circle().stroke(ApexTheme.Palette.action, lineWidth: 2.5))
            .frame(width: 28, height: 28)
            .shadow(color: ApexTheme.Palette.shade(0.55), radius: 2)
            .frame(width: 44, height: 44)
            .contentShape(Circle())
            .position(screenPos)
            .accessibilityLabel(isOut ? "Outgoing curve handle" : "Incoming curve handle")
            .highPriorityGesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .named(Self.canvasSpace))
                    .onChanged { value in
                        if tangentDragBaseline == nil || tangentDragBaseline?.pointID != pointID || tangentDragBaseline?.isOut != isOut {
                            store.pushUndoSnapshot()
                            tangentDragBaseline = (warpID, pointID, isOut, handlePoint)
                        }
                        guard let base = tangentDragBaseline, map.isUsable else { return }
                        let nextHandle = NormalizedPoint(
                            x: base.startHandle.x + Double(value.translation.width / map.width),
                            y: base.startHandle.y + Double(value.translation.height / map.height)
                        )
                        store.updateEdgeControlPointHandle(
                            warpID: warpID,
                            pointID: pointID,
                            isOutHandle: isOut,
                            handlePosition: nextHandle,
                            mirrorOpposite: true
                        )
                    }
                    .onEnded { _ in
                        tangentDragBaseline = nil
                        store.endInteractiveDrag()
                    }
            )
    }

    // MARK: - Unrestricted Rotation and Scale Grips

    @ViewBuilder
    private func transformGrips(for warp: WarpView, map: StageMapping) -> some View {
        let contourPts = WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 8).map { map.screen($0) }
        let xs = contourPts.map(\.x)
        let ys = contourPts.map(\.y)
        let maxX = xs.max() ?? map.origin.x + map.width * 0.5
        let minY = ys.min() ?? map.origin.y + map.height * 0.25
        let maxY = ys.max() ?? map.origin.y + map.height * 0.75

        let allCtrl = WarpMeshBuilder.allControlPoints(of: warp)
        let center = QuadTransformMath.centroid(allCtrl)
        let centerScreen = map.screen(center)
        let x = min(max(maxX + 26, 26), map.origin.x + map.width + 44)
        let rotatePos = CGPoint(x: x, y: max(26, minY - 14))
        let scalePos = CGPoint(x: x, y: maxY + 18)

        ZStack(alignment: .topLeading) {
            grip(systemImage: "arrow.clockwise", position: rotatePos)
                .highPriorityGesture(rotateGesture(warp: warp, center: center, centerScreen: centerScreen, map: map))
                .accessibilityLabel("Rotate quad")
                .accessibilityHint("Swipe up or down to rotate by 5 degrees")
                .accessibilityAdjustableAction { direction in
                    let step = Double.pi / 36
                    accessibilityTransform(warp: warp, map: map) { w, c in
                        QuadTransformMath.rotatedWarp(
                            w, about: c, radians: direction == .increment ? step : -step,
                            aspect: map.aspect, in: QuadTransformMath.workspaceBounds
                        )
                    }
                }

            grip(systemImage: "arrow.up.left.and.arrow.down.right", position: scalePos)
                .highPriorityGesture(scaleGesture(warp: warp, center: center, centerScreen: centerScreen, map: map))
                .accessibilityLabel("Scale quad")
                .accessibilityHint("Swipe up or down to scale by 5 percent")
                .accessibilityAdjustableAction { direction in
                    accessibilityTransform(warp: warp, map: map) { w, c in
                        QuadTransformMath.scaledWarp(
                            w, about: c, factor: direction == .increment ? 1.05 : 1 / 1.05,
                            aspect: map.aspect, in: QuadTransformMath.workspaceBounds
                        )
                    }
                }
        }
    }

    private func grip(systemImage: String, position: CGPoint) -> some View {
        ZStack {
            Circle()
                .fill(ApexTheme.Palette.action)
                .frame(width: 33, height: 33)
                .shadow(color: ApexTheme.Palette.shade(0.6), radius: 2)
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.onAction)
        }
        .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
        .contentShape(Circle())
        .position(position)
    }

    private func beginGrip(warp: WarpView, center: NormalizedPoint, centerScreen: CGPoint, start: CGPoint) -> GripBaseline {
        if let gripBaseline, gripBaseline.warpID == warp.warpID { return gripBaseline }
        let dx = Double(start.x - centerScreen.x)
        let dy = Double(start.y - centerScreen.y)
        let baseline = GripBaseline(
            warpID: warp.warpID,
            warp: warp,
            center: center,
            centerScreen: centerScreen,
            startAngle: atan2(dy, dx),
            startDistance: max((dx * dx + dy * dy).squareRoot(), 1),
            didPushUndo: false
        )
        gripBaseline = baseline
        return baseline
    }

    private func applyGrip(_ next: WarpView?) {
        guard var baseline = gripBaseline, let next,
              store.selectedWarp != next else { return }
        if !baseline.didPushUndo {
            store.pushUndoSnapshot()
            baseline.didPushUndo = true
            gripBaseline = baseline
        }
        store.replaceWarpGeometry(next)
    }

    private func rotateGesture(warp: WarpView, center: NormalizedPoint, centerScreen: CGPoint, map: StageMapping) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.canvasSpace))
            .onChanged { value in
                let base = beginGrip(warp: warp, center: center, centerScreen: centerScreen, start: value.startLocation)
                let angle = atan2(
                    Double(value.location.y - base.centerScreen.y),
                    Double(value.location.x - base.centerScreen.x)
                )
                applyGrip(QuadTransformMath.rotatedWarp(
                    base.warp, about: base.center, radians: angle - base.startAngle,
                    aspect: map.aspect, in: QuadTransformMath.workspaceBounds
                ))
            }
            .onEnded { _ in
                gripBaseline = nil
                store.endInteractiveDrag()
            }
    }

    private func scaleGesture(warp: WarpView, center: NormalizedPoint, centerScreen: CGPoint, map: StageMapping) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.canvasSpace))
            .onChanged { value in
                let base = beginGrip(warp: warp, center: center, centerScreen: centerScreen, start: value.startLocation)
                let dx = Double(value.location.x - base.centerScreen.x)
                let dy = Double(value.location.y - base.centerScreen.y)
                let factor = (dx * dx + dy * dy).squareRoot() / base.startDistance
                applyGrip(QuadTransformMath.scaledWarp(
                    base.warp, about: base.center, factor: factor,
                    aspect: map.aspect, in: QuadTransformMath.workspaceBounds
                ))
            }
            .onEnded { _ in
                gripBaseline = nil
                store.endInteractiveDrag()
            }
    }

    private func accessibilityTransform(
        warp: WarpView,
        map: StageMapping,
        transform: (WarpView, NormalizedPoint) -> WarpView?
    ) {
        guard let current = store.document.warpView(id: warp.warpID),
              let next = transform(current, QuadTransformMath.centroid(WarpMeshBuilder.allControlPoints(of: current))),
              next != current else { return }
        store.pushUndoSnapshot()
        store.replaceWarpGeometry(next)
    }

    // MARK: - Snap guides

    @ViewBuilder
    private func snapGuideOverlay(for target: SnapTarget, map: StageMapping) -> some View {
        let snap = ApexTheme.Palette.snap
        let top = map.origin.y
        let bottom = map.origin.y + map.height
        let left = map.origin.x
        let right = map.origin.x + map.width
        switch target {
        case .corner(_, _, let pt):
            Circle()
                .stroke(snap, lineWidth: 2)
                .frame(width: 28, height: 28)
                .position(map.screen(pt))
                .allowsHitTesting(false)
        case .guideX(let gx):
            Path { path in
                let x = map.origin.x + CGFloat(gx) * map.width
                path.move(to: CGPoint(x: x, y: top))
                path.addLine(to: CGPoint(x: x, y: bottom))
            }
            .stroke(snap.opacity(0.8), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .allowsHitTesting(false)
        case .guideY(let gy):
            Path { path in
                let y = map.origin.y + CGFloat(gy) * map.height
                path.move(to: CGPoint(x: left, y: y))
                path.addLine(to: CGPoint(x: right, y: y))
            }
            .stroke(snap.opacity(0.8), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .allowsHitTesting(false)
        case .guideXY(let gx, let gy):
            Path { path in
                let x = map.origin.x + CGFloat(gx) * map.width
                let y = map.origin.y + CGFloat(gy) * map.height
                path.move(to: CGPoint(x: x, y: top))
                path.addLine(to: CGPoint(x: x, y: bottom))
                path.move(to: CGPoint(x: left, y: y))
                path.addLine(to: CGPoint(x: right, y: y))
            }
            .stroke(snap.opacity(0.85), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .allowsHitTesting(false)
        }
    }

    private func highlightedEdgeOverlay(for warp: WarpView, side: Int, map: StageMapping) -> some View {
        let geom = warp.shapeGeometry
        let samples = 24
        return Path { path in
            for i in 0...samples {
                let t = Double(i) / Double(samples)
                let (u, v): (Double, Double) = switch side {
                case 0: (t, 0.0)
                case 1: (1.0, t)
                case 2: (1.0 - t, 1.0)
                default: (0.0, 1.0 - t)
                }
                let pt = map.screen(
                    WarpMeshBuilder.evaluateCoonsPatch(u: u, v: v, corners: warp.points, geometry: geom)
                )
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
        }
        .stroke(FocusTheme.Palette.cyan, style: StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round))
        .shadow(color: FocusTheme.Palette.cyan.opacity(0.6), radius: 4)
        .allowsHitTesting(false)
    }

    private func hitTestWarp(at point: NormalizedPoint) -> String? {
        for warp in store.document.mapping.warpViews.reversed() where warp.isVisible {
            if WarpMeshBuilder.hitTest(point: point, warp: warp) {
                return warp.warpID
            }
        }
        return nil
    }
}

/// Applies view-computed geometry through existing store calls only.
@MainActor
enum QuadEdit {
    static func setPoints(_ points: [NormalizedPoint], warpID: String, store: ProjectStore) {
        store.translateWarp(warpID: warpID, deltaX: 0, deltaY: 0, baselinePoints: points)
    }
}
