import CoreGraphics
import ApexCore
import ApexRender

/// Editor-local stage zoom and pan. View state only: never written to the document or the projector.
struct StageViewport: Equatable {
    var zoom: CGFloat = 1
    var offset: CGSize = .zero

    static let identity = StageViewport()
    static let zoomRange: ClosedRange<CGFloat> = 1...5

    var isIdentity: Bool { abs(zoom - 1) < 0.001 && abs(offset.width) < 0.5 && abs(offset.height) < 0.5 }

    /// Keeps at least half of the zoomed stage inside the fitted frame so it can never be lost.
    static func clampedOffset(_ offset: CGSize, zoom: CGFloat, fitted: CGRect) -> CGSize {
        guard zoom > 1.001 else { return .zero }
        let maxX = fitted.width * zoom / 2
        let maxY = fitted.height * zoom / 2
        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }
}

/// Maps normalized document points to on-screen points for the current fitted frame and viewport.
struct StageMapping {
    /// Screen position of normalized (0, 0).
    let origin: CGPoint
    /// On-screen size of the normalized unit square.
    let width: CGFloat
    let height: CGFloat

    init(fitted: CGRect, viewport: StageViewport) {
        width = fitted.width * viewport.zoom
        height = fitted.height * viewport.zoom
        origin = CGPoint(
            x: fitted.midX + viewport.offset.width - width / 2,
            y: fitted.midY + viewport.offset.height - height / 2
        )
    }

    var isUsable: Bool { width > 1 && height > 1 }
    var aspect: Double { Double(width / max(height, 1)) }

    func screen(_ p: NormalizedPoint) -> CGPoint {
        CGPoint(x: origin.x + CGFloat(p.x) * width, y: origin.y + CGFloat(p.y) * height)
    }

    func normalized(_ s: CGPoint) -> NormalizedPoint {
        NormalizedPoint(
            x: Double((s.x - origin.x) / max(width, 1)),
            y: Double((s.y - origin.y) / max(height, 1))
        )
    }
}

/// View-side quad transforms. Every result stays inside `canvasRect` and keeps a solvable homography,
/// so it can be applied with `ProjectStore.translateWarp(deltaX: 0, deltaY: 0, baselinePoints:)`.
enum QuadTransformMath {
    private static let epsilon = 1e-9
    /// Generous editor work bounds allowing shapes to extend smoothly beyond the `[0, 1]` projector frame (clipped at output).
    static let workspaceBounds = NormalizedRect(x: -1.5, y: -1.5, w: 4.0, h: 4.0)

    static func centroid(_ points: [NormalizedPoint]) -> NormalizedPoint {
        guard !points.isEmpty else { return NormalizedPoint(x: 0.5, y: 0.5) }
        let n = Double(points.count)
        return NormalizedPoint(
            x: points.reduce(0) { $0 + $1.x } / n,
            y: points.reduce(0) { $0 + $1.y } / n
        )
    }

    static func isInside(_ points: [NormalizedPoint], _ rect: NormalizedRect) -> Bool {
        points.allSatisfy {
            $0.x.isFinite && $0.y.isFinite
                && $0.x >= rect.minX - epsilon && $0.x <= rect.maxX + epsilon
                && $0.y >= rect.minY - epsilon && $0.y <= rect.maxY + epsilon
        }
    }

    static func isValid(_ points: [NormalizedPoint], in rect: NormalizedRect) -> Bool {
        points.count == 4 && isInside(points, rect) && HomographySolver.solve(quad: points) != nil
    }

    static func polygonArea(_ points: [NormalizedPoint]) -> Double {
        guard points.count >= 3 else { return 0 }
        var sum = 0.0
        for i in points.indices {
            let a = points[i]
            let b = points[(i + 1) % points.count]
            sum += (a.x * b.y - b.x * a.y)
        }
        return abs(sum) * 0.5
    }

