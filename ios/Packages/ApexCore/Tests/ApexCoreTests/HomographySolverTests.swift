import XCTest
import simd
@testable import ApexCore

final class HomographySolverTests: XCTestCase {
    private let unitCorners: [SIMD2<Float>] = [
        SIMD2(0, 0),
        SIMD2(1, 0),
        SIMD2(1, 1),
        SIMD2(0, 1)
    ]

    func testIdentityUnitSquare() throws {
        let quad = [
            NormalizedPoint(x: 0, y: 0),
            NormalizedPoint(x: 1, y: 0),
            NormalizedPoint(x: 1, y: 1),
            NormalizedPoint(x: 0, y: 1)
        ]

        let h = try XCTUnwrap(HomographySolver.solve(quad: quad))
        for (i, uv) in unitCorners.enumerated() {
            let projected = try XCTUnwrap(HomographySolver.project(uv, using: h.unitToQuad))
            XCTAssertEqual(projected.x, Float(quad[i].x), accuracy: 1e-5)
            XCTAssertEqual(projected.y, Float(quad[i].y), accuracy: 1e-5)

            let inverted = try XCTUnwrap(HomographySolver.project(projected, using: h.quadToUnit))
            XCTAssertEqual(inverted.x, uv.x, accuracy: 1e-5)
            XCTAssertEqual(inverted.y, uv.y, accuracy: 1e-5)
        }
    }

    func testProjectiveTrapezoidMapsAllCornersAndInverseMatchesIdentity() throws {
        let quad = [
            NormalizedPoint(x: 0.25, y: 0.15),
            NormalizedPoint(x: 0.72, y: 0.22),
            NormalizedPoint(x: 0.88, y: 0.84),
            NormalizedPoint(x: 0.12, y: 0.78)
        ]

        let h = try XCTUnwrap(HomographySolver.solve(quad: quad))

        for (i, uv) in unitCorners.enumerated() {
            let canvasPt = try XCTUnwrap(HomographySolver.project(uv, using: h.unitToQuad))
            XCTAssertEqual(canvasPt.x, Float(quad[i].x), accuracy: 1e-5)
            XCTAssertEqual(canvasPt.y, Float(quad[i].y), accuracy: 1e-5)

            let recoveredUV = try XCTUnwrap(HomographySolver.project(canvasPt, using: h.quadToUnit))
            XCTAssertEqual(recoveredUV.x, uv.x, accuracy: 1e-5)
            XCTAssertEqual(recoveredUV.y, uv.y, accuracy: 1e-5)
        }

        // Check interior point round-trip
        let interior = SIMD2<Float>(0.37, 0.63)
        let mapped = try XCTUnwrap(HomographySolver.project(interior, using: h.unitToQuad))
        let back = try XCTUnwrap(HomographySolver.project(mapped, using: h.quadToUnit))
        XCTAssertEqual(back.x, interior.x, accuracy: 1e-5)
        XCTAssertEqual(back.y, interior.y, accuracy: 1e-5)
    }

    func testAllRealPresetQuadsSolveAccurately() throws {
        let presetsDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("lazylighting/presets")

        for name in ["preset-design-box.mapping.json", "preset-holiday-house.mapping.json"] {
            let data = try Data(contentsOf: presetsDir.appendingPathComponent(name))
            let doc = try PresetLoader.decode(from: data)

            for warp in doc.mapping.warpViews {
                let h = try XCTUnwrap(HomographySolver.solve(quad: warp.points))
                for (i, uv) in unitCorners.enumerated() {
                    let pt = try XCTUnwrap(HomographySolver.project(uv, using: h.unitToQuad))
                    XCTAssertEqual(pt.x, Float(warp.points[i].x), accuracy: 1e-4)
                    XCTAssertEqual(pt.y, Float(warp.points[i].y), accuracy: 1e-4)
                }
            }
        }
    }

    func testDegenerateAndConcaveQuadsReturnNil() {
        // Too few points
        XCTAssertNil(HomographySolver.solve(quad: [
            NormalizedPoint(x: 0, y: 0),
            NormalizedPoint(x: 1, y: 0),
            NormalizedPoint(x: 1, y: 1)
        ]))

        // Collinear points
        XCTAssertNil(HomographySolver.solve(quad: [
            NormalizedPoint(x: 0.1, y: 0.1),
            NormalizedPoint(x: 0.4, y: 0.4),
            NormalizedPoint(x: 0.7, y: 0.7),
            NormalizedPoint(x: 0.9, y: 0.9)
        ]))

        // Bowtie / self-intersecting quad
        XCTAssertNil(HomographySolver.solve(quad: [
            NormalizedPoint(x: 0.1, y: 0.1),
            NormalizedPoint(x: 0.9, y: 0.9),
            NormalizedPoint(x: 0.9, y: 0.1),
            NormalizedPoint(x: 0.1, y: 0.9)
        ]))
    }
}
