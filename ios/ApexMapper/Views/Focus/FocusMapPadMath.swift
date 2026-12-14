import CoreGraphics
import Foundation
import ApexCore

/// Active mode in the Focus Map Pad bottom deck.
enum MapPadMode: String, CaseIterable, Identifiable {
    case position = "Position"
    case warp = "Warp"
    case mask = "Mask"

    var id: String { rawValue }
}

/// Inline sub-panel displayed inside the Map Pad card without obstructing the live preview.
enum MapPadInlinePanel: Equatable {
    case none
    case toolsMenu
    case rounded
    case bendCurve
    case flipUV
}

/// Pure, testable geometry math for the Focus Map Pad relative XY trackpad.
enum MapPadGeometryMath {
    static let sideLabels = ["Top", "Right", "Bottom", "Left"]
    static let cornerLabels = ["Corner 1", "Corner 2", "Corner 3", "Corner 4", "Surface"]

    /// Finds the active edge bend point on `side`, preferring `preferredID` if it belongs to `side`.
    static func activeEdgePoint(in warp: WarpView, side: Int, preferredID: String?) -> WarpEdgeControlPoint? {
        let edges = warp.shapeGeometry.edgePoints
        if let preferredID, let exact = edges.first(where: { $0.id == preferredID && $0.side == side }) {
            return exact
        }
        return edges.first(where: { $0.side == side })
    }

    /// Computes the reference normalized point shown in the coordinate readout for the active target.
    static func readoutPoint(
        warp: WarpView,
        mode: MapPadMode,
        cornerIndex: Int,
        sideIndex: Int,
        selectedEdgePointID: String?
    ) -> NormalizedPoint {
        guard warp.points.count == 4 else { return NormalizedPoint(x: 0.5, y: 0.5) }
        if mode == .warp && warp.kind != .sphere {
            if let ep = activeEdgePoint(in: warp, side: sideIndex, preferredID: selectedEdgePointID) {
                return ep.position
            }
            let a = warp.points[sideIndex % 4]
            let b = warp.points[(sideIndex + 1) % 4]
            return NormalizedPoint(x: (a.x + b.x) * 0.5, y: (a.y + b.y) * 0.5)
        }
        if cornerIndex == 4 {
            return QuadTransformMath.centroid(warp.points)
        }
        if warp.kind == .sphere && warp.shapeGeometry.circleEdgesMode {
            let a = warp.points[cornerIndex % 4]
            let b = warp.points[(cornerIndex + 1) % 4]
            return NormalizedPoint(x: (a.x + b.x) * 0.5, y: (a.y + b.y) * 0.5)
        }
        return warp.points[min(max(cornerIndex, 0), 3)]
    }

    /// Applies a relative normalized delta `(dx, dy)` onto a drag-start `baseline` warp,
    /// returning the updated warp and (for Warp mode) the created or reused edge bend point ID.
    static func applyingPadDelta(
        to baseline: WarpView,
        mode: MapPadMode,
        cornerIndex: Int,
        sideIndex: Int,
        edgePointID: String,
        deltaX: Double,
        deltaY: Double,
        allWarps: [WarpView],
        canvasRect: NormalizedRect,
        snapEnabled: Bool,
        precision: Bool,
        zoom: CGFloat
    ) -> (warp: WarpView, activeEdgeID: String?, snapTarget: SnapTarget?)? {
        guard baseline.isVisible, baseline.points.count == 4 else { return nil }
        let scale = precision ? 0.1 : 1.0
        let dx = deltaX * scale
        let dy = deltaY * scale
        let bounds = QuadTransformMath.workspaceBounds
        let useSnap = snapEnabled && !precision
        let threshold = 0.018 / Double(max(zoom, 1))

        func place(_ raw: NormalizedPoint, cornerIdx: Int) -> (NormalizedPoint, SnapTarget?) {
            let shifted = NormalizedPoint(x: raw.x + dx, y: raw.y + dy)
            let snapped = CornerSnapper.snap(
                candidate: shifted,
                editingWarpID: baseline.warpID,
                editingCornerIndex: cornerIdx,
                warpViews: allWarps,
                canvasRect: canvasRect,
                threshold: threshold,
                enabled: useSnap,
                clampToCanvas: false,
                workspaceBounds: bounds
            )
            return (snapped.point, snapped.target)
        }

        var next = baseline
        var resolvedEdgeID: String?
        var snapTarget: SnapTarget?

        if mode == .warp && baseline.kind != .sphere {
            var geom = baseline.shapeGeometry
            let side = ((sideIndex % 4) + 4) % 4
            if let existingIdx = geom.edgePoints.firstIndex(where: { $0.id == edgePointID && $0.side == side }) {
                let (pt, target) = place(geom.edgePoints[existingIdx].position, cornerIdx: -1)
                geom.edgePoints[existingIdx].position = pt
                snapTarget = target
                resolvedEdgeID = geom.edgePoints[existingIdx].id
            } else {
                let a = baseline.points[side]
                let b = baseline.points[(side + 1) % 4]
                let mid = NormalizedPoint(x: (a.x + b.x) * 0.5, y: (a.y + b.y) * 0.5)
                let (pt, target) = place(mid, cornerIdx: -1)
                let created = WarpEdgeControlPoint(id: edgePointID, side: side, position: pt, curve: 0.65)
                geom.edgePoints.append(created)
                snapTarget = target
                resolvedEdgeID = created.id
            }
            next.shapeGeometry = geom
        } else if cornerIndex == 4 || mode == .mask {
            let allPts = WarpMeshBuilder.allControlPoints(of: baseline)
            let clamped = ProjectionGeometry.clampedTranslation(
                points: allPts,
                deltaX: dx,
                deltaY: dy,
                to: bounds
            )
            next = WarpMeshBuilder.transformedWarp(baseline) { p in
                NormalizedPoint(x: p.x + clamped.deltaX, y: p.y + clamped.deltaY)
            }
        } else if baseline.kind == .sphere && baseline.shapeGeometry.circleEdgesMode {
            let side = ((cornerIndex % 4) + 4) % 4
            let i0 = side
            let i1 = (side + 1) % 4
            next.points[i0] = ProjectionGeometry.clamp(
                NormalizedPoint(x: baseline.points[i0].x + dx, y: baseline.points[i0].y + dy),
                to: bounds
            )
            next.points[i1] = ProjectionGeometry.clamp(
                NormalizedPoint(x: baseline.points[i1].x + dx, y: baseline.points[i1].y + dy),
                to: bounds
            )
        } else {
            let idx = min(max(cornerIndex, 0), 3)
            let (pt, target) = place(baseline.points[idx], cornerIdx: idx)
            next.points[idx] = pt
            snapTarget = target
        }

        guard QuadTransformMath.isValidWarp(next, in: bounds) else {
            return nil
        }
        return (next, resolvedEdgeID, snapTarget)
    }
}
