import SwiftUI
import ApexCore
import ApexRender

/// Interactive touch quad-corner editor overlaid on the live Metal preview canvas.
///
/// Two presentations:
/// - `MappingCanvasView(store:)` sizes itself to the canvas aspect (as before) with an identity stage.
/// - `MappingCanvasView(store:viewport:)` fills its container, fits the canvas inside it and applies the
///   editor-local zoom/pan in `viewport`. Overlays are drawn in unscaled container space and every touch is
///   mapped back through `StageMapping`, so corner drags stay exact under zoom while handles keep their
///   on-screen size. The viewport never touches the document or the projector output.
struct MappingCanvasView: View {
    @ObservedObject var store: ProjectStore
    private let viewport: Binding<StageViewport>?
    /// Corner index emphasised by the precision pad, if open.
    private let highlightedCorner: Int?

    @State private var activeDragBaseline: [NormalizedPoint]?
    @State private var isCornerDragging: Bool = false
    @State private var gripBaseline: GripBaseline?
    @State private var panBaseline: CGSize?
    @State private var magnifyBaseline: StageViewport?

    /// Named canvas space so drag locations are measured from the canvas origin, not from the
    /// handle view's own centre (a local-space drag jumps by half a handle on first touch).
    private static let canvasSpace = "mappingCanvas"

    private let cornerLabels = ["TL", "TR", "BR", "BL"]

    init(store: ProjectStore, viewport: Binding<StageViewport>? = nil, highlightedCorner: Int? = nil) {
        self.store = store
        self.viewport = viewport
        self.highlightedCorner = highlightedCorner
    }

    private struct GripBaseline {
        let warpID: String
        let points: [NormalizedPoint]
        let center: NormalizedPoint
        let centerScreen: CGPoint
        let startAngle: Double
        let startDistance: Double
        var didPushUndo: Bool
    }

