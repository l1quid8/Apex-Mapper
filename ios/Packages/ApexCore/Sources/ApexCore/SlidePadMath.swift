import Foundation

/// Pure coordinate and formatting maths for the 2D Slide direction pad.
///
/// Convention:
/// - The pad centre is stopped `(0, 0)`.
/// - The puck shows the direction the picture moves on screen:
///   puck right (`+x`) = picture moves right, puck up (`+y` visually, smaller SwiftUI `y`) = picture moves up.
/// - Because the shader samples `uv + time * (speed, speedY)`, stored values satisfy:
///   `speedX = -puckX` and `speedY = +puckY`, each clamped to `-1...1`.
public enum SlidePadMath {
    /// Fraction of the pad half-size around the centre that snaps to exact `(0, 0)`.
    public static let deadZoneFraction: Double = 0.06

    /// When the smaller axis magnitude is below this fraction of full range, it snaps to exact `0`
    /// so clean horizontal or vertical scrolls are easy to hit.
    public static let axisSnapThreshold: Double = 0.12

    /// Converts a point in SwiftUI view coordinates (origin top-left, `+y` downward) into stored
    /// Slide speeds `(speedX, speedY)`, applying clamping, centre dead-zone, and axis snapping.
    public static func speeds(
        forPoint point: (x: Double, y: Double),
        in size: (width: Double, height: Double),
        inset: Double = 0
    ) -> (speedX: Double, speedY: Double) {
        guard point.x.isFinite, point.y.isFinite,
              size.width.isFinite, size.height.isFinite,
              inset.isFinite, inset >= 0 else {
            return (0, 0)
        }
        let usableW = size.width - inset * 2
        let usableH = size.height - inset * 2
        guard usableW > 0, usableH > 0 else {
            return (0, 0)
        }

        var puckX = clamp(((point.x - inset) / usableW) * 2.0 - 1.0, -1.0, 1.0)
        var puckY = clamp(1.0 - ((point.y - inset) / usableH) * 2.0, -1.0, 1.0)

        if hypot(puckX, puckY) <= deadZoneFraction {
            return (0, 0)
        }

        let absX = abs(puckX)
        let absY = abs(puckY)
        if absX < axisSnapThreshold && absX <= absY {
            puckX = 0
        } else if absY < axisSnapThreshold && absY < absX {
            puckY = 0
        }

        let speedX = normalizeZero(-puckX)
        let speedY = normalizeZero(puckY)
        return (speedX, speedY)
    }

    /// Maps stored Slide speeds `(speedX, speedY)` back into SwiftUI view coordinates (origin top-left).
    /// Non-finite inputs map to the pad centre; `speedY == 0` always maps to the horizontal centre line.
    public static func puckPoint(
        forSpeedX speedX: Double,
        speedY: Double,
        in size: (width: Double, height: Double),
        inset: Double = 0
    ) -> (x: Double, y: Double) {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 else {
            return (0, 0)
        }
        let safeInset = inset.isFinite && inset >= 0 ? inset : 0
        let usableW = size.width - safeInset * 2
        let usableH = size.height - safeInset * 2
        guard usableW > 0, usableH > 0 else {
            return (size.width * 0.5, size.height * 0.5)
        }

        let clampedX = speedX.isFinite ? clamp(speedX, -1.0, 1.0) : 0.0
        let clampedY = speedY.isFinite ? clamp(speedY, -1.0, 1.0) : 0.0
        let puckX = -clampedX
        let puckY = clampedY

        let x = safeInset + (puckX + 1.0) * 0.5 * usableW
        let y = safeInset + (1.0 - puckY) * 0.5 * usableH
        return (x, y)
    }

    /// Nudges stored speeds by visual-direction deltas (`visualDX > 0` = right, `visualDY > 0` = up).
    public static func nudged(
        speedX: Double,
        speedY: Double,
        visualDX: Double,
        visualDY: Double
    ) -> (speedX: Double, speedY: Double) {
        let curVX = speedX.isFinite ? clamp(-speedX, -1.0, 1.0) : 0.0
        let curVY = speedY.isFinite ? clamp(speedY, -1.0, 1.0) : 0.0
        let dx = visualDX.isFinite ? visualDX : 0.0
        let dy = visualDY.isFinite ? visualDY : 0.0
        let nextVX = clamp(curVX + dx, -1.0, 1.0)
        let nextVY = clamp(curVY + dy, -1.0, 1.0)
        return (normalizeZero(-nextVX), normalizeZero(nextVY))
    }

    /// Human-readable direction and speed label, e.g. `"Stopped"`, `"Right 25"`, `"Up-left 40"`.
    public static func label(forSpeedX speedX: Double, speedY: Double) -> String {
        let sx = speedX.isFinite ? clamp(speedX, -1.0, 1.0) : 0.0
        let sy = speedY.isFinite ? clamp(speedY, -1.0, 1.0) : 0.0
        let vx = -sx
        let vy = sy

        let pct = Int((max(abs(vx), abs(vy)) * 100.0).rounded())
        guard pct > 0 else { return "Stopped" }

        let hasH = abs(vx) >= 0.005
        let hasV = abs(vy) >= 0.005

        if hasV && hasH {
            let vWord = vy > 0 ? "Up" : "Down"
            let hWord = vx > 0 ? "right" : "left"
            return "\(vWord)-\(hWord) \(pct)"
        }
        if hasV {
            return "\(vy > 0 ? "Up" : "Down") \(pct)"
        }
        if hasH {
            return "\(vx > 0 ? "Right" : "Left") \(pct)"
        }
        return "Stopped"
    }

    /// True when two stored velocities are the same for editing purposes.
    public static func isSameVelocity(
        _ a: (speedX: Double, speedY: Double),
        _ b: (speedX: Double, speedY: Double)
    ) -> Bool {
        abs(a.speedX - b.speedX) <= 1e-6 && abs(a.speedY - b.speedY) <= 1e-6
    }

    private static func clamp(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
        min(max(value, lower), upper)
    }

    private static func normalizeZero(_ value: Double) -> Double {
        value == 0 ? 0.0 : value
    }
}
