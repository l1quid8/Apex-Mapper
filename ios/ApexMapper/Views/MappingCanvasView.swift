import SwiftUI
import ApexCore
import ApexRender

/// Interactive touch quad-corner editor overlaid on the live Metal preview canvas.
struct MappingCanvasView: View {
    @ObservedObject var store: ProjectStore

    @State private var activeDragBaseline: [NormalizedPoint]?
    @State private var isCornerDragging: Bool = false

    /// Named canvas space so drag locations are measured from the canvas origin, not from the
    /// handle view's own centre (a local-space drag jumps by half a handle on first touch).
    private static let canvasSpace = "mappingCanvas"

    private let cornerLabels = ["TL", "TR", "BR", "BL"]

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                // Live Metal homography renderer
                ApexMetalView(
                    document: store.document,
                    selectedWarpID: store.editorMode == .mapping ? store.selectedWarpID : nil,
                    mode: .editor,
                    videoPool: store.videoPool,
                    showsTestPattern: store.showsTestPattern
                )

                // Interactive vector overlays (Mapping mode only)
                if store.editorMode == .mapping {
                    editorOverlay(in: size)
                }
            }
            .coordinateSpace(name: Self.canvasSpace)
            .contentShape(Rectangle())
            .onTapGesture { location in
                guard store.editorMode == .mapping, size.width > 1, size.height > 1 else { return }
                let norm = NormalizedPoint(
                    x: Double(location.x / size.width),
                    y: Double(location.y / size.height)
                )
                if let hit = hitTestWarp(at: norm) {
                    store.selectWarp(hit)
                }
            }
        }
        .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func editorOverlay(in size: CGSize) -> some View {
        ZStack {
            // Subtle canvas snap center guides when dragging
            if let snapTarget = store.activeSnapTarget {
                snapGuideOverlay(for: snapTarget, in: size)
            }

            // Quad outlines and draggable bodies
            ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { index, warp in
                let isSelected = warp.warpID == store.selectedWarpID
                quadOutline(warp: warp, index: index, isSelected: isSelected, in: size)
            }

            // Draggable corner handles for the selected quad (44pt touch target)
            if let selected = store.selectedWarp, selected.isVisible, selected.points.count == 4 {
                ForEach(0..<4, id: \.self) { cornerIndex in
                    cornerHandle(
                        warpID: selected.warpID,
                        cornerIndex: cornerIndex,
                        point: selected.points[cornerIndex],
                        in: size
                    )
                }
            }
        }
    }

    private func quadOutline(
        warp: WarpView,
        index: Int,
        isSelected: Bool,
        in size: CGSize
    ) -> some View {
        let pts = warp.points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }

        return ZStack {
            Path { path in
                guard let first = pts.first else { return }
                path.move(to: first)
                for pt in pts.dropFirst() {
                    path.addLine(to: pt)
                }
                path.closeSubpath()
            }
            .stroke(
                isSelected
                    ? Color.cyan
                    : (warp.isVisible ? Color.white.opacity(0.45) : Color.gray.opacity(0.25)),
                style: StrokeStyle(
                    lineWidth: isSelected ? 2.2 : 1.2,
                    dash: warp.isVisible ? [] : [5, 5]
                )
            )

            // Center label pill + whole-quad drag handle for selected quad
            if let center = warp.centroid {
                let centerPt = CGPoint(x: center.x * size.width, y: center.y * size.height)
                Text("Q\(index + 1)")
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.85))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(isSelected ? Color.cyan : Color.black.opacity(0.6))
                    )
                    .position(centerPt)
                    .gesture(
                        DragGesture(minimumDistance: 4, coordinateSpace: .named(Self.canvasSpace))
                            .onChanged { value in
                                if activeDragBaseline == nil {
                                    store.selectWarp(warp.warpID)
                                    store.pushUndoSnapshot()
                                    activeDragBaseline = warp.points
                                }
                                guard let baseline = activeDragBaseline,
                                      size.width > 1, size.height > 1 else { return }
                                store.translateWarp(
                                    warpID: warp.warpID,
                                    deltaX: Double(value.translation.width / size.width),
                                    deltaY: Double(value.translation.height / size.height),
                                    baselinePoints: baseline
                                )
                            }
                            .onEnded { _ in
                                activeDragBaseline = nil
                                store.endInteractiveDrag()
                            }
                    )
                    // Hidden quads stay selectable from the inspector strip, but their centre pill
                    // must not swallow drags aimed at whatever is underneath.
                    .allowsHitTesting(warp.isVisible)
            }
        }
    }

    private func cornerHandle(
        warpID: String,
        cornerIndex: Int,
        point: NormalizedPoint,
        in size: CGSize
    ) -> some View {
        let pos = CGPoint(x: point.x * size.width, y: point.y * size.height)
        return ZStack {
            Circle()
                .fill(Color.cyan.opacity(0.22))
                .frame(width: 44, height: 44)
            Circle()
                .fill(Color.white)
                .frame(width: 16, height: 16)
                .overlay(
                    Circle()
                        .stroke(Color.cyan, lineWidth: 2.5)
                )
                .shadow(color: .black.opacity(0.6), radius: 2)
            Text(cornerLabels[cornerIndex])
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 3)
                .background(Color.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 3))
                .offset(y: -20)
        }
        .position(pos)
        .accessibilityLabel("Quad corner \(cornerLabels[cornerIndex])")
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.canvasSpace))
                .onChanged { value in
                    if !isCornerDragging {
                        isCornerDragging = true
                        store.pushUndoSnapshot()
                    }
                    guard size.width > 1, size.height > 1 else { return }
                    let raw = NormalizedPoint(
                        x: Double(value.location.x / size.width),
                        y: Double(value.location.y / size.height)
                    )
                    store.updateCorner(warpID: warpID, cornerIndex: cornerIndex, rawPoint: raw)
                }
                .onEnded { _ in
                    isCornerDragging = false
                    store.endInteractiveDrag()
                }
        )
    }

    @ViewBuilder
    private func snapGuideOverlay(for target: SnapTarget, in size: CGSize) -> some View {
        switch target {
        case .corner(_, _, let pt):
            let p = CGPoint(x: pt.x * size.width, y: pt.y * size.height)
            Circle()
                .stroke(Color.yellow, lineWidth: 2)
                .frame(width: 28, height: 28)
                .position(p)
        case .guideX(let gx):
            Path { path in
                let x = gx * size.width
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }
            .stroke(Color.yellow.opacity(0.8), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        case .guideY(let gy):
            Path { path in
                let y = gy * size.height
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            .stroke(Color.yellow.opacity(0.8), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        case .guideXY(let gx, let gy):
            Path { path in
                let x = gx * size.width
                let y = gy * size.height
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            .stroke(Color.yellow.opacity(0.85), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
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
