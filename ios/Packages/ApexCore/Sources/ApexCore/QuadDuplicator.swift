import Foundation

/// Computes where a duplicated quad should land so the copy is visibly separate from the original.
///
/// The editor's duplicate command cannot just add a fixed offset: the naive version clamped every
/// corner into `[0, 1]` and then wrote the result unconditionally. A quad already pinned against the
/// right or bottom canvas edge got its moved corners clamped straight back onto the original, so the
/// "copy" landed exactly on top of the source (invisible and unpickable). A quad in a corner got
/// flattened onto a single point, which is degenerate and cannot be homography-solved.
public enum QuadDuplicator {
    /// Default offsets, tried in order: right/down first, then left/up, then the smaller pair.
    public static let defaultOffsets: [Double] = [0.05, -0.05, 0.02, -0.02]

    /// Returns corner points nudged by the first offset that both moves the quad and keeps it
    /// non-degenerate, or `nil` when no candidate works (for example a quad filling the whole canvas).
    ///
    /// - Parameters:
    ///   - points: The source quad's clockwise corners.
    ///   - offsets: Candidate normalized offsets, tried in order.
    ///   - canvasRect: Canvas the copy must stay inside; defaults to the unit square.
    public static func nudgedCopy(
        of points: [NormalizedPoint],
        offsets: [Double] = defaultOffsets,
        canvasRect: NormalizedRect = .unit
    ) -> [NormalizedPoint]? {
        guard points.count == 4 else { return nil }

        for offset in offsets {
            let moved = points.map {
                NormalizedPoint(
                    x: clamp($0.x + offset, canvasRect.minX, canvasRect.maxX),
                    y: clamp($0.y + offset, canvasRect.minY, canvasRect.maxY)
                )
            }

            // Clamping can pin every corner back in place, so require real movement on top of a
            // solvable result rather than trusting the offset.
            let travelled = zip(moved, points).map { $0.distance(to: $1) }.max() ?? 0
            guard travelled > 1e-6 else { continue }
            guard HomographySolver.solve(quad: moved) != nil else { continue }
            return moved
        }

        return nil
    }

    private static func clamp(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
        guard lower <= upper else { return lower }
        return min(max(value, lower), upper)
    }
}
