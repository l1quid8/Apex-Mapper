import XCTest
@testable import ApexCore

final class QuadDuplicatorTests: XCTestCase {
    private func quad(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> [NormalizedPoint] {
        [
            NormalizedPoint(x: x, y: y),
            NormalizedPoint(x: x + w, y: y),
            NormalizedPoint(x: x + w, y: y + h),
            NormalizedPoint(x: x, y: y + h)
        ]
    }

    func testInteriorQuadMovesByDefaultOffset() throws {
        let source = quad(0.2, 0.2, 0.3, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source))
        XCTAssertEqual(copy.count, 4)
        for (moved, original) in zip(copy, source) {
            XCTAssertEqual(moved.x, original.x + 0.05, accuracy: 1e-9)
            XCTAssertEqual(moved.y, original.y + 0.05, accuracy: 1e-9)
        }
        XCTAssertNotNil(HomographySolver.solve(quad: copy))
    }

    // Regression: a narrow sliver against the right edge collapsed to two points under a fixed
    // +0.05 clamp, because both of its left corners clamped onto the same coordinate.
    func testNarrowQuadAgainstRightEdgeDoesNotCollapse() throws {
        let source = [
            NormalizedPoint(x: 0.98, y: 0.20),
            NormalizedPoint(x: 1.00, y: 0.20),
            NormalizedPoint(x: 1.00, y: 1.00),
            NormalizedPoint(x: 0.98, y: 1.00)
        ]
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source))
        let distinct = Set(copy.map { "\($0.x),\($0.y)" })
        XCTAssertEqual(distinct.count, 4)
        XCTAssertNotNil(HomographySolver.solve(quad: copy))
    }

    // Regression: a quad pinned to the right and bottom edges used to clamp back onto itself.
    func testQuadPinnedToBottomRightCornerStillMoves() throws {
        let source = quad(0.7, 0.7, 0.3, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        let travelled = zip(copy, source).map { $0.distance(to: $1) }.max() ?? 0
        XCTAssertGreaterThan(travelled, 1e-6)
        XCTAssertNotNil(HomographySolver.solve(quad: copy))
    }

    // Regression: a full-canvas quad cannot shift outward, so the naive copy collapsed.
    func testFullCanvasQuadFallsBackToSmallerOffset() throws {
        let source = quad(0.0, 0.0, 1.0, 1.0)
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        XCTAssertNotNil(HomographySolver.solve(quad: copy))
    }

    func testCopyStaysInsideCanvas() throws {
        let source = quad(0.75, 0.05, 0.25, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source))
        for point in copy {
            XCTAssertGreaterThanOrEqual(point.x, 0.0)
            XCTAssertLessThanOrEqual(point.x, 1.0)
            XCTAssertGreaterThanOrEqual(point.y, 0.0)
            XCTAssertLessThanOrEqual(point.y, 1.0)
        }
    }

    func testHonoursCustomCanvasRect() throws {
        let canvas = NormalizedRect(x: 0.25, y: 0.25, w: 0.5, h: 0.5)
        let source = quad(0.3, 0.3, 0.4, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.nudgedCopy(of: source, canvasRect: canvas))
        for point in copy {
            XCTAssertGreaterThanOrEqual(point.x, canvas.minX)
            XCTAssertLessThanOrEqual(point.x, canvas.maxX)
            XCTAssertGreaterThanOrEqual(point.y, canvas.minY)
            XCTAssertLessThanOrEqual(point.y, canvas.maxY)
        }
    }

    func testNonQuadPointCountReturnsNil() {
        XCTAssertNil(QuadDuplicator.nudgedCopy(of: []))
        XCTAssertNil(QuadDuplicator.nudgedCopy(of: [
            NormalizedPoint(x: 0.1, y: 0.1),
            NormalizedPoint(x: 0.5, y: 0.1),
            NormalizedPoint(x: 0.5, y: 0.5)
        ]))
    }
}
