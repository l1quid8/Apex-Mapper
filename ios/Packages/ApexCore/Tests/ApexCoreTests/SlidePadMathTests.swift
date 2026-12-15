import XCTest
@testable import ApexCore

final class SlidePadMathTests: XCTestCase {
    private let padSize = (width: 200.0, height: 160.0)

    func testCentreIsStopped() {
        let result = SlidePadMath.speeds(forPoint: (100, 80), in: padSize)
        XCTAssertEqual(result.speedX, 0.0)
        XCTAssertEqual(result.speedY, 0.0)
        XCTAssertEqual(SlidePadMath.label(forSpeedX: 0, speedY: 0), "Stopped")
    }

    func testFourCornersSignFlipAndOrientation() {
        // Top-right -> picture moves up-right -> speedX = -1, speedY = +1
        let topRight = SlidePadMath.speeds(forPoint: (200, 0), in: padSize)
        XCTAssertEqual(topRight.speedX, -1.0, accuracy: 1e-9)
        XCTAssertEqual(topRight.speedY, 1.0, accuracy: 1e-9)

        // Top-left -> picture moves up-left -> speedX = +1, speedY = +1
        let topLeft = SlidePadMath.speeds(forPoint: (0, 0), in: padSize)
        XCTAssertEqual(topLeft.speedX, 1.0, accuracy: 1e-9)
        XCTAssertEqual(topLeft.speedY, 1.0, accuracy: 1e-9)

        // Bottom-right -> picture moves down-right -> speedX = -1, speedY = -1
        let bottomRight = SlidePadMath.speeds(forPoint: (200, 160), in: padSize)
        XCTAssertEqual(bottomRight.speedX, -1.0, accuracy: 1e-9)
        XCTAssertEqual(bottomRight.speedY, -1.0, accuracy: 1e-9)

        // Bottom-left -> picture moves down-left -> speedX = +1, speedY = -1
        let bottomLeft = SlidePadMath.speeds(forPoint: (0, 160), in: padSize)
        XCTAssertEqual(bottomLeft.speedX, 1.0, accuracy: 1e-9)
        XCTAssertEqual(bottomLeft.speedY, -1.0, accuracy: 1e-9)
    }

    func testOutOfBoundsClampsToUnitRange() {
        let far = SlidePadMath.speeds(forPoint: (500, -300), in: padSize, inset: 14)
        XCTAssertEqual(far.speedX, -1.0, accuracy: 1e-9)
        XCTAssertEqual(far.speedY, 1.0, accuracy: 1e-9)
    }

    func testDeadZoneReportsExactZero() {
        // 5% of half-width (5pt on 100pt half-width) is inside the 6% dead zone
        let inside = SlidePadMath.speeds(forPoint: (105, 80), in: padSize)
        XCTAssertEqual(inside.speedX, 0.0)
        XCTAssertEqual(inside.speedY, 0.0)

        // 8% of half-width (8pt on 100pt half-width) is outside the 6% dead zone
        let outside = SlidePadMath.speeds(forPoint: (108, 80), in: padSize)
        XCTAssertEqual(outside.speedX, -0.08, accuracy: 1e-9)
        XCTAssertEqual(outside.speedY, 0.0)
    }

    func testAxisSnapKeepsCleanHorizontalAndVerticalScrolls() {
        // Strongly right (puckX = +0.6), tiny vertical offset (puckY = +0.08 < 0.12) -> snaps Y to 0
        let nearlyHorizontal = SlidePadMath.speeds(forPoint: (160, 80 - 0.08 * 80), in: padSize)
        XCTAssertEqual(nearlyHorizontal.speedX, -0.6, accuracy: 1e-9)
        XCTAssertEqual(nearlyHorizontal.speedY, 0.0)

        // Strongly up (puckY = +0.7), tiny horizontal offset (puckX = -0.10 < 0.12) -> snaps X to 0
        let nearlyVertical = SlidePadMath.speeds(forPoint: (100 - 0.10 * 100, 80 - 0.7 * 80), in: padSize)
        XCTAssertEqual(nearlyVertical.speedX, 0.0)
        XCTAssertEqual(nearlyVertical.speedY, 0.7, accuracy: 1e-9)

        // Both axes >= 0.12 stay diagonal
        let diagonal = SlidePadMath.speeds(forPoint: (150, 80 - 0.4 * 80), in: padSize)
        XCTAssertEqual(diagonal.speedX, -0.5, accuracy: 1e-9)
        XCTAssertEqual(diagonal.speedY, 0.4, accuracy: 1e-9)
    }

