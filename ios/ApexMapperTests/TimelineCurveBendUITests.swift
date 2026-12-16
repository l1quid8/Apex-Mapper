import XCTest
import ApexCore
@testable import ApexMapper

final class TimelineCurveBendUITests: XCTestCase {
    func testHandleSitsOnBentMidpointAndDragRoundTrips() {
        for bend in [-1.0, -0.4, 0.0, 0.25, 1.0] {
            let a = ParamKeyframe(id: "a", time: 0.2, value: 0.1, bend: bend)
            let b = ParamKeyframe(id: "b", time: 0.6, value: 0.9)
            let mid = TimelineCurveBendUI.handlePoint(a, b)
            XCTAssertEqual(mid.time, 0.4, accuracy: 1e-9)
            XCTAssertEqual(mid.value, 0.1 + 0.8 * (0.5 + CurveBend.midRange * bend), accuracy: 1e-9)
            // Dragging the handle to where it already is keeps the bend.
            XCTAssertEqual(TimelineCurveBendUI.bend(a, b, draggedTo: mid.value), bend, accuracy: 1e-9)
        }
    }

    func testGrabbingOffCentreDoesNotMoveTheCurve() {
        for bend in [-0.6, 0.0, 0.35] {
            let a = ParamKeyframe(id: "a", time: 0, value: 0.2, bend: bend)
            let b = ParamKeyframe(id: "b", time: 1, value: 0.8)
            // 10pt off-centre on the 74pt tile, above and below the handle.
            for miss in [-10.0 / 74, 10.0 / 74] {
                let start = TimelineCurveBendUI.handlePoint(a, b).value + miss
                let grab = TimelineCurveBendUI.grabOffset(a, b, grabbedAt: start)
                XCTAssertEqual(TimelineCurveBendUI.bend(a, b, draggedTo: start + grab), bend, accuracy: 1e-9)
                // The handle then follows the finger by exactly the distance it moves.
                let moved = TimelineCurveBendUI.bend(a, b, draggedTo: start + 0.05 + grab)
                let after = ParamKeyframe(id: "a", time: 0, value: 0.2, bend: moved)
                XCTAssertEqual(
                    TimelineCurveBendUI.handlePoint(after, b).value,
                    TimelineCurveBendUI.handlePoint(a, b).value + 0.05,
                    accuracy: 1e-9
                )
            }
        }
    }

    func testDragPastTheEndsClamps() {
        let a = ParamKeyframe(id: "a", time: 0, value: 0.2)
        let b = ParamKeyframe(id: "b", time: 1, value: 0.8)
        XCTAssertEqual(TimelineCurveBendUI.bend(a, b, draggedTo: 5), 1, accuracy: 1e-9)
        XCTAssertEqual(TimelineCurveBendUI.bend(a, b, draggedTo: -5), -1, accuracy: 1e-9)
    }

    func testFlatSegmentsHaveNoHandle() {
        let a = ParamKeyframe(time: 0, value: 0.5)
        XCTAssertTrue(TimelineCurveBendUI.isFlat(a, ParamKeyframe(time: 1, value: 0.505)))
        XCTAssertFalse(TimelineCurveBendUI.isFlat(a, ParamKeyframe(time: 1, value: 0.52)))
    }

    func testAccessibilityValueAndStepping() {
        XCTAssertEqual(TimelineCurveBendUI.accessibilityValue(forBend: 0), "Straight")
        XCTAssertEqual(TimelineCurveBendUI.accessibilityValue(forBend: 0.4), "+40%")
        XCTAssertEqual(TimelineCurveBendUI.accessibilityValue(forBend: -0.25), "-25%")
        var bend = 0.0
        for _ in 0..<3 { bend = TimelineCurveBendUI.steppedBend(bend, by: 0.1) }
        for _ in 0..<3 { bend = TimelineCurveBendUI.steppedBend(bend, by: -0.1) }
        XCTAssertEqual(bend, 0)
        XCTAssertEqual(TimelineCurveBendUI.steppedBend(0.95, by: 0.1), 1)
    }

    func testCurvePointsSampleOnlyBentSegments() {
        let lane = ClipParamLane(slotID: "s", param: .opacity, keyframes: [
            ParamKeyframe(id: "a", time: 0, value: 0, bend: 0.5),
            ParamKeyframe(id: "b", time: 0.5, value: 1),
            ParamKeyframe(id: "c", time: 1, value: 0)
        ])
        let points = TimelineCurveBendUI.curvePoints(lane)
        XCTAssertGreaterThan(points.count, 3)
        XCTAssertEqual(points.first?.time ?? -1, 0, accuracy: 1e-9)
        XCTAssertEqual(points.last?.time ?? -1, 1, accuracy: 1e-9)
        XCTAssertEqual(points.last?.value ?? -1, 0, accuracy: 1e-9)
        // Every point follows the lane's own evaluation.
        for point in points {
            XCTAssertEqual(point.value, lane.evaluate(at: point.time), accuracy: 1e-6)
        }
        let straight = ClipParamLane(slotID: "s", param: .opacity, keyframes: [
            ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 1, value: 1)
        ])
        XCTAssertEqual(TimelineCurveBendUI.curvePoints(straight).count, 2)
    }
}
