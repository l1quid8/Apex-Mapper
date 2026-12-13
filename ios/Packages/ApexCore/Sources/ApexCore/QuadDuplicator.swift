import Foundation

/// Places a duplicate without distorting the source quad or moving any corner off the canvas.
public enum QuadDuplicator {
    public static let defaultStep: Double = 0.05
    public static let defaultInsetScale: Double = 0.9

    /// Translates all four corners by the same vector, up to `step` per axis. Only a quad
    /// spanning both canvas dimensions is inset uniformly around the canvas centre instead.
    /// Returns `nil` for invalid inputs or an unsolvable result.
    public static func duplicatedCopy(
        of points: [NormalizedPoint],
        step: Double = defaultStep,
        insetScale: Double = defaultInsetScale,
        canvasRect: NormalizedRect = .unit
    ) -> [NormalizedPoint]? {
        guard points.count == 4, step.isFinite, step > 0, insetScale > 0, insetScale < 1,
              canvasRect.w > 0, canvasRect.h > 0, canvasRect.maxX.isFinite, canvasRect.maxY.isFinite,
              let dx = offset(points.map(\.x), lower: canvasRect.minX, upper: canvasRect.maxX, step: step),
              let dy = offset(points.map(\.y), lower: canvasRect.minY, upper: canvasRect.maxY, step: step),
              HomographySolver.solve(quad: points) != nil else { return nil }

        let copy: [NormalizedPoint]
        if dx != 0 || dy != 0 {
            copy = points.map { NormalizedPoint(x: $0.x + dx, y: $0.y + dy) }
        } else {
            let cx = canvasRect.midX
            let cy = canvasRect.midY
            copy = points.map {
                NormalizedPoint(x: cx + ($0.x - cx) * insetScale, y: cy + ($0.y - cy) * insetScale)
            }
        }

        guard copy != points, HomographySolver.solve(quad: copy) != nil else { return nil }
        return copy
    }

    /// The longest allowed move on each axis also gives the longest combined move. A narrow
    /// gap on one axis must not limit travel on the other. Prefer right/down on ties.
    private static func offset(_ values: [Double], lower: Double, upper: Double, step: Double) -> Double? {
        guard let first = values.min(), let last = values.max(), first >= lower, last <= upper else {
            return nil
        }
        let backward = min(step, first - lower)
        let forward = min(step, upper - last)
        // Subtracting the gap from a fractional edge can round just past the boundary.
        // Back off the shared offset by one representable step, never an individual corner.
        if forward >= backward {
            return last + forward > upper ? forward.nextDown : forward
        }
        return first - backward < lower ? -backward.nextDown : -backward
    }
}
