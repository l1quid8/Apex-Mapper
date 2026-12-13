import XCTest
import CoreGraphics
@testable import ApexCore

final class ProjectionSettingsTests: XCTestCase {
    func testLegacyMappingSectionWithoutProjectionDecodesWithWidescreenDefaults() throws {
        let legacyJSON = """
        {
          "name": "Legacy Cube",
          "mapping": {
            "canvasRect": { "x": 0, "y": 0, "w": 1, "h": 1 },
            "warpViews": []
          },
          "play": {
            "activeSlotIndex": 0,
            "slots": []
          }
        }
        """
        let doc = try JSONDecoder().decode(MappingDocument.self, from: Data(legacyJSON.utf8))
        XCTAssertEqual(doc.mapping.projection.aspect, .widescreen)
        XCTAssertFalse(doc.mapping.projection.showsTestPattern)
    }

    func testProjectionSettingsRoundTripsAndPreservesUnknownFields() throws {
        let rawJSON = """
        {
          "name": "Custom Rig",
          "mapping": {
            "canvasRect": { "x": 0, "y": 0, "w": 1, "h": 1 },
            "warpViews": [],
            "projection": {
              "aspect": "4:3",
              "showsTestPattern": true,
              "futureFlag": "keep-me"
            }
          },
          "play": {
            "activeSlotIndex": 0,
            "slots": []
          }
        }
        """
        let decoded = try JSONDecoder().decode(MappingDocument.self, from: Data(rawJSON.utf8))
        XCTAssertEqual(decoded.mapping.projection.aspect, .standard)
        XCTAssertTrue(decoded.mapping.projection.showsTestPattern)
        XCTAssertEqual(decoded.mapping.projection.extraFields["futureFlag"], .string("keep-me"))

        let encoded = try JSONEncoder().encode(decoded)
        let roundTripped = try JSONDecoder().decode(MappingDocument.self, from: encoded)
        XCTAssertEqual(roundTripped.mapping.projection, decoded.mapping.projection)
    }

    func testFittedRectLetterboxesAndPillarboxesAccurately() {
        // 16:9 inside 1920x1080 -> full frame
        let exact = ProjectionGeometry.fittedRect(in: CGSize(width: 1920, height: 1080), aspectRatio: 16.0 / 9.0)
        XCTAssertEqual(exact.minX, 0, accuracy: 1e-6)
        XCTAssertEqual(exact.minY, 0, accuracy: 1e-6)
        XCTAssertEqual(exact.width, 1920, accuracy: 1e-6)
        XCTAssertEqual(exact.height, 1080, accuracy: 1e-6)

        // 4:3 inside 1920x1080 -> pillarboxed to 1440x1080 centered horizontally
        let pillar = ProjectionGeometry.fittedRect(in: CGSize(width: 1920, height: 1080), aspectRatio: 4.0 / 3.0)
        XCTAssertEqual(pillar.minX, 240, accuracy: 1e-6)
        XCTAssertEqual(pillar.minY, 0, accuracy: 1e-6)
        XCTAssertEqual(pillar.width, 1440, accuracy: 1e-6)
        XCTAssertEqual(pillar.height, 1080, accuracy: 1e-6)

        let pillarUnit = ProjectionGeometry.fittedUnitRect(in: CGSize(width: 1920, height: 1080), aspectRatio: 4.0 / 3.0)
        XCTAssertEqual(pillarUnit.x, 0.125, accuracy: 1e-6)
        XCTAssertEqual(pillarUnit.y, 0.0, accuracy: 1e-6)
        XCTAssertEqual(pillarUnit.w, 0.75, accuracy: 1e-6)
        XCTAssertEqual(pillarUnit.h, 1.0, accuracy: 1e-6)

        // 16:9 inside 1200x900 (4:3 display) -> letterboxed to 1200x675 centered vertically
        let letter = ProjectionGeometry.fittedRect(in: CGSize(width: 1200, height: 900), aspectRatio: 16.0 / 9.0)
        XCTAssertEqual(letter.minX, 0, accuracy: 1e-6)
        XCTAssertEqual(letter.minY, 112.5, accuracy: 1e-6)
        XCTAssertEqual(letter.width, 1200, accuracy: 1e-6)
        XCTAssertEqual(letter.height, 675, accuracy: 1e-6)

        let letterUnit = ProjectionGeometry.fittedUnitRect(in: CGSize(width: 1200, height: 900), aspectRatio: 16.0 / 9.0)
        XCTAssertEqual(letterUnit.x, 0.0, accuracy: 1e-6)
        XCTAssertEqual(letterUnit.y, 0.125, accuracy: 1e-6)
        XCTAssertEqual(letterUnit.w, 1.0, accuracy: 1e-6)
        XCTAssertEqual(letterUnit.h, 0.75, accuracy: 1e-6)

        // Fill display (nil aspect) -> exact bounds
        let fill = ProjectionGeometry.fittedRect(in: CGSize(width: 1280, height: 800), aspectRatio: nil)
        XCTAssertEqual(fill, CGRect(x: 0, y: 0, width: 1280, height: 800))

        // Invalid / non-finite bounds -> .zero
        XCTAssertEqual(ProjectionGeometry.fittedRect(in: CGSize(width: 0, height: 1080), aspectRatio: 16.0 / 9.0), .zero)
        XCTAssertEqual(ProjectionGeometry.fittedRect(in: CGSize(width: 1920, height: CGFloat.nan), aspectRatio: 16.0 / 9.0), .zero)
        XCTAssertEqual(ProjectionGeometry.fittedRect(in: CGSize(width: 1920, height: 1080), aspectRatio: -1.0), .zero)
    }

