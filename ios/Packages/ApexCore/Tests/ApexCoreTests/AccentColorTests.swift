import XCTest
@testable import ApexCore

final class AccentColorTests: XCTestCase {
    func testNormalizesHex() {
        XCTAssertEqual(AccentColor.normalizedHex("d8ff3e"), "#D8FF3E")
        XCTAssertEqual(AccentColor.normalizedHex(" #22d3ee "), "#22D3EE")
        XCTAssertNil(AccentColor.normalizedHex("#12345"))
        XCTAssertNil(AccentColor.normalizedHex("#GGGGGG"))
    }

    func testInkFollowsContrast() {
        XCTAssertTrue(AccentColor.prefersDarkInk("#D8FF3E"))  // volt
        XCTAssertTrue(AccentColor.prefersDarkInk("#F5F5F7"))
        XCTAssertFalse(AccentColor.prefersDarkInk("#5A4DE0")) // classic violet
        XCTAssertFalse(AccentColor.prefersDarkInk("#000080"))
    }

    func testPresetsAreValid() {
        for hex in AccentColor.presets { XCTAssertEqual(AccentColor.normalizedHex(hex), hex) }
    }

    func testPreferenceRoundTripsAndDefaultsToNil() throws {
        XCTAssertNil(StudioPreferences().accentHex)
        var p = StudioPreferences()
        p.accentHex = "ff3355"
        XCTAssertEqual(p.accentHex, "#FF3355")
        p.accentHex = "nope"
        XCTAssertNil(p.accentHex)
        p.accentHex = "#22D3EE"
        let back = try JSONDecoder().decode(StudioPreferences.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(back.accentHex, "#22D3EE")
        let old = try JSONDecoder().decode(StudioPreferences.self, from: Data(#"{"accentHex":"bad"}"#.utf8))
        XCTAssertNil(old.accentHex)
    }
}