    func testRoundTripAndHorizontalCentreLine() {
        let samples: [(Double, Double)] = [
            (0.0, 0.0),
            (-0.25, 0.0),
            (0.65, 0.0),
            (0.0, 0.5),
            (0.0, -0.8),
            (-0.4, 0.7),
            (0.55, -0.35),
        ]
        for (sx, sy) in samples {
            let pt = SlidePadMath.puckPoint(forSpeedX: sx, speedY: sy, in: padSize, inset: 14)
            if sy == 0.0 {
                XCTAssertEqual(pt.y, padSize.height * 0.5, accuracy: 1e-9, "Horizontal-only speed must stay on centre line")
            }
            let back = SlidePadMath.speeds(forPoint: pt, in: padSize, inset: 14)
            XCTAssertEqual(back.speedX, sx, accuracy: 1e-9)
            XCTAssertEqual(back.speedY, sy, accuracy: 1e-9)
        }
    }

    func testNonFiniteAndZeroSizeInputsAreSafe() {
        let nanPt = SlidePadMath.speeds(forPoint: (.nan, 40), in: padSize)
        XCTAssertEqual(nanPt.speedX, 0.0)
        XCTAssertEqual(nanPt.speedY, 0.0)

        let infPt = SlidePadMath.speeds(forPoint: (100, .infinity), in: padSize)
        XCTAssertEqual(infPt.speedX, 0.0)
        XCTAssertEqual(infPt.speedY, 0.0)

        let zeroSize = SlidePadMath.speeds(forPoint: (10, 10), in: (0, 0))
        XCTAssertEqual(zeroSize.speedX, 0.0)
        XCTAssertEqual(zeroSize.speedY, 0.0)

        let nanPuck = SlidePadMath.puckPoint(forSpeedX: .nan, speedY: -.infinity, in: padSize, inset: 14)
        XCTAssertEqual(nanPuck.x, 100.0, accuracy: 1e-9)
        XCTAssertEqual(nanPuck.y, 80.0, accuracy: 1e-9)

        XCTAssertEqual(SlidePadMath.label(forSpeedX: .nan, speedY: .infinity), "Stopped")
    }

    func testLabelsAndNudges() {
        XCTAssertEqual(SlidePadMath.label(forSpeedX: -0.25, speedY: 0.0), "Right 25")
        XCTAssertEqual(SlidePadMath.label(forSpeedX: 0.25, speedY: 0.0), "Left 25")
        XCTAssertEqual(SlidePadMath.label(forSpeedX: 0.0, speedY: 0.5), "Up 50")
        XCTAssertEqual(SlidePadMath.label(forSpeedX: 0.0, speedY: -0.3), "Down 30")
        XCTAssertEqual(SlidePadMath.label(forSpeedX: 0.4, speedY: 0.4), "Up-left 40")
        XCTAssertEqual(SlidePadMath.label(forSpeedX: -0.6, speedY: -0.2), "Down-right 60")

        let nudgedRight = SlidePadMath.nudged(speedX: 0.0, speedY: 0.0, visualDX: 0.05, visualDY: 0.0)
        XCTAssertEqual(nudgedRight.speedX, -0.05, accuracy: 1e-9)
        XCTAssertEqual(nudgedRight.speedY, 0.0, accuracy: 1e-9)

        let nudgedUp = SlidePadMath.nudged(speedX: -0.98, speedY: 0.98, visualDX: 0.05, visualDY: 0.05)
        XCTAssertEqual(nudgedUp.speedX, -1.0, accuracy: 1e-9)
        XCTAssertEqual(nudgedUp.speedY, 1.0, accuracy: 1e-9)
    }
}

