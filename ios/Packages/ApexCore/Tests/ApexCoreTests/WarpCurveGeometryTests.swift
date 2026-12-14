import XCTest
import simd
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

        // A single sharp point makes a pentagon: a planar cutout, not the Coons grid.
        XCTAssertTrue(WarpMeshBuilder.usesPlanarCutout(warp))
        let planar = WarpMeshBuilder.buildTriangleMesh(for: warp, subdivisions: 8)
        XCTAssertEqual(planar.count % 3, 0)
        XCTAssertTrue(planar.allSatisfy { $0.shape.y == 1 })
        XCTAssertEqual(WarpMeshBuilder.coonsTriangleMesh(for: warp, subdivisions: 8).count, 8 * 8 * 6)
    }

    // MARK: - Planar cutout for sharp Add Point polygons

    /// Hexagon on a 0.1...0.9 x 0.2...0.8 box: quad corners are the four shoulders, the left and
    /// right tips are Add Point vertices.
    private func hexagonWarp() -> WarpView {
        var warp = WarpView(
            warpID: "hex",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.3, y: 0.2),
                NormalizedPoint(x: 0.7, y: 0.2),
                NormalizedPoint(x: 0.7, y: 0.8),
                NormalizedPoint(x: 0.3, y: 0.8)
            ]
        )
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "right", side: 1, position: NormalizedPoint(x: 0.9, y: 0.5)),
            WarpEdgeControlPoint(id: "left", side: 3, position: NormalizedPoint(x: 0.1, y: 0.5))
        ])
        return warp
    }

    private func uv(at point: SIMD2<Float>, in verts: [WarpMeshVertex]) -> SIMD2<Float>? {
        verts.first { simd_distance($0.position, point) < 1e-5 }?.uv
    }

    private func signedArea(_ verts: [WarpMeshVertex]) -> [Float] {
        stride(from: 0, to: verts.count, by: 3).map { i in
            let a = verts[i].position, b = verts[i + 1].position, c = verts[i + 2].position
            return ((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)) / 2
        }
    }

    func testHexagonUsesPlanarBoundingBoxUVsInsteadOfPinchingCropCornersOntoShoulders() throws {
        let verts = WarpMeshBuilder.buildTriangleMesh(for: hexagonWarp())
        XCTAssertEqual(verts.count % 3, 0)

        let shoulder = try XCTUnwrap(uv(at: SIMD2(0.3, 0.2), in: verts))
        XCTAssertEqual(shoulder.x, 0.25, accuracy: 1e-5, "Shoulder sits a quarter into the crop, not at its corner")
        XCTAssertEqual(shoulder.y, 0.0, accuracy: 1e-5)
        let leftTip = try XCTUnwrap(uv(at: SIMD2(0.1, 0.5), in: verts))
        XCTAssertEqual(leftTip.x, 0.0, accuracy: 1e-5)
        XCTAssertEqual(leftTip.y, 0.5, accuracy: 1e-5)
        let rightTip = try XCTUnwrap(uv(at: SIMD2(0.9, 0.5), in: verts))
        XCTAssertEqual(rightTip.x, 1.0, accuracy: 1e-5)

        let areas = signedArea(verts)
        XCTAssertEqual(abs(areas.reduce(0, +)), 0.36, accuracy: 1e-5, "Triangles tile the hexagon exactly")
        XCTAssertTrue(areas.allSatisfy { $0 > 0 } || areas.allSatisfy { $0 < 0 }, "No folded triangles")
    }

    func testPlanarUVsHonorFlipAndRotate() throws {
        var warp = hexagonWarp()
        var g = warp.shapeGeometry
        g.uvFlipH = true
        warp.shapeGeometry = g
        let flipped = try XCTUnwrap(uv(at: SIMD2(0.3, 0.2), in: WarpMeshBuilder.buildTriangleMesh(for: warp)))
        XCTAssertEqual(flipped.x, 0.75, accuracy: 1e-5)
        XCTAssertEqual(flipped.y, 0.0, accuracy: 1e-5)

        g.uvFlipH = false
        g.uvRotationQuarterTurns = 1
        warp.shapeGeometry = g
        let rotated = try XCTUnwrap(uv(at: SIMD2(0.3, 0.2), in: WarpMeshBuilder.buildTriangleMesh(for: warp)))
        let expected = WarpMeshBuilder.transformUV(SIMD2(0.25, 0.0), geometry: g)
        XCTAssertEqual(rotated.x, expected.x, accuracy: 1e-5)
        XCTAssertEqual(rotated.y, expected.y, accuracy: 1e-5)
    }

    func testConcavePolygonTriangulatesInsideItsOutline() {
        var warp = unitSquareWarp()
        // Top edge pushed down into a notch: a concave pentagon of area 0.36 - 0.09.
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "notch", side: 0, position: NormalizedPoint(x: 0.5, y: 0.5))
        ])
        let verts = WarpMeshBuilder.buildTriangleMesh(for: warp)
        XCTAssertEqual(verts.count % 3, 0)
        let areas = signedArea(verts)
        XCTAssertEqual(abs(areas.reduce(0, +)), 0.27, accuracy: 1e-5)
        XCTAssertTrue(areas.allSatisfy { $0 > 0 } || areas.allSatisfy { $0 < 0 })
        let outline = WarpMeshBuilder.outlinePolyline(for: warp)
        for i in stride(from: 0, to: verts.count, by: 3) {
            let c = (verts[i].position + verts[i + 1].position + verts[i + 2].position) / 3
            XCTAssertTrue(WarpMeshBuilder.pointInPolygon(NormalizedPoint(x: Double(c.x), y: Double(c.y)), polygon: outline))
        }
    }

    /// Planar UVs span the bounding box, so the shader can't read glow distance from them. Each
    /// cutout vertex carries its distance to the polygon outline instead, in box units.
    func testCutoutVerticesCarryDistanceToTheOutlineForBorderGlow() throws {
        let verts = WarpMeshBuilder.buildTriangleMesh(for: hexagonWarp())
        XCTAssertTrue(verts.allSatisfy { $0.shape.y == 1 })

        // Every hexagon corner, including the shoulders that sit inside the box, is on the outline.
        for corner: SIMD2<Float> in [SIMD2(0.3, 0.2), SIMD2(0.9, 0.5), SIMD2(0.1, 0.5)] {
            let v = try XCTUnwrap(verts.first { simd_distance($0.position, corner) < 1e-5 })
            XCTAssertEqual(v.shape.x, 0, accuracy: 1e-5)
        }
        // Vertices along the slanted upper-left edge are on the outline even though their planar
        // UVs sit well inside the box (the old UV-based glow left these edges dark).
        let a = SIMD2<Float>(0.1, 0.5), b = SIMD2<Float>(0.3, 0.2)
        let onSlantedEdge = verts.filter { v in
            let t = simd_dot(v.position - a, b - a) / simd_length_squared(b - a)
            return t > 0.2 && t < 0.8 && simd_distance(v.position, a + (b - a) * t) < 1e-5
        }
        XCTAssertFalse(onSlantedEdge.isEmpty)
        for v in onSlantedEdge {
            XCTAssertEqual(v.shape.x, 0, accuracy: 1e-4)
        }
        XCTAssertTrue(onSlantedEdge.contains { min($0.uv.x, $0.uv.y) > 0.1 })

        // Interior vertices exist; the hexagon's deepest point is ~0.45 box units from its outline.
        XCTAssertGreaterThan(verts.map(\.shape.x).max() ?? 0, 0.35)
        XCTAssertLessThanOrEqual(verts.map(\.shape.x).max() ?? 1, 0.5)

        // Distance is in box units: for the box-centred point straight above the centre, the top edge is nearest.
        let nearTop = try XCTUnwrap(verts.min { simd_distance($0.position, SIMD2(0.5, 0.26)) < simd_distance($1.position, SIMD2(0.5, 0.26)) })
        let expected = (nearTop.position.y - 0.2) / 0.6
        XCTAssertEqual(nearTop.shape.x, expected, accuracy: 1e-4)
    }

    func testCurvedBendAndUVOnlyQuadsKeepCoonsPatch() {
        var bent = unitSquareWarp()
        bent.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "arch", side: 0, position: NormalizedPoint(x: 0.5, y: 0.0), curve: 0.75)
        ])
        XCTAssertNil(WarpMeshBuilder.planarCutoutMesh(for: bent))
        XCTAssertFalse(WarpMeshBuilder.usesPlanarCutout(bent))
        let bentMesh = WarpMeshBuilder.buildTriangleMesh(for: bent, subdivisions: 6)
        XCTAssertEqual(bentMesh.count, 6 * 6 * 6)
        XCTAssertTrue(bentMesh.allSatisfy { $0.shape == .zero }, "Coons glow and rounding still come from UVs")

        var flippedQuad = unitSquareWarp()
        flippedQuad.shapeGeometry = WarpShapeGeometry(uvFlipV: true)
        XCTAssertNil(WarpMeshBuilder.planarCutoutMesh(for: flippedQuad))
        XCTAssertEqual(WarpMeshBuilder.buildTriangleMesh(for: flippedQuad, subdivisions: 6).count, 6 * 6 * 6)
    }

    func testSelfIntersectingOutlineFallsBackToCoonsPatch() {
        var warp = unitSquareWarp()
        // Top point dragged below the bottom edge so the outline crosses itself.
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "cross", side: 0, position: NormalizedPoint(x: 0.5, y: 0.95))
        ])
        XCTAssertNil(WarpMeshBuilder.planarCutoutMesh(for: warp))
        XCTAssertEqual(WarpMeshBuilder.buildTriangleMesh(for: warp, subdivisions: 6).count, 6 * 6 * 6)
    }

    func testCollinearAddPointStillTriangulates() {
        var warp = unitSquareWarp()
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "flat", side: 0, position: NormalizedPoint(x: 0.5, y: 0.2))
        ])
        XCTAssertTrue(WarpMeshBuilder.usesPlanarCutout(warp))
        let verts = WarpMeshBuilder.buildTriangleMesh(for: warp)
        XCTAssertEqual(verts.count % 3, 0)
        let areas = signedArea(verts)
        XCTAssertEqual(abs(areas.reduce(0, +)), 0.36, accuracy: 1e-5)
        XCTAssertTrue(areas.allSatisfy { $0 > 0 } || areas.allSatisfy { $0 < 0 })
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
