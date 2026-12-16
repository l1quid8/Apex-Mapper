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

    func testSplitClipsShareHorizontalAutomationRowsWithoutDuplication() throws {
        let opacity = ClipParamLane(id: "l-op", slotID: "s1", param: .opacity, keyframes: [
            ParamKeyframe(id: "a", time: 0, value: 0, bend: 0.6),
            ParamKeyframe(id: "b", time: 1, value: 1)
        ])
        let kaleido = ClipParamLane(
            id: "l-fx",
            slotID: "s1",
            param: .opacity,
            effect: EffectCurveTarget(kind: .kaleido, key: "slices"),
            keyframes: [
                ParamKeyframe(id: "c", time: 0, value: 0, bend: -0.4),
                ParamKeyframe(id: "d", time: 0.5, value: 1, bend: 0.4),
                ParamKeyframe(id: "e", time: 1, value: 0)
            ]
        )
        var clip = ShowClip(id: "clip-1", sceneID: "scene-1", durationTicks: 1_800)
        clip.paramLanes = [opacity, kaleido]
        var show = ShowSection(
            activeSceneID: "scene-1",
            scenes: [ShowScene(id: "scene-1", name: "Scene 1")],
            clips: [clip]
        )

        // Split at 0.7 s (420 ticks), shorter than the old 80pt minimum tile width at pps = 56.
        let (left, right) = try ShowTimelineEngine.splitClip(at: 420, rightClipID: "clip-2", in: &show)
        let models = ShowTimelineEngine.clipIntervals(for: show.clips).map { interval in
            TimelineClipModel(
                id: interval.clip.id,
                sceneID: interval.clip.sceneID,
                startTicks: interval.startTicks,
                durationTicks: interval.clip.durationTicks,
                sourceStartTicks: interval.clip.sourceStartTicks,
                paramLanes: interval.clip.paramLanes
            )
        }

        let rows = ShowTimelineMath.automationRows(for: models)
        XCTAssertEqual(rows.count, 2, "Splitting must keep each curve on one shared row instead of duplicating rows")
        XCTAssertEqual(rows[0].entries.map(\.clip.id), [left.id, right.id])
        XCTAssertEqual(rows[1].entries.map(\.clip.id), [left.id, right.id])

        // Exact geometry: left tile ends right at the playhead and right tile starts there.
        let pps: CGFloat = 56
        let inset: CGFloat = 36
        let cutX = ShowTimelineMath.x(forTicks: 420, pointsPerSecond: pps, leadingInset: inset)
        let leftX = ShowTimelineMath.x(forTicks: models[0].startTicks, pointsPerSecond: pps, leadingInset: inset)
        let leftW = ShowTimelineMath.automationTileWidth(forTicks: models[0].durationTicks, pointsPerSecond: pps)
        let rightX = ShowTimelineMath.x(forTicks: models[1].startTicks, pointsPerSecond: pps, leadingInset: inset)
        let rightW = ShowTimelineMath.automationTileWidth(forTicks: models[1].durationTicks, pointsPerSecond: pps)
        XCTAssertEqual(leftX + leftW, cutX, accuracy: 1e-6)
        XCTAssertEqual(rightX, cutX, accuracy: 1e-6)
        XCTAssertEqual(leftW + rightW, ShowTimelineMath.width(forTicks: 1_800, pointsPerSecond: pps), accuracy: 1e-6)

        // Both halves meet at the exact same curve value across the cut.
        XCTAssertEqual(rows[0].entries[0].lane.evaluate(at: 1), rows[0].entries[1].lane.evaluate(at: 0), accuracy: 1e-12)
        XCTAssertEqual(rows[1].entries[0].lane.evaluate(at: 1), rows[1].entries[1].lane.evaluate(at: 0), accuracy: 1e-12)
    }

    func testSameParamOnTwoSlotsInOneClipGetsSeparateRows() {
        let clip = TimelineClipModel(
            id: "c1",
            sceneID: "s1",
            startTicks: 0,
            durationTicks: 1_800,
            sourceStartTicks: 0,
            paramLanes: [
                ClipParamLane(id: "l1", slotID: "slot-a", param: .opacity, keyframes: [
                    ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 1, value: 1)
                ]),
                ClipParamLane(id: "l2", slotID: "slot-b", param: .opacity, keyframes: [
                    ParamKeyframe(time: 0, value: 1), ParamKeyframe(time: 1, value: 0)
                ])
            ]
        )
        let rows = ShowTimelineMath.automationRows(for: [clip])
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0].entries.map(\.lane.id), ["l1"])
        XCTAssertEqual(rows[1].entries.map(\.lane.id), ["l2"])
    }

    func testClampedNodeXKeepsEndpointSquaresInsideTile() {
        XCTAssertEqual(TimelineCurveBendUI.clampedNodeX(0, dotSize: 8, width: 40), 4, accuracy: 1e-6)
        XCTAssertEqual(TimelineCurveBendUI.clampedNodeX(40, dotSize: 8, width: 40), 36, accuracy: 1e-6)
        XCTAssertEqual(TimelineCurveBendUI.clampedNodeX(20, dotSize: 8, width: 40), 20, accuracy: 1e-6)
        XCTAssertEqual(TimelineCurveBendUI.clampedNodeX(0, dotSize: 12, width: 6), 3, accuracy: 1e-6)
    }
}
