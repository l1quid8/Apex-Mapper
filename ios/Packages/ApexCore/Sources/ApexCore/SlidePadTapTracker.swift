import Foundation

/// Tells taps from drags on the Slide direction pad and recognises a double-tap.
///
/// A touch that never travels `tapSlop` points is a tap and edits nothing. Once a touch passes
/// the slop it stays a drag until the next touch begins, even if it ends back near where it
/// started. Two taps within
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
    /// Latched once the current touch passes the tap slop; cleared only when a new touch begins.
    public private(set) var currentTouchIsDrag = false

    public init() {}

    /// True once a touch has travelled far enough from where it started to count as a drag.
    public static func isDrag(translationX: Double, translationY: Double) -> Bool {
        guard translationX.isFinite, translationY.isFinite else { return false }
        return hypot(translationX, translationY) >= tapSlop
    }

    /// Call when a new touch goes down, before its first `touchMoved`.
    public mutating func touchBegan() {
        currentTouchIsDrag = false
    }

    /// Call on every move. Returns true once the current touch counts as a drag; stays true for
    /// the rest of the touch.
    @discardableResult
    public mutating func touchMoved(translationX: Double, translationY: Double) -> Bool {
        if !currentTouchIsDrag, Self.isDrag(translationX: translationX, translationY: translationY) {
            currentTouchIsDrag = true
        }
        return currentTouchIsDrag
    }

    /// Call when a touch lifts. Returns true when this release completes a double-tap.
    /// The touch counts as a drag if it ever passed the slop or its final translation does;
    /// a drag forgets any earlier tap.
    public mutating func registerRelease(
        x: Double,
        y: Double,
        translationX: Double,
        translationY: Double,
        time: TimeInterval
    ) -> Bool {
        let wasDrag = touchMoved(translationX: translationX, translationY: translationY)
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
}
