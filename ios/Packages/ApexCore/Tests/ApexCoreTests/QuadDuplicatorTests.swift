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

    /// Edge lengths in order, so a test can prove the copy kept its exact shape and size.
    private func edgeLengths(_ points: [NormalizedPoint]) -> [Double] {
        (0..<4).map { points[$0].distance(to: points[($0 + 1) % 4]) }
    }

    private func assertPreservesShape(
        _ copy: [NormalizedPoint],
        _ source: [NormalizedPoint],
        accuracy: Double = 1e-9,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(copy.count, source.count, file: file, line: line)
        XCTAssertNotEqual(copy, source, file: file, line: line)
        guard let first = copy.first, let start = source.first else { return }
        let dx = first.x - start.x
        let dy = first.y - start.y
        for (moved, original) in zip(copy, source) {
            XCTAssertEqual(moved.x - original.x, dx, accuracy: accuracy, file: file, line: line)
            XCTAssertEqual(moved.y - original.y, dy, accuracy: accuracy, file: file, line: line)
        }
    }

    private func assertInsideCanvas(
        _ points: [NormalizedPoint],
        _ canvas: NormalizedRect = .unit,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        for point in points {
            XCTAssertGreaterThanOrEqual(point.x, canvas.minX, file: file, line: line)
            XCTAssertLessThanOrEqual(point.x, canvas.maxX, file: file, line: line)
            XCTAssertGreaterThanOrEqual(point.y, canvas.minY, file: file, line: line)
            XCTAssertLessThanOrEqual(point.y, canvas.maxY, file: file, line: line)
        }
    }

    private func assertSolvable(
        _ points: [NormalizedPoint],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertNotNil(HomographySolver.solve(quad: points), "Copy is not a solvable quad", file: file, line: line)
    }

    // MARK: - Interior quads keep their shape

    func testInteriorQuadMovesByDefaultStepAndKeepsShape() throws {
        let source = quad(0.2, 0.2, 0.3, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertEqual(copy.count, 4)
        for (moved, original) in zip(copy, source) {
            XCTAssertEqual(moved.x, original.x + 0.05, accuracy: 1e-9)
            XCTAssertEqual(moved.y, original.y + 0.05, accuracy: 1e-9)
        }
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
    }

    func testCopyStaysInsideCanvas() throws {
        let source = quad(0.75, 0.05, 0.25, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertInsideCanvas(copy)
        assertPreservesShape(copy, source)
        assertSolvable(copy)
    }

    func testHonoursCustomCanvasRect() throws {
        let canvas = NormalizedRect(x: 0.25, y: 0.25, w: 0.5, h: 0.5)
        let source = quad(0.3, 0.3, 0.4, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source, canvasRect: canvas))
        assertInsideCanvas(copy, canvas)
        assertPreservesShape(copy, source)
        assertSolvable(copy)
    }

    func testTranslationToFractionalCanvasEdgeCanBeDuplicatedAgain() throws {
        let canvas = NormalizedRect(x: 0.001, y: 0, w: 0.5, h: 1)
        let source = quad(0.009, 0, 0.492, 1)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source, canvasRect: canvas))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy, canvas)
        let next = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: copy, canvasRect: canvas))
        assertPreservesShape(next, copy)
        assertInsideCanvas(next, canvas)
    }

    // MARK: - Edge slivers (regression: per-corner clamping crushed these)

    // A 0.051-wide quad against the right edge used to be clamped into a 0.001-wide hairline
    // instead of trying the other direction. The copy must keep its width.
    func testNarrowSliverAgainstRightEdgeKeepsWidth() throws {
        let source = quad(0.949, 0.2, 0.051, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)

        let width = copy[1].x - copy[0].x
        XCTAssertEqual(width, 0.051, accuracy: 1e-9)
        // It must have gone left, since right is blocked.
        XCTAssertLessThan(copy[0].x, source[0].x)
    }

    func testNarrowQuadAgainstRightEdgeDoesNotCollapse() throws {
        let source = [
            NormalizedPoint(x: 0.98, y: 0.20),
            NormalizedPoint(x: 1.00, y: 0.20),
            NormalizedPoint(x: 1.00, y: 1.00),
            NormalizedPoint(x: 0.98, y: 1.00)
        ]
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertEqual(Set(copy).count, 4)
        assertPreservesShape(copy, source)
        assertSolvable(copy)
    }

    // A 0.015-wide quad jammed in the top-right corner has no room right or up, but 98.5% of the
    // canvas is open down-left. The old diagonal-only candidates returned nil here.
    func testNarrowQuadInTopRightCornerMovesDownLeft() throws {
        let source = quad(0.985, 0.0, 0.015, 0.015)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        XCTAssertLessThan(copy[0].x, source[0].x)
        XCTAssertGreaterThan(copy[0].y, source[0].y)
    }

    func testNarrowQuadInBottomLeftCornerMovesUpRight() throws {
        let source = quad(0.0, 0.985, 0.015, 0.015)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        XCTAssertGreaterThan(copy[0].x, source[0].x)
        XCTAssertLessThan(copy[0].y, source[0].y)
    }

    // MARK: - Opposite corners

    func testQuadPinnedToBottomRightCornerStillMoves() throws {
        let source = quad(0.7, 0.7, 0.3, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        let travelled = zip(copy, source).map { $0.distance(to: $1) }.max() ?? 0
        XCTAssertGreaterThan(travelled, 1e-6)
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
    }

    func testQuadPinnedToTopLeftCornerStillMoves() throws {
        let source = quad(0.0, 0.0, 0.3, 0.3)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        XCTAssertGreaterThan(copy[0].x, source[0].x)
        XCTAssertGreaterThan(copy[0].y, source[0].y)
    }

    func testQuadPinnedToTopRightCornerStillMoves() throws {
        let source = quad(0.6, 0.0, 0.4, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
    }

    func testQuadPinnedToBottomLeftCornerStillMoves() throws {
        let source = quad(0.0, 0.6, 0.4, 0.4)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
    }

    // MARK: - Single-axis movement

    // A full-width strip can only move vertically; the copy must stay the same width and height.
    func testFullWidthStripMovesVerticallyOnly() throws {
        let source = quad(0.0, 0.4, 1.0, 0.2)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        for (moved, original) in zip(copy, source) {
            XCTAssertEqual(moved.x, original.x, accuracy: 1e-9)
            XCTAssertNotEqual(moved.y, original.y)
        }
    }

    // A full-height strip can only move horizontally.
    func testFullHeightStripMovesHorizontallyOnly() throws {
        let source = quad(0.4, 0.0, 0.2, 1.0)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        for (moved, original) in zip(copy, source) {
            XCTAssertEqual(moved.y, original.y, accuracy: 1e-9)
            XCTAssertNotEqual(moved.x, original.x)
        }
    }

    // Only 0.01 of room below: the copy must still take it rather than overlap the original.
    func testUsesRemainingRoomOnOneAxisWhenSmallerThanStep() throws {
        let source = quad(0.3, 0.0, 0.3, 0.99)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)
        XCTAssertEqual(copy[0].x, 0.35, accuracy: 1e-9)
        XCTAssertEqual(copy[0].y, 0.01, accuracy: 1e-9)
    }

    func testNearlyFullCanvasMovesWithoutShrinking() throws {
        let source = quad(0, 0, 1, 0.9999995)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        assertPreservesShape(copy, source)
        assertInsideCanvas(copy)
        XCTAssertEqual(copy[0].y, 0.0000005, accuracy: 1e-12)
    }

    // MARK: - Full canvas: uniform inset instead of nothing

    func testFullCanvasQuadIsInsetToNinetyPercentAroundCentre() throws {
        let source = quad(0.0, 0.0, 1.0, 1.0)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source))
        XCTAssertNotEqual(copy, source)
        assertInsideCanvas(copy)
        assertSolvable(copy)

        // Centred on the canvas, 90% of the original size on both axes.
        XCTAssertEqual(copy[0].x, 0.05, accuracy: 1e-9)
        XCTAssertEqual(copy[0].y, 0.05, accuracy: 1e-9)
        XCTAssertEqual(copy[1].x, 0.95, accuracy: 1e-9)
        XCTAssertEqual(copy[2].y, 0.95, accuracy: 1e-9)
        let width = copy[1].x - copy[0].x
        let height = copy[3].y - copy[0].y
        XCTAssertEqual(width, 0.9, accuracy: 1e-9)
        XCTAssertEqual(height, 0.9, accuracy: 1e-9)

        // Uniform, not squashed: all four edges scaled by the same factor.
        let sourceEdges = edgeLengths(source)
        let copyEdges = edgeLengths(copy)
        for (copied, original) in zip(copyEdges, sourceEdges) {
            XCTAssertEqual(copied, original * 0.9, accuracy: 1e-9)
        }
    }

    func testFullCanvasQuadOnCustomCanvasInsetsAboutThatCanvasCentre() throws {
        let canvas = NormalizedRect(x: 0.1, y: 0.3, w: 0.5, h: 0.2)
        let source = quad(canvas.x, canvas.y, canvas.w, canvas.h)
        let copy = try XCTUnwrap(QuadDuplicator.duplicatedCopy(of: source, canvasRect: canvas))
        assertInsideCanvas(copy, canvas)
        assertSolvable(copy)
        XCTAssertEqual(copy[0].x, 0.125, accuracy: 1e-9)
        XCTAssertEqual(copy[0].y, 0.31, accuracy: 1e-9)
        XCTAssertEqual(copy[2].x, 0.575, accuracy: 1e-9)
        XCTAssertEqual(copy[2].y, 0.49, accuracy: 1e-9)
    }

    // MARK: - Rejections

    func testNonQuadPointCountReturnsNil() {
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: []))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: [
            NormalizedPoint(x: 0.1, y: 0.1),
            NormalizedPoint(x: 0.5, y: 0.1),
            NormalizedPoint(x: 0.5, y: 0.5)
        ]))
    }

    func testDegenerateSourceReturnsNil() {
        let collapsed = [
            NormalizedPoint(x: 0.2, y: 0.2),
            NormalizedPoint(x: 0.2, y: 0.2),
            NormalizedPoint(x: 0.2, y: 0.2),
            NormalizedPoint(x: 0.2, y: 0.2)
        ]
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: collapsed))
    }

    func testInvalidParametersReturnNil() {
        let source = quad(0.2, 0.2, 0.3, 0.3)
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, step: 0))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, step: -0.05))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, step: .infinity))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, step: .nan))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: quad(0.9, 0.2, 0.4, 0.3)))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, insetScale: 0))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, insetScale: 1))
        XCTAssertNil(QuadDuplicator.duplicatedCopy(of: source, canvasRect: NormalizedRect(x: 0, y: 0, w: 0, h: 1)))
    }

    // MARK: - Every shipped preset quad must survive duplication

    func testEveryBuiltInPresetQuadDuplicatesCleanly() throws {
        for preset in PresetLoader.BuiltInPreset.allCases {
            let document = PresetLoader.makeBuiltIn(preset)
            for warp in document.mapping.warpViews {
                let copy = try XCTUnwrap(
                    QuadDuplicator.duplicatedCopy(
                        of: warp.points,
                        canvasRect: document.mapping.canvasRect
                    ),
                    "\(preset.rawValue) warp \(warp.warpID) produced no duplicate"
                )
                assertPreservesShape(copy, warp.points, accuracy: 1e-9)
                assertInsideCanvas(copy, document.mapping.canvasRect)
                assertSolvable(copy)
            }
        }
    }
}