final class SlidePadTapTrackerTests: XCTestCase {
    func testSmallWobbleIsATapNotADrag() {
        XCTAssertFalse(SlidePadTapTracker.isDrag(translationX: 3, translationY: -4))
        XCTAssertFalse(SlidePadTapTracker.isDrag(translationX: 5, translationY: 5))
        XCTAssertTrue(SlidePadTapTracker.isDrag(translationX: 8, translationY: 0))
        XCTAssertFalse(SlidePadTapTracker.isDrag(translationX: .nan, translationY: 40))
    }

    func testTwoQuickNearbyTapsAreADoubleTap() {
        var tracker = SlidePadTapTracker()
        XCTAssertFalse(tracker.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 10.0))
        XCTAssertTrue(tracker.registerRelease(x: 106, y: 84, translationX: 0, translationY: 0, time: 10.25))
        // A third tap starts a fresh pair rather than chaining.
        XCTAssertFalse(tracker.registerRelease(x: 106, y: 84, translationX: 0, translationY: 0, time: 10.4))
    }

    func testSlowOrDistantTapsAreNotADoubleTap() {
        var slow = SlidePadTapTracker()
        XCTAssertFalse(slow.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 1.0))
        XCTAssertFalse(slow.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 1.4))

        var far = SlidePadTapTracker()
        XCTAssertFalse(far.registerRelease(x: 20, y: 20, translationX: 0, translationY: 0, time: 1.0))
        XCTAssertFalse(far.registerRelease(x: 120, y: 20, translationX: 0, translationY: 0, time: 1.1))
    }

    func testDragBetweenTapsBreaksTheDoubleTap() {
        var tracker = SlidePadTapTracker()
        XCTAssertFalse(tracker.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 1.0))
        tracker.touchBegan()
        XCTAssertFalse(tracker.registerRelease(x: 100, y: 80, translationX: 20, translationY: 0, time: 1.1))
        tracker.touchBegan()
        XCTAssertFalse(tracker.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 1.2))
    }

    func testDragThatReturnsNearItsStartIsStillADrag() {
        var tracker = SlidePadTapTracker()
        tracker.touchBegan()
        XCTAssertFalse(tracker.registerRelease(x: 100, y: 80, translationX: 0, translationY: 0, time: 1.0))
        // Second touch travels 30pt out, then comes back to 2pt from where it started.
        tracker.touchBegan()
        XCTAssertFalse(tracker.touchMoved(translationX: 4, translationY: 0))
        XCTAssertTrue(tracker.touchMoved(translationX: 30, translationY: 0))
        XCTAssertTrue(tracker.touchMoved(translationX: 2, translationY: 0))
        // Ending within the slop must not count as the second tap of a double-tap.
        XCTAssertFalse(tracker.registerRelease(x: 102, y: 80, translationX: 2, translationY: 0, time: 1.2))
        // The drag also cleared the pending tap, and the next touch starts fresh as a tap.
        tracker.touchBegan()
        XCTAssertFalse(tracker.currentTouchIsDrag)
        XCTAssertFalse(tracker.registerRelease(x: 102, y: 80, translationX: 0, translationY: 0, time: 1.3))
    }

    func testDragLatchSurvivesUntilNextTouchBegins() {
        // The view may clear its own touch state before onEnded; the latch must not depend on it.
        var tracker = SlidePadTapTracker()
        tracker.touchBegan()
        tracker.touchMoved(translationX: 0, translationY: 12)
        XCTAssertTrue(tracker.currentTouchIsDrag)
        XCTAssertFalse(tracker.registerRelease(x: 50, y: 50, translationX: 0, translationY: 1, time: 2.0))
        tracker.touchBegan()
        XCTAssertFalse(tracker.currentTouchIsDrag)
    }

    func testSameVelocityTolerance() {
        XCTAssertTrue(SlidePadMath.isSameVelocity((0.25, 0), (0.2500001, 0)))
        XCTAssertFalse(SlidePadMath.isSameVelocity((0.25, 0), (0.25, 0.01)))
    }
}