    var body: some View {
        if viewport == nil {
            canvas
                .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )
        } else {
            canvas
        }
    }

    private var currentViewport: StageViewport { viewport?.wrappedValue ?? .identity }

    private func fittedRect(in size: CGSize) -> CGRect {
        guard viewport != nil else { return CGRect(origin: .zero, size: size) }
        let inset = min(size.width * 0.1, 54)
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
                // Live Metal homography renderer, scaled as a whole by the editor-local viewport.
                ApexMetalView(
                    document: store.presentationDocument,
                    selectedWarpID: nil,
                    mode: .editor,
                    videoPool: store.videoPool,
                    showsTestPattern: store.showsTestPattern,
                    renderClock: store.renderClock,
                    syncVideoPool: false
                )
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
                                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white.opacity(0.06)))
                                context.stroke(lines, with: .color(.white.opacity(0.10)), lineWidth: 0.6)
                            }
                        }
                        Rectangle()
                            .stroke(
                                store.preferences.showBorder ? Color.white : Color.white.opacity(0.16),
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
                store.selectWarp(hitTestWarp(at: norm))
            }
            .gesture(panGesture(fitted: fitted), including: viewport != nil ? .all : .subviews)
            .simultaneousGesture(magnifyGesture(fitted: fitted), including: viewport != nil ? .all : .subviews)
        }
    }

    // MARK: - Stage zoom / pan (editor-local)

    private func panGesture(fitted: CGRect) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named(Self.canvasSpace))
            .onChanged { value in
                guard let viewport, magnifyBaseline == nil, viewport.wrappedValue.zoom > 1.001 else { return }
                if panBaseline == nil { panBaseline = viewport.wrappedValue.offset }
                guard let base = panBaseline else { return }
                viewport.wrappedValue.offset = StageViewport.clampedOffset(
                    CGSize(width: base.width + value.translation.width, height: base.height + value.translation.height),
                    zoom: viewport.wrappedValue.zoom,
                    fitted: fitted
                )
            }
            .onEnded { _ in panBaseline = nil }
    }

    private func magnifyGesture(fitted: CGRect) -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                guard let viewport else { return }
                if magnifyBaseline == nil { magnifyBaseline = viewport.wrappedValue }
                guard let base = magnifyBaseline else { return }
                let range = StageViewport.zoomRange
                let zoom = min(max(base.zoom * value.magnification, range.lowerBound), range.upperBound)
                // Keep the stage point under the pinch start fixed while zooming.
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
            // Subtle canvas snap center guides when dragging
            if let snapTarget = store.activeSnapTarget {
                snapGuideOverlay(for: snapTarget, map: map)
            }

            // Quad outlines and draggable bodies
            ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { index, warp in
                let isSelected = warp.warpID == store.selectedWarpID
                quadOutline(warp: warp, index: index, isSelected: isSelected, map: map)
            }

            // Selection: rotation/scale grips plus draggable corner rings (44pt touch target)
            if let selected = store.selectedWarp, selected.isVisible, selected.points.count == 4 {
                transformGrips(for: selected, map: map)
                ForEach(0..<4, id: \.self) { cornerIndex in
                    cornerHandle(
                        warpID: selected.warpID,
                        cornerIndex: cornerIndex,
                        point: selected.points[cornerIndex],
                        map: map
                    )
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
        let pts = warp.points.map { map.screen($0) }
        let style = store.preferences.deviceMappingStyle
        let primaryColor = Color(studioHex: style.primaryColorHex)
        let secondaryColor = Color(studioHex: style.secondaryColorHex)
        let borderColor = Color(studioHex: style.borderColorHex)

        let shapePath = Path { path in
            if warp.kind == .sphere, let bb = warp.boundingBox {
                let tl = map.screen(NormalizedPoint(x: bb.minX, y: bb.minY))
                let br = map.screen(NormalizedPoint(x: bb.maxX, y: bb.maxY))
                path.addEllipse(in: CGRect(x: min(tl.x, br.x), y: min(tl.y, br.y), width: abs(br.x - tl.x), height: abs(br.y - tl.y)))
            } else {
                guard let first = pts.first else { return }
                path.move(to: first)
                for pt in pts.dropFirst() {
                    path.addLine(to: pt)
                }
                path.closeSubpath()
            }
        }

        let quadFramePath = Path { path in
            guard let first = pts.first else { return }
            path.move(to: first)
            for pt in pts.dropFirst() { path.addLine(to: pt) }
            path.closeSubpath()
        }

        return ZStack(alignment: .topLeading) {
            // Lazy Lighting indigo checkerboard / grid / solid fill inside each mapped surface
            if warp.isVisible {
                Canvas { ctx, _ in
                    ctx.clip(to: shapePath)
                    let bounds = shapePath.boundingRect
                    guard bounds.width > 1, bounds.height > 1 else { return }
                    let n = max(2, style.checkerboardSections)
                    switch style.pattern {
                    case .fill:
                        ctx.fill(Path(bounds), with: .color(primaryColor.opacity(style.opacity * 0.85)))
                    case .grid:
                        ctx.fill(Path(bounds), with: .color(primaryColor.opacity(style.opacity * 0.65)))
                        let dx = bounds.width / CGFloat(n)
                        let dy = bounds.height / CGFloat(n)
                        var grid = Path()
                        for i in 1..<n {
                            let gx = bounds.minX + CGFloat(i) * dx
                            let gy = bounds.minY + CGFloat(i) * dy
                            grid.move(to: CGPoint(x: gx, y: bounds.minY))
                            grid.addLine(to: CGPoint(x: gx, y: bounds.maxY))
                            grid.move(to: CGPoint(x: bounds.minX, y: gy))
                            grid.addLine(to: CGPoint(x: bounds.maxX, y: gy))
                        }
                        ctx.stroke(grid, with: .color(secondaryColor.opacity(style.opacity)), lineWidth: 0.9)
                    case .checkerboard:
                        let cellW = bounds.width / CGFloat(n)
                        let cellH = bounds.height / CGFloat(n)
                        for r in 0..<n {
                            for c in 0..<n {
                                let cell = CGRect(
                                    x: bounds.minX + CGFloat(c) * cellW,
                                    y: bounds.minY + CGFloat(r) * cellH,
                                    width: cellW + 0.5,
                                    height: cellH + 0.5
                                )
                                let fillColor = (r + c).isMultiple(of: 2) ? primaryColor : secondaryColor
                                ctx.fill(Path(cell), with: .color(fillColor.opacity(style.opacity * 0.88)))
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

            // For circles, also show the 4-corner bounding frame when selected (matches Lazy Lighting)
            if isSelected && warp.kind == .sphere {
                quadFramePath
                    .stroke(borderColor.opacity(0.9), lineWidth: 1.4)
                    .allowsHitTesting(false)
            }

            // The drag target stays transparent so it never obscures the projected image.
            if let center = warp.centroid, warp.isVisible {
                Color.clear
                    .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
                    .contentShape(Rectangle())
                    .position(map.screen(center))
                    .gesture(
                        DragGesture(minimumDistance: 4, coordinateSpace: .named(Self.canvasSpace))
                            .onChanged { value in
                                if activeDragBaseline == nil {
                                    store.selectWarp(warp.warpID)
                                    store.pushUndoSnapshot()
                                    activeDragBaseline = warp.points
                                }
                                guard let baseline = activeDragBaseline, map.isUsable else { return }
                                store.translateWarp(
                                    warpID: warp.warpID,
                                    deltaX: Double(value.translation.width / map.width),
                                    deltaY: Double(value.translation.height / map.height),
                                    baselinePoints: baseline
                                )
                            }
                            .onEnded { _ in
                                activeDragBaseline = nil
                                store.endInteractiveDrag()
                            }
                    )
                    .accessibilityElement()
                    .accessibilityLabel("Move quad \(index + 1)")
            }
        }
    }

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
        return ZStack {
            Circle()
                .stroke(isHighlighted ? ApexTheme.Palette.activeTab : borderColor, lineWidth: 2.0)
                .background(Circle().fill(.black.opacity(0.08)))
                .frame(width: pinDiameter, height: pinDiameter)
                .shadow(color: .black.opacity(0.7), radius: 2)
            if isSnappedToPeer {
                Circle()
                    .fill(ApexTheme.Palette.action)
                    .frame(width: min(pinDiameter * 0.45, 16), height: min(pinDiameter * 0.45, 16))
            }
        }
        .frame(width: max(44, pinDiameter + 8), height: max(44, pinDiameter + 8))
        .contentShape(Circle())
        .position(pos)
        .accessibilityLabel("Quad corner \(cornerLabels[cornerIndex])")
        .gesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .named(Self.canvasSpace))
                .onChanged { value in
                    if !isCornerDragging {
                        isCornerDragging = true
                        store.pushUndoSnapshot()
                    }
                    guard map.isUsable else { return }
                    store.updateCorner(warpID: warpID, cornerIndex: cornerIndex, rawPoint: map.normalized(value.location))
                }
                .onEnded { _ in
                    isCornerDragging = false
                    store.endInteractiveDrag()
                }
        )
    }

    // MARK: - Rotation and scale grips

    @ViewBuilder
    private func transformGrips(for warp: WarpView, map: StageMapping) -> some View {
        let screen = warp.points.map { map.screen($0) }
        let center = QuadTransformMath.centroid(warp.points)
        let centerScreen = map.screen(center)
        let extent = max(22, map.origin.x + map.width - 4)
        let x = min(extent, max(screen[1].x, screen[2].x) + 30)
        let rotatePos = CGPoint(x: x, y: max(22, screen[1].y - 38))
        let scalePos = CGPoint(x: x, y: screen[2].y + 38)

        ZStack(alignment: .topLeading) {
            grip(systemImage: "arrow.clockwise", position: rotatePos)
                .gesture(rotateGesture(warp: warp, center: center, centerScreen: centerScreen, map: map))
                .accessibilityLabel("Rotate quad")
                .accessibilityHint("Swipe up or down to rotate by 5 degrees")
                .accessibilityAdjustableAction { direction in
                    let step = Double.pi / 36
                    accessibilityTransform(warp: warp, map: map) { pts, c in
                        QuadTransformMath.clampedRotation(
                            pts, about: c, radians: direction == .increment ? step : -step,
                            aspect: map.aspect, in: store.document.mapping.canvasRect
                        )
                    }
                }

            grip(systemImage: "arrow.up.left.and.arrow.down.right", position: scalePos)
                .gesture(scaleGesture(warp: warp, center: center, centerScreen: centerScreen, map: map))
                .accessibilityLabel("Scale quad")
                .accessibilityHint("Swipe up or down to scale by 5 percent")
                .accessibilityAdjustableAction { direction in
                    accessibilityTransform(warp: warp, map: map) { pts, c in
                        QuadTransformMath.clampedScale(
                            pts, about: c, factor: direction == .increment ? 1.05 : 1 / 1.05,
                            aspect: map.aspect, in: store.document.mapping.canvasRect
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
                .shadow(color: .black.opacity(0.6), radius: 2)
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white)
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
            points: warp.points,
            center: center,
            centerScreen: centerScreen,
            startAngle: atan2(dy, dx),
            startDistance: max((dx * dx + dy * dy).squareRoot(), 1),
            didPushUndo: false
        )
        gripBaseline = baseline
        return baseline
    }

    /// Applies transformed points as one undo entry per gesture (pushed lazily on the first real change).
    private func applyGrip(_ next: [NormalizedPoint]?) {
        guard var baseline = gripBaseline, let next,
              store.selectedWarp?.points != next else { return }
        if !baseline.didPushUndo {
            store.pushUndoSnapshot()
            baseline.didPushUndo = true
            gripBaseline = baseline
        }
        QuadEdit.setPoints(next, warpID: baseline.warpID, store: store)
    }

    private func rotateGesture(warp: WarpView, center: NormalizedPoint, centerScreen: CGPoint, map: StageMapping) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.canvasSpace))
            .onChanged { value in
                let base = beginGrip(warp: warp, center: center, centerScreen: centerScreen, start: value.startLocation)
                let angle = atan2(
                    Double(value.location.y - base.centerScreen.y),
                    Double(value.location.x - base.centerScreen.x)
                )
                applyGrip(QuadTransformMath.clampedRotation(
                    base.points, about: base.center, radians: angle - base.startAngle,
                    aspect: map.aspect, in: store.document.mapping.canvasRect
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
                applyGrip(QuadTransformMath.clampedScale(
                    base.points, about: base.center, factor: factor,
                    aspect: map.aspect, in: store.document.mapping.canvasRect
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
        transform: ([NormalizedPoint], NormalizedPoint) -> [NormalizedPoint]?
    ) {
        guard let current = store.document.warpView(id: warp.warpID),
              let next = transform(current.points, QuadTransformMath.centroid(current.points)),
              next != current.points else { return }
        store.pushUndoSnapshot()
        QuadEdit.setPoints(next, warpID: warp.warpID, store: store)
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

    private func hitTestWarp(at point: NormalizedPoint) -> String? {
        // Test front-to-back so overlapping quads select the top-most one
        for warp in store.document.mapping.warpViews.reversed() where warp.isVisible {
            if let h = HomographySolver.solve(quad: warp.points),
               let uv = HomographySolver.project(SIMD2<Float>(Float(point.x), Float(point.y)), using: h.quadToUnit),
               uv.x >= 0, uv.x <= 1, uv.y >= 0, uv.y <= 1 {
                return warp.warpID
            }
        }
        return nil
    }
}

/// Applies view-computed geometry through existing store calls only.
@MainActor
enum QuadEdit {
    /// Writes `points` verbatim: `translateWarp` with a zero delta assigns the baseline, and because the
    /// caller guarantees the points already sit inside `canvasRect` the clamp leaves them untouched.
    static func setPoints(_ points: [NormalizedPoint], warpID: String, store: ProjectStore) {
        store.translateWarp(warpID: warpID, deltaX: 0, deltaY: 0, baselinePoints: points)
    }
}
