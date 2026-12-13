import XCTest
@testable import ApexCore

final class CornerSnapperTests: XCTestCase {
    private let sampleWarps: [WarpView] = [
        WarpView(
            warpID: "A",
            points: [
                NormalizedPoint(x: 0.20, y: 0.20),
                NormalizedPoint(x: 0.50, y: 0.20),
                NormalizedPoint(x: 0.50, y: 0.50),
                NormalizedPoint(x: 0.20, y: 0.50)
            ]
        ),
        WarpView(
            warpID: "B",
            points: [
                NormalizedPoint(x: 0.52, y: 0.20),
                NormalizedPoint(x: 0.80, y: 0.20),
                NormalizedPoint(x: 0.80, y: 0.50),
                NormalizedPoint(x: 0.52, y: 0.50)
            ]
        )
    ]

    func testSnapsToNeighborQuadVertex() {
        let result = CornerSnapper.snap(
            candidate: NormalizedPoint(x: 0.512, y: 0.208),
            editingWarpID: "B",
            editingCornerIndex: 0,
            warpViews: sampleWarps,
            threshold: 0.025
        )

        XCTAssertEqual(result.point, NormalizedPoint(x: 0.50, y: 0.20))
        XCTAssertEqual(
            result.target,
            .corner(warpID: "A", cornerIndex: 1, point: NormalizedPoint(x: 0.50, y: 0.20))
        )
    }

    func testSnapsToCanvasCenterGuidesWhenNoVertexNearby() {
        let result = CornerSnapper.snap(
            candidate: NormalizedPoint(x: 0.508, y: 0.491),
            editingWarpID: "A",
            editingCornerIndex: 2,
            warpViews: [sampleWarps[0]],
            canvasRect: .unit,
            threshold: 0.02
        )

        XCTAssertEqual(result.point, NormalizedPoint(x: 0.50, y: 0.50))
        XCTAssertEqual(result.target, .guideXY(x: 0.50, y: 0.50))
    }

    func testDisabledSnapOnlyClampsToUnitBounds() {
        let result = CornerSnapper.snap(
            candidate: NormalizedPoint(x: -0.05, y: 1.12),
            editingWarpID: "B",
            editingCornerIndex: 0,
            warpViews: sampleWarps,
            threshold: 0.05,
            enabled: false
        )

        XCTAssertEqual(result.point, NormalizedPoint(x: 0.0, y: 1.0))
        XCTAssertNil(result.target)
    }
}
