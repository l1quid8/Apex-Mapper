import XCTest
@testable import ApexCore

final class PostFXTests: XCTestCase {
    func testAllPostFXKindsRoundTripThroughNormalizedKind() {
        for kind in PostFXKind.allCases {
            let item = FXItem.make(kind)
            XCTAssertEqual(item.postFXKind, kind, "Failed to resolve \(kind.rawValue)")
            XCTAssertEqual(item.resolvedIntensity, kind.defaultIntensity, accuracy: 1e-9)
            XCTAssertEqual(item.resolvedParam1, kind.defaultParam1, accuracy: 1e-9)
        }
    }

    func testPostFXAliasesResolve() {
        XCTAssertEqual(PostFXKind(normalizedKind: "kaleidoscope"), .kaleido)
        XCTAssertEqual(PostFXKind(normalizedKind: "fx_kaleido"), .kaleido)
        XCTAssertEqual(PostFXKind(normalizedKind: "black_and_white"), .blackAndWhite)
        XCTAssertEqual(PostFXKind(normalizedKind: "blur"), .gaussianBlur)
        XCTAssertEqual(PostFXKind(normalizedKind: "fx_color_cycle"), .colorCycle)
        XCTAssertNil(PostFXKind(normalizedKind: "unknown_future_fx"))
    }

    func testMutatingDecodedFXItemInvalidatesRawValueForEncoding() throws {
        let json = """
        { "kind": "crt", "enabled": false, "params": { "amount": 0.4 } }
        """
        var item = try JSONDecoder().decode(FXItem.self, from: Data(json.utf8))
        XCTAssertNotNil(item.rawValue)
        XCTAssertFalse(item.isEnabled)
        XCTAssertEqual(item.resolvedIntensity, 0.4, accuracy: 1e-9)

        // Mutating should invalidate rawValue so re-encoding reflects the edit
        item.isEnabled = true
        item.params["intensity"] = 0.85
        XCTAssertNil(item.rawValue)

        let reencoded = try JSONEncoder().encode(item)
        let redecoded = try JSONDecoder().decode(FXItem.self, from: reencoded)
        XCTAssertTrue(redecoded.isEnabled)
        XCTAssertEqual(redecoded.resolvedIntensity, 0.85, accuracy: 1e-9)
    }

    func testCropRectClamping() {
        let oversized = NormalizedRect(x: 0.8, y: 0.9, w: 0.6, h: 0.5).clampedCrop()
        XCTAssertEqual(oversized.w, 0.6, accuracy: 1e-9)
        XCTAssertEqual(oversized.h, 0.5, accuracy: 1e-9)
        XCTAssertEqual(oversized.x, 0.4, accuracy: 1e-9)
        XCTAssertEqual(oversized.y, 0.5, accuracy: 1e-9)
        XCTAssertLessThanOrEqual(oversized.maxX, 1.0 + 1e-9)
        XCTAssertLessThanOrEqual(oversized.maxY, 1.0 + 1e-9)

        let tiny = NormalizedRect(x: -0.2, y: Double.nan, w: 0.0, h: -1.0).clampedCrop(minSize: 0.05)
        XCTAssertEqual(tiny.x, 0.0, accuracy: 1e-9)
        XCTAssertEqual(tiny.y, 0.0, accuracy: 1e-9)
        XCTAssertEqual(tiny.w, 0.05, accuracy: 1e-9)
        XCTAssertEqual(tiny.h, 0.05, accuracy: 1e-9)
        XCTAssertFalse(tiny.isUnitCrop)
        XCTAssertTrue(NormalizedRect.unit.isUnitCrop)
    }

    func testCropPresetsAreValidInsideUnitSquare() {
        for preset in NormalizedRect.CropPreset.allCases {
            let r = preset.rect
            XCTAssertGreaterThanOrEqual(r.x, 0)
            XCTAssertGreaterThanOrEqual(r.y, 0)
            XCTAssertLessThanOrEqual(r.maxX, 1.0 + 1e-9)
            XCTAssertLessThanOrEqual(r.maxY, 1.0 + 1e-9)
            XCTAssertGreaterThan(r.w, 0)
            XCTAssertGreaterThan(r.h, 0)
        }
    }
}

final class SlideVerticalSpeedContractTests: XCTestCase {
    func testSlideVerticalSpeedDefaultsToZeroAndRoundTrips() throws {
        var item = FXItem.make(.slide, param1: 0.4)
        XCTAssertEqual(item.resolvedSlideSpeedY, 0.0)
        XCTAssertNil(item.params[PostFXKind.slideVerticalSpeedKey])

        item.params[PostFXKind.slideVerticalSpeedKey] = -0.6
        let decoded = try JSONDecoder().decode(FXItem.self, from: JSONEncoder().encode(item))
        XCTAssertEqual(decoded.resolvedSlideSpeedY, -0.6, accuracy: 1e-9)
        XCTAssertEqual(decoded.resolvedParam1, 0.4, accuracy: 1e-9)

        item.params[PostFXKind.slideVerticalSpeedKey] = .nan
        XCTAssertEqual(item.resolvedSlideSpeedY, 0.0)

        var rotate = FXItem.make(.rotate)
        rotate.params[PostFXKind.slideVerticalSpeedKey] = 0.5
        XCTAssertEqual(rotate.resolvedSlideSpeedY, 0.0)
    }
}