    func testClampedTranslationPreservesRigidityAndLocksOversizedAxes() {
        let canvas = NormalizedRect(x: 0.1, y: 0.1, w: 0.8, h: 0.8) // [0.1, 0.9] x [0.1, 0.9]
        let quad = [
            NormalizedPoint(x: 0.3, y: 0.3),
            NormalizedPoint(x: 0.6, y: 0.3),
            NormalizedPoint(x: 0.6, y: 0.6),
            NormalizedPoint(x: 0.3, y: 0.6)
        ]

        // Pushing far right stops flush at maxX = 0.9 (deltaX = 0.3), pushing far up stops flush at minY = 0.1 (deltaY = -0.2)
        let clamped = ProjectionGeometry.clampedTranslation(points: quad, deltaX: 0.8, deltaY: -0.9, to: canvas)
        XCTAssertEqual(clamped.deltaX, 0.3, accuracy: 1e-12)
        XCTAssertEqual(clamped.deltaY, -0.2, accuracy: 1e-12)
        for pt in quad {
            XCTAssertGreaterThanOrEqual(pt.x + clamped.deltaX, canvas.minX)
            XCTAssertLessThanOrEqual(pt.x + clamped.deltaX, canvas.maxX)
            XCTAssertGreaterThanOrEqual(pt.y + clamped.deltaY, canvas.minY)
            XCTAssertLessThanOrEqual(pt.y + clamped.deltaY, canvas.maxY)
        }

        // Quad wider than canvas must lock X movement to 0 instead of passing deltaX through
        let oversized = [
            NormalizedPoint(x: 0.0, y: 0.3),
            NormalizedPoint(x: 1.0, y: 0.3),
            NormalizedPoint(x: 1.0, y: 0.5),
            NormalizedPoint(x: 0.0, y: 0.5)
        ]
        let locked = ProjectionGeometry.clampedTranslation(points: oversized, deltaX: 0.25, deltaY: 0.1, to: canvas)
        XCTAssertEqual(locked.deltaX, 0.0)
        XCTAssertEqual(locked.deltaY, 0.1, accuracy: 1e-12)
    }

    func testWholeMappingNudgeStopsWhenLeadingQuadHitsWall() {
        let leftQuad = WarpView(
            warpID: "L",
            points: [
                NormalizedPoint(x: 0.1, y: 0.2),
                NormalizedPoint(x: 0.3, y: 0.2),
                NormalizedPoint(x: 0.3, y: 0.4),
                NormalizedPoint(x: 0.1, y: 0.4)
            ]
        )
        let rightQuad = WarpView(
            warpID: "R",
            points: [
                NormalizedPoint(x: 0.7, y: 0.5),
                NormalizedPoint(x: 0.95, y: 0.5),
                NormalizedPoint(x: 0.95, y: 0.8),
                NormalizedPoint(x: 0.7, y: 0.8)
            ]
        )

        // Pushing +0.2 right must cap at +0.05 because rightQuad's maxX is 0.95
        let clamped = ProjectionGeometry.clampedWholeMappingTranslation(
            warpViews: [leftQuad, rightQuad],
            deltaX: 0.2,
            deltaY: -0.5,
            to: .unit
        )
        XCTAssertEqual(clamped.deltaX, 0.05, accuracy: 1e-12)
        XCTAssertEqual(clamped.deltaY, -0.2, accuracy: 1e-12)
    }

    func testCornerSnapperClampsInsideCustomCanvasRect() {
        let canvas = NormalizedRect(x: 0.1, y: 0.2, w: 0.8, h: 0.6) // [0.1, 0.9] x [0.2, 0.8]
        let outOfBounds = NormalizedPoint(x: 1.25, y: -0.4)

        let disabled = CornerSnapper.snap(
            candidate: outOfBounds,
            editingWarpID: "Q1",
            editingCornerIndex: 0,
            warpViews: [],
            canvasRect: canvas,
            enabled: false
        )
        XCTAssertEqual(disabled.point.x, 0.9, accuracy: 1e-12)
        XCTAssertEqual(disabled.point.y, 0.2, accuracy: 1e-12)

        let enabled = CornerSnapper.snap(
            candidate: outOfBounds,
            editingWarpID: "Q1",
            editingCornerIndex: 0,
            warpViews: [],
            canvasRect: canvas,
            enabled: true
        )
        XCTAssertEqual(enabled.point.x, 0.9, accuracy: 1e-12)
        XCTAssertEqual(enabled.point.y, 0.2, accuracy: 1e-12)
    }
}