    /// Validates a warp (supporting both flat quads and curved/multi-point Coons shapes) inside `rect`.
    static func isValidWarp(_ warp: WarpView, in rect: NormalizedRect) -> Bool {
        let all = WarpMeshBuilder.allControlPoints(of: warp)
        guard warp.points.count == 4, isInside(all, rect) else { return false }
        if warp.shapeGeometry.hasCustomContour {
            return polygonArea(WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 6)) > 1e-5
        }
        return HomographySolver.solve(quad: warp.points) != nil
    }

    /// Rotates a whole warp (corners, added points, and Bezier tangent handles) about `center`, clamped only to `rect`.
    static func rotatedWarp(
        _ baseline: WarpView,
        about center: NormalizedPoint,
        radians: Double,
        aspect: Double,
        in rect: NormalizedRect = workspaceBounds
    ) -> WarpView? {
        let a = aspect > 0 && aspect.isFinite ? aspect : 1
        let c = cos(radians)
        let s = sin(radians)
        let candidate = WarpMeshBuilder.transformedWarp(baseline) { p in
            let dx = (p.x - center.x) * a
            let dy = p.y - center.y
            return NormalizedPoint(x: center.x + (dx * c - dy * s) / a, y: center.y + dx * s + dy * c)
        }
        return isValidWarp(candidate, in: rect) ? candidate : nil
    }

    /// Scales a whole warp (corners, added points, and Bezier tangent handles) about `center`, clamped only to `rect`.
    static func scaledWarp(
        _ baseline: WarpView,
        about center: NormalizedPoint,
        factor: Double,
        aspect: Double,
        in rect: NormalizedRect = workspaceBounds
    ) -> WarpView? {
        guard factor.isFinite else { return nil }
        let a = aspect > 0 && aspect.isFinite ? aspect : 1
        var shortest = Double.greatestFiniteMagnitude
        for i in baseline.points.indices {
            let p = baseline.points[i]
            let q = baseline.points[(i + 1) % baseline.points.count]
            let dx = (p.x - q.x) * a
            let dy = p.y - q.y
            shortest = min(shortest, (dx * dx + dy * dy).squareRoot())
        }
        let minFactor = shortest > epsilon ? min(0.015 / shortest, 1) : 0.1
        let clampedFactor = min(max(factor, minFactor), 8.0)
        let candidate = WarpMeshBuilder.transformedWarp(baseline) { p in
            NormalizedPoint(
                x: center.x + (p.x - center.x) * clampedFactor,
                y: center.y + (p.y - center.y) * clampedFactor
            )
        }
        return isValidWarp(candidate, in: rect) ? candidate : nil
    }

    /// Rotates about `center` in aspect-corrected space so the on-screen (and projected) shape stays rigid.
    static func rotated(
        _ points: [NormalizedPoint],
        about center: NormalizedPoint,
        radians: Double,
        aspect: Double
    ) -> [NormalizedPoint] {
        let a = aspect > 0 && aspect.isFinite ? aspect : 1
        let c = cos(radians)
        let s = sin(radians)
        return points.map { p in
            let dx = (p.x - center.x) * a
            let dy = p.y - center.y
            return NormalizedPoint(x: center.x + (dx * c - dy * s) / a, y: center.y + dx * s + dy * c)
        }
    }

    /// Largest rotation toward `radians` that keeps every corner inside `rect`, or `nil` if the baseline
    /// itself does not fit (legacy files) so the caller leaves the quad untouched.
    static func clampedRotation(
        _ baseline: [NormalizedPoint],
        about center: NormalizedPoint,
        radians: Double,
        aspect: Double,
        in rect: NormalizedRect
    ) -> [NormalizedPoint]? {
        guard isInside(baseline, rect) else { return nil }
        let full = rotated(baseline, about: center, radians: radians, aspect: aspect)
        if isValid(full, in: rect) { return full }
        var lo = 0.0
        var hi = 1.0
        for _ in 0..<18 {
            let mid = (lo + hi) / 2
            if isInside(rotated(baseline, about: center, radians: radians * mid, aspect: aspect), rect) {
                lo = mid
            } else {
                hi = mid
            }
        }
        let best = rotated(baseline, about: center, radians: radians * lo, aspect: aspect)
        return isValid(best, in: rect) ? best : nil
    }

    static func scaled(_ points: [NormalizedPoint], about center: NormalizedPoint, factor: Double) -> [NormalizedPoint] {
        points.map {
            NormalizedPoint(x: center.x + ($0.x - center.x) * factor, y: center.y + ($0.y - center.y) * factor)
        }
    }

    /// Uniform scale about `center`, clamped so corners stay inside `rect` and the shortest edge stays visible.
    static func clampedScale(
        _ baseline: [NormalizedPoint],
        about center: NormalizedPoint,
        factor: Double,
        aspect: Double,
        in rect: NormalizedRect
    ) -> [NormalizedPoint]? {
        guard factor.isFinite, isInside(baseline, rect) else { return nil }
        var maxFactor = Double.greatestFiniteMagnitude
        for p in baseline {
            let dx = p.x - center.x
            let dy = p.y - center.y
            if dx > epsilon { maxFactor = min(maxFactor, (rect.maxX - center.x) / dx) }
            if dx < -epsilon { maxFactor = min(maxFactor, (rect.minX - center.x) / dx) }
            if dy > epsilon { maxFactor = min(maxFactor, (rect.maxY - center.y) / dy) }
            if dy < -epsilon { maxFactor = min(maxFactor, (rect.minY - center.y) / dy) }
        }
        let a = aspect > 0 && aspect.isFinite ? aspect : 1
        var shortest = Double.greatestFiniteMagnitude
        for i in baseline.indices {
            let p = baseline[i]
            let q = baseline[(i + 1) % baseline.count]
            shortest = min(shortest, ((p.x - q.x) * a * (p.x - q.x) * a + (p.y - q.y) * (p.y - q.y)).squareRoot())
        }
        // Keep the shortest edge at least ~1.5% of canvas height so the quad never collapses.
        let minFactor = shortest > epsilon ? min(0.015 / shortest, 1) : 1
        guard minFactor <= maxFactor else { return nil }
        let clamped = min(max(factor, minFactor), maxFactor)
        let result = scaled(baseline, about: center, factor: clamped)
        return isValid(result, in: rect) ? result : nil
    }

    /// Moves one corner by a normalized delta, clamped inside `rect`. `nil` if nothing changes or the
    /// result would be degenerate.
    static func nudgedCorner(
        _ points: [NormalizedPoint],
        index: Int,
        dx: Double,
        dy: Double,
        in rect: NormalizedRect
    ) -> [NormalizedPoint]? {
        guard points.indices.contains(index) else { return nil }
        var next = points
        let p = points[index]
        next[index] = NormalizedPoint(
            x: min(max(p.x + dx, rect.minX), rect.maxX),
            y: min(max(p.y + dy, rect.minY), rect.maxY)
        )
        guard next != points, isValid(next, in: rect) else { return nil }
        return next
    }
}
