import Foundation

/// Identifies what a dragged corner snapped to so the editor can draw alignment guides.
public enum SnapTarget: Equatable, Hashable, Sendable {
    case corner(warpID: String, cornerIndex: Int, point: NormalizedPoint)
    case guideX(Double)
    case guideY(Double)
    case guideXY(x: Double, y: Double)
}

/// Output of a corner snap evaluation.
public struct SnapResult: Equatable, Hashable, Sendable {
    public let point: NormalizedPoint
    public let target: SnapTarget?

    public init(point: NormalizedPoint, target: SnapTarget?) {
        self.point = point
        self.target = target
    }

    public var didSnap: Bool { target != nil }
}

/// Pure geometry helper that snaps dragged quad corners to nearby vertices on other quads
/// or to canvas boundary/center guides.
public enum CornerSnapper {
    /// Snaps `candidate` in normalized `[0, 1]` coordinates.
    ///
    /// Priority:
    /// 1. Closest vertex on any other visible quad within `threshold`.
    /// 2. Canvas boundary / center axis guides (`minX`, `midX`, `maxX`, `minY`, `midY`, `maxY`) within `threshold`.
    public static func snap(
        candidate: NormalizedPoint,
        editingWarpID: String,
        editingCornerIndex: Int,
        warpViews: [WarpView],
        canvasRect: NormalizedRect = .unit,
        threshold: Double = 0.025,
        enabled: Bool = true,
        clampToCanvas: Bool = true,
        workspaceBounds: NormalizedRect = NormalizedRect(x: -1.5, y: -1.5, w: 4.0, h: 4.0)
    ) -> SnapResult {
        let activeBounds = clampToCanvas ? canvasRect : workspaceBounds
        let clamped = ProjectionGeometry.clamp(candidate, to: activeBounds)

        guard enabled, threshold > 0 else {
            return SnapResult(point: clamped, target: nil)
        }

        // 1. Check shared vertices on other visible warps first (highest priority for clean seams).
        var bestCorner: (warpID: String, index: Int, point: NormalizedPoint, dist: Double)?
        for warp in warpViews where warp.isVisible {
            for (index, pt) in warp.points.enumerated() {
                if warp.warpID == editingWarpID && index == editingCornerIndex {
                    continue
                }
                let clampedTarget = ProjectionGeometry.clamp(pt, to: activeBounds)
                let d = clamped.distance(to: clampedTarget)
                if d <= threshold {
                    if let current = bestCorner {
                        if d < current.dist {
                            bestCorner = (warp.warpID, index, clampedTarget, d)
                        }
                    } else {
                        bestCorner = (warp.warpID, index, clampedTarget, d)
                    }
                }
            }
            // Also allow snapping to added/bend edge control points on other shapes when free-dragging.
            if !clampToCanvas && warp.warpID != editingWarpID {
                for (eIdx, ep) in warp.shapeGeometry.edgePoints.enumerated() {
                    let clampedTarget = ProjectionGeometry.clamp(ep.position, to: activeBounds)
                    let d = clamped.distance(to: clampedTarget)
                    if d <= threshold {
                        if let current = bestCorner {
                            if d < current.dist {
                                bestCorner = (warp.warpID, 100 + eIdx, clampedTarget, d)
                            }
                        } else {
                            bestCorner = (warp.warpID, 100 + eIdx, clampedTarget, d)
                        }
                    }
                }
            }
        }

        if let bestCorner {
            return SnapResult(
                point: bestCorner.point,
                target: .corner(
                    warpID: bestCorner.warpID,
                    cornerIndex: bestCorner.index,
                    point: bestCorner.point
                )
            )
        }

        // 2. Check canvas edges and center guides independently on X and Y.
        let xGuides = [canvasRect.minX, canvasRect.midX, canvasRect.maxX]
        let yGuides = [canvasRect.minY, canvasRect.midY, canvasRect.maxY]

        let snappedX = closestGuide(value: clamped.x, guides: xGuides, threshold: threshold)
        let snappedY = closestGuide(value: clamped.y, guides: yGuides, threshold: threshold)

        switch (snappedX, snappedY) {
        case let (gx?, gy?):
            return SnapResult(
                point: NormalizedPoint(x: gx, y: gy),
                target: .guideXY(x: gx, y: gy)
            )
        case let (gx?, nil):
            return SnapResult(
                point: NormalizedPoint(x: gx, y: clamped.y),
                target: .guideX(gx)
            )
        case let (nil, gy?):
            return SnapResult(
                point: NormalizedPoint(x: clamped.x, y: gy),
                target: .guideY(gy)
            )
        case (nil, nil):
            return SnapResult(point: clamped, target: nil)
        }
    }

    private static func closestGuide(value: Double, guides: [Double], threshold: Double) -> Double? {
        var best: (guide: Double, dist: Double)?
        for g in guides {
            let d = abs(value - g)
            if d <= threshold {
                if let current = best {
                    if d < current.dist {
                        best = (g, d)
                    }
                } else {
                    best = (g, d)
                }
            }
        }
        return best?.guide
    }
}
