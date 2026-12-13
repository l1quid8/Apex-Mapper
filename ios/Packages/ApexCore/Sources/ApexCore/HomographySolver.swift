import Foundation
import simd

/// CPU 3x3 projective homography solver for corner-pinned quads.
///
/// Convention matches `.mapping.json`:
/// - Unit texture/UV square corners in clockwise order:
///   `TL = (0, 0)`, `TR = (1, 0)`, `BR = (1, 1)`, `BL = (0, 1)`.
/// - Quad vertices in normalized canvas space in clockwise order:
///   `[TL, TR, BR, BL]`.
///
/// In a fragment shader sampling canvas pixel `p = (x, y, 1)`:
/// `q = quadToUnit * float3(x, y, 1.0)` -> `uv = q.xy / q.z`.
/// If `uv.x` and `uv.y` are in `[0, 1]`, the fragment lies inside the warped quad.
public enum HomographySolver {
    public struct QuadHomography: Equatable, Sendable {
        /// Maps unit square `(u, v, 1)` -> quad canvas point `(x, y, w)`.
        public let unitToQuad: simd_float3x3
        /// Maps quad canvas point `(x, y, 1)` -> unit square `(u, v, w)`.
        public let quadToUnit: simd_float3x3

        public init(unitToQuad: simd_float3x3, quadToUnit: simd_float3x3) {
            self.unitToQuad = unitToQuad
            self.quadToUnit = quadToUnit
        }
    }

    private static let unitCorners: [SIMD2<Double>] = [
        SIMD2(0, 0), // TL
        SIMD2(1, 0), // TR
        SIMD2(1, 1), // BR
        SIMD2(0, 1)  // BL
    ]

    /// Solves the projective homography pair for a 4-point clockwise quad.
    /// Returns `nil` if the quad does not have 4 points or is degenerate/collinear.
    public static func solve(quad points: [NormalizedPoint]) -> QuadHomography? {
        guard points.count == 4 else { return nil }
        let dst = points.map { SIMD2<Double>($0.x, $0.y) }
        guard isNonDegenerateQuad(dst) else { return nil }

        guard let forward = solveHomographyDouble(from: unitCorners, to: dst) else {
            return nil
        }

        let det = simd_determinant(forward)
        guard abs(det) > 1e-10 else { return nil }

        let inverse = forward.inverse
        let normalizedInverse: simd_double3x3
        if abs(inverse.columns.2.z) > 1e-10 {
            normalizedInverse = inverse * (1.0 / inverse.columns.2.z)
        } else {
            normalizedInverse = inverse
        }

        return QuadHomography(
            unitToQuad: toFloat3x3(forward),
            quadToUnit: toFloat3x3(normalizedInverse)
        )
    }

    /// Projects a 2D point through a 3x3 homography matrix.
    /// Returns `nil` if the homogeneous `w` coordinate is near zero.
    public static func project(_ point: SIMD2<Float>, using matrix: simd_float3x3) -> SIMD2<Float>? {
        let projected = matrix * SIMD3<Float>(point.x, point.y, 1.0)
        guard abs(projected.z) > 1e-6 else { return nil }
        return SIMD2<Float>(projected.x / projected.z, projected.y / projected.z)
    }

    /// Returns true if no three corners are nearly collinear and the quad has positive/consistent winding.
    public static func isNonDegenerateQuad(_ pts: [SIMD2<Double>]) -> Bool {
        guard pts.count == 4 else { return false }
        var signs: [Double] = []
        for i in 0..<4 {
            let a = pts[i]
            let b = pts[(i + 1) % 4]
            let c = pts[(i + 2) % 4]
            let ab = b - a
            let bc = c - b
            let cross = ab.x * bc.y - ab.y * bc.x
            if abs(cross) < 1e-8 {
                return false
            }
            signs.append(cross)
        }
        // Reject self-intersecting / concave quads for projective homography stability.
        let allPositive = signs.allSatisfy { $0 > 0 }
        let allNegative = signs.allSatisfy { $0 < 0 }
        return allPositive || allNegative
    }

    /// Solves the 8x8 linear system `A * h = b` with `h_33 = 1` using Gaussian elimination with partial pivoting.
    ///
    /// Equation per correspondence `(x, y) -> (X, Y)`:
    /// `h00*x + h01*y + h02 - h20*x*X - h21*y*X = X`
    /// `h10*x + h11*y + h12 - h20*x*Y - h21*y*Y = Y`
    private static func solveHomographyDouble(
        from src: [SIMD2<Double>],
        to dst: [SIMD2<Double>]
    ) -> simd_double3x3? {
        guard src.count == 4, dst.count == 4 else { return nil }

        // Augmented 8x9 matrix
        var m = Array(repeating: Array(repeating: 0.0, count: 9), count: 8)
        for i in 0..<4 {
            let x = src[i].x
            let y = src[i].y
            let X = dst[i].x
            let Y = dst[i].y

            let r0 = i * 2
            m[r0][0] = x
            m[r0][1] = y
            m[r0][2] = 1
            m[r0][3] = 0
            m[r0][4] = 0
            m[r0][5] = 0
            m[r0][6] = -x * X
            m[r0][7] = -y * X
            m[r0][8] = X

            let r1 = r0 + 1
            m[r1][0] = 0
            m[r1][1] = 0
            m[r1][2] = 0
            m[r1][3] = x
            m[r1][4] = y
            m[r1][5] = 1
            m[r1][6] = -x * Y
            m[r1][7] = -y * Y
            m[r1][8] = Y
        }

        // Gaussian elimination with partial pivoting
        for col in 0..<8 {
            var pivotRow = col
            var maxAbs = abs(m[col][col])
            for row in (col + 1)..<8 {
                let candidate = abs(m[row][col])
                if candidate > maxAbs {
                    maxAbs = candidate
                    pivotRow = row
                }
            }
            guard maxAbs > 1e-12 else { return nil }

            if pivotRow != col {
                m.swapAt(col, pivotRow)
            }

            let pivot = m[col][col]
            for c in col..<9 {
                m[col][c] /= pivot
            }

            for row in 0..<8 where row != col {
                let factor = m[row][col]
                if abs(factor) > 0 {
                    for c in col..<9 {
                        m[row][c] -= factor * m[col][c]
                    }
                }
            }
        }

        let h00 = m[0][8], h01 = m[1][8], h02 = m[2][8]
        let h10 = m[3][8], h11 = m[4][8], h12 = m[5][8]
        let h20 = m[6][8], h21 = m[7][8], h22 = 1.0

        // simd_double3x3 takes column vectors
        return simd_double3x3(columns: (
            SIMD3<Double>(h00, h10, h20),
            SIMD3<Double>(h01, h11, h21),
            SIMD3<Double>(h02, h12, h22)
        ))
    }

    private static func toFloat3x3(_ m: simd_double3x3) -> simd_float3x3 {
        simd_float3x3(columns: (
            SIMD3<Float>(Float(m.columns.0.x), Float(m.columns.0.y), Float(m.columns.0.z)),
            SIMD3<Float>(Float(m.columns.1.x), Float(m.columns.1.y), Float(m.columns.1.z)),
            SIMD3<Float>(Float(m.columns.2.x), Float(m.columns.2.y), Float(m.columns.2.z))
        ))
    }
}
