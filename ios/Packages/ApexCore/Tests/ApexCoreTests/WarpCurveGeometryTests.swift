import XCTest
@testable import ApexCore

final class WarpCurveGeometryTests: XCTestCase {
    private func unitSquareWarp() -> WarpView {
        WarpView(
            warpID: "w1",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.2, y: 0.2),
                NormalizedPoint(x: 0.8, y: 0.2),
                NormalizedPoint(x: 0.8, y: 0.8),
                NormalizedPoint(x: 0.2, y: 0.8)
            ]
        )
    }

    func testShapeGeometryRoundTripsThroughWarpViewExtraFields() throws {
        var warp = unitSquareWarp()
        let pt = WarpEdgeControlPoint(
            id: "pt-top",
            side: 0,
            position: NormalizedPoint(x: 0.5, y: 0.05),
            curve: 0.85,
            inHandleOffset: NormalizedPoint(x: -0.18, y: 0.0),
            outHandleOffset: NormalizedPoint(x: 0.18, y: 0.0)
        )
        warp.shapeGeometry = WarpShapeGeometry(
            edgePoints: [pt],
            roundedCorners: [true, false, true, false],
            circleEdgesMode: false,
            uvRotationQuarterTurns: 1,
            uvFlipH: true,
            uvFlipV: false
        )

        let data = try JSONEncoder().encode(warp)
        let decoded = try JSONDecoder().decode(WarpView.self, from: data)
        XCTAssertEqual(decoded.shapeGeometry.edgePoints, [pt])
        XCTAssertEqual(decoded.shapeGeometry.roundedCorners, [true, false, true, false])
        XCTAssertEqual(decoded.shapeGeometry.uvRotationQuarterTurns, 1)
        XCTAssertTrue(decoded.shapeGeometry.uvFlipH)
        XCTAssertFalse(decoded.shapeGeometry.uvFlipV)
        XCTAssertTrue(decoded.needsMeshWarp)
    }

    func testCoonsPatchInterpolatesCornersAndCurvedArchMidpoint() {
        var warp = unitSquareWarp()
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(
                id: "arch",
                side: 0,
                position: NormalizedPoint(x: 0.5, y: 0.0),
                curve: 0.75
            )
        ])

        let g = warp.shapeGeometry
        // Corners match exactly
        let p00 = WarpMeshBuilder.evaluateCoonsPatch(u: 0, v: 0, corners: warp.points, geometry: g)
        let p10 = WarpMeshBuilder.evaluateCoonsPatch(u: 1, v: 0, corners: warp.points, geometry: g)
        let p11 = WarpMeshBuilder.evaluateCoonsPatch(u: 1, v: 1, corners: warp.points, geometry: g)
        let p01 = WarpMeshBuilder.evaluateCoonsPatch(u: 0, v: 1, corners: warp.points, geometry: g)
        XCTAssertEqual(p00.x, 0.2, accuracy: 1e-6)
        XCTAssertEqual(p00.y, 0.2, accuracy: 1e-6)
        XCTAssertEqual(p10.x, 0.8, accuracy: 1e-6)
        XCTAssertEqual(p11.y, 0.8, accuracy: 1e-6)
        XCTAssertEqual(p01.x, 0.2, accuracy: 1e-6)

        // Top midpoint reaches the arch apex at (0.5, 0.0)
        let topMid = WarpMeshBuilder.evaluateCoonsPatch(u: 0.5, v: 0.0, corners: warp.points, geometry: g)
        XCTAssertEqual(topMid.x, 0.5, accuracy: 1e-5)
        XCTAssertEqual(topMid.y, 0.0, accuracy: 1e-5)

        // Interior center pulls upward smoothly compared to flat square center (0.5, 0.5)
        let center = WarpMeshBuilder.evaluateCoonsPatch(u: 0.5, v: 0.5, corners: warp.points, geometry: g)
        XCTAssertEqual(center.x, 0.5, accuracy: 1e-5)
        XCTAssertEqual(center.y, 0.4, accuracy: 1e-5)

        // Hit-testing succeeds inside the upward arch above y = 0.2
        XCTAssertTrue(WarpMeshBuilder.hitTest(point: NormalizedPoint(x: 0.5, y: 0.08), warp: warp))
        XCTAssertFalse(WarpMeshBuilder.hitTest(point: NormalizedPoint(x: 0.5, y: -0.05), warp: warp))
    }

    func testSegmentMidpointsAndTriangleMeshGeneration() {
        var warp = unitSquareWarp()
        let baseMidpoints = WarpMeshBuilder.segmentMidpoints(for: warp)
        XCTAssertEqual(baseMidpoints.count, 4)

        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "p1", side: 0, position: NormalizedPoint(x: 0.5, y: 0.1), curve: 0.0)
        ])
        let splitMidpoints = WarpMeshBuilder.segmentMidpoints(for: warp)
        XCTAssertEqual(splitMidpoints.count, 5)

        let verts = WarpMeshBuilder.buildTriangleMesh(for: warp, subdivisions: 8)
        XCTAssertEqual(verts.count, 8 * 8 * 6)
    }

    func testTransformedWarpMovesCornersEdgePointsAndTangentHandlesTogether() {
        var warp = unitSquareWarp()
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(
                id: "b1",
                side: 0,
                position: NormalizedPoint(x: 0.5, y: 0.1),
                curve: 0.6,
                inHandleOffset: NormalizedPoint(x: -0.1, y: 0.0),
                outHandleOffset: NormalizedPoint(x: 0.1, y: 0.0)
            )
        ])
        let shifted = WarpMeshBuilder.transformedWarp(warp) { p in
            NormalizedPoint(x: p.x + 0.15, y: p.y - 0.05)
        }
        XCTAssertEqual(shifted.points[0].x, 0.35, accuracy: 1e-6)
        XCTAssertEqual(shifted.shapeGeometry.edgePoints[0].position.x, 0.65, accuracy: 1e-6)
        XCTAssertEqual(shifted.shapeGeometry.edgePoints[0].position.y, 0.05, accuracy: 1e-6)
        XCTAssertEqual(shifted.shapeGeometry.edgePoints[0].inHandleOffset?.x ?? 0, -0.1, accuracy: 1e-6)
        XCTAssertEqual(shifted.shapeGeometry.edgePoints[0].outHandleOffset?.x ?? 0, 0.1, accuracy: 1e-6)
    }

    func testCornerSnapperAllowsFreeOffCanvasDragWhenClampToCanvasIsFalse() {
        let warp = unitSquareWarp()
        let res = CornerSnapper.snap(
            candidate: NormalizedPoint(x: -0.25, y: -0.18),
            editingWarpID: warp.warpID,
            editingCornerIndex: 0,
            warpViews: [warp],
            canvasRect: .unit,
            threshold: 0.02,
            enabled: true,
            clampToCanvas: false
        )
        XCTAssertEqual(res.point.x, -0.25, accuracy: 1e-6)
        XCTAssertEqual(res.point.y, -0.18, accuracy: 1e-6)
        XCTAssertNil(res.target)
    }
}
