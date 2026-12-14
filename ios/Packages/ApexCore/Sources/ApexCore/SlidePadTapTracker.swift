import Foundation

/// Tells taps from drags on the Slide direction pad and recognises a double-tap.
///
/// A touch that never travels `tapSlop` points is a tap and edits nothing. Two taps within
/// `doubleTapInterval` seconds and `doubleTapRadius` points of each other make a double-tap.
/// Keeping this out of the view means a real finger's small wobble during a tap can never be
/// mistaken for a drag that sets a direction.
public struct SlidePadTapTracker: Equatable {
    public static let tapSlop: Double = 8
    public static let doubleTapInterval: TimeInterval = 0.35
    public static let doubleTapRadius: Double = 32

    private var lastTapTime: TimeInterval?
    private var lastTapX: Double = 0
    private var lastTapY: Double = 0

    public init() {}

    /// True once a touch has travelled far enough from where it started to count as a drag.
    public static func isDrag(translationX: Double, translationY: Double) -> Bool {
        guard translationX.isFinite, translationY.isFinite else { return false }
        return hypot(translationX, translationY) >= tapSlop
    }

    /// Call when a touch lifts. Returns true when this release completes a double-tap.
    /// A drag (`wasDrag == true`) forgets any earlier tap.
    public mutating func registerRelease(
        x: Double,
        y: Double,
        time: TimeInterval,
        wasDrag: Bool
    ) -> Bool {
        guard !wasDrag, x.isFinite, y.isFinite, time.isFinite else {
            lastTapTime = nil
            return false
        }
        if let previous = lastTapTime,
           time - previous >= 0,
           time - previous < Self.doubleTapInterval,
           hypot(x - lastTapX, y - lastTapY) < Self.doubleTapRadius {
            lastTapTime = nil
            return true
        }
        lastTapTime = time
        lastTapX = x
        lastTapY = y
        return false
    }

    /// Forget any pending tap, for example when the gesture is cancelled.
    public mutating func reset() {
        lastTapTime = nil
    }
}
