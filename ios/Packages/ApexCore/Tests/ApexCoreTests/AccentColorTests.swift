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

    func testMidtoneInkClearsAA() {
        XCTAssertEqual(AccentColor.inkHex("#D8FF3E"), "#111609")
        XCTAssertEqual(AccentColor.inkHex("#5A4DE0"), "#FFFFFF")
        XCTAssertEqual(AccentColor.inkHex("#7A7A7A"), "#000000") // white is only 4.29:1 here
        for v in stride(from: 0, through: 255, by: 3) {
            let hex = String(format: "#%02X%02X%02X", v, v, v)
            let ink = AccentColor.luminance(AccentColor.inkHex(hex))!
            XCTAssertGreaterThanOrEqual(AccentColor.contrast(AccentColor.luminance(hex)!, ink), 4.5, hex)
        }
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

final class AppearanceTests: XCTestCase {
    func testAppearanceDefaultsToDarkAndRoundTrips() throws {
        XCTAssertEqual(StudioPreferences().appearance, .dark)
        var p = StudioPreferences()
        p.appearance = .light
        let back = try JSONDecoder().decode(StudioPreferences.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(back.appearance, .light)
        // An old file without the key stays on the default, and a bad value falls back too.
        let old = try JSONDecoder().decode(StudioPreferences.self, from: Data(#"{"showBorder":true}"#.utf8))
        XCTAssertEqual(old.appearance, .dark)
        XCTAssertTrue(old.showBorder)
        let bad = try JSONDecoder().decode(StudioPreferences.self, from: Data(#"{"appearance":"sepia"}"#.utf8))
        XCTAssertEqual(bad.appearance, .dark)
    }

    func testAppearanceCoversEveryCase() {
        XCTAssertEqual(Appearance.allCases, [.light, .dark, .system])
    }

    func testOnLightDarkensUntilItClearsContrast() {
        let panel = AccentColor.luminance(AccentColor.lightPanelHex)!
        for hex in AccentColor.presets {
            let out = AccentColor.onLight(hex)
            XCTAssertEqual(AccentColor.normalizedHex(out), out, hex)
            XCTAssertGreaterThanOrEqual(AccentColor.contrast(AccentColor.luminance(out)!, panel), 4.5, hex)
        }
        // Already-dark colours come through untouched, and an invalid one is handed back.
        XCTAssertEqual(AccentColor.onLight("#5A4DE0"), "#5A4DE0")
        XCTAssertEqual(AccentColor.onLight("nope"), "nope")
    }
}
