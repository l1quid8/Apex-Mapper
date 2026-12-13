import XCTest
@testable import ApexCore

final class MappingDocumentTests: XCTestCase {
    private func repoRootURL() -> URL {
        // #filePath = <repo>/ios/Packages/ApexCore/Tests/ApexCoreTests/MappingDocumentTests.swift
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // ApexCoreTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // ApexCore
            .deletingLastPathComponent() // Packages
            .deletingLastPathComponent() // ios
            .deletingLastPathComponent() // repo root
    }

    func testDecodeAndRoundTripAllShippedPresets() throws {
        let presetsDir = repoRootURL().appendingPathComponent("lazylighting/presets")
        let presetFiles = [
            "preset-design-box.mapping.json",
            "preset-design-tiles.mapping.json",
            "preset-gift-tower.mapping.json",
            "preset-holiday-house.mapping.json",
            "preset-welcome.mapping.json",
            "preset-wrapped-presents.mapping.json"
        ]

        var allInputNames: Set<String> = []

        for filename in presetFiles {
            let url = presetsDir.appendingPathComponent(filename)
            let data = try Data(contentsOf: url)
            let decoded = try PresetLoader.decode(from: data)

            XCTAssertFalse(decoded.mapping.warpViews.isEmpty, "\(filename) should contain warpViews")
            XCTAssertFalse(decoded.play.slots.isEmpty, "\(filename) should contain play slots")

            for slot in decoded.play.slots {
                allInputNames.insert(slot.input.name)
            }

            // Round-trip encode -> decode must preserve semantic equality
            let reencoded = try PresetLoader.encode(decoded, prettyPrinted: false)
            let redecoded = try PresetLoader.decode(from: reencoded)
            XCTAssertEqual(decoded, redecoded, "\(filename) failed Codable round-trip")
        }

        // Verify literal ODR quirks are preserved verbatim without normalization
        XCTAssertTrue(allInputNames.contains("discoTexture"))
        XCTAssertTrue(allInputNames.contains("xmas-illustrated-pattern-forest-down-12s-16x91"))
        XCTAssertTrue(allInputNames.contains("xmas-illustrated-pattern-forest-down-12s-16x9"))
        XCTAssertTrue(allInputNames.contains("xmas-illustrated-pattern-berry-left-12s-16xs9"))
    }

    func testUnknownKeysCarryThroughLosslessly() throws {
        let json = """
        {
          "name": "Custom",
          "createdAt": "2026-12-12T00:00:00Z",
          "updatedAt": "2026-12-12T00:00:00Z",
          "lastMode": "play",
          "customTopKey": { "flag": true, "version": 42 },
          "mapping": {
            "canvasRect": { "x": 0, "y": 0, "w": 1, "h": 1 },
            "futureGridSnap": 0.05,
            "warpViews": [{
              "warpID": "W-1",
              "kind": "quad",
              "points": [
                {"x": 0.1, "y": 0.1},
                {"x": 0.9, "y": 0.1},
                {"x": 0.9, "y": 0.9},
                {"x": 0.1, "y": 0.9}
              ],
              "bendControl": [0.5, 0.2]
            }]
          },
          "play": {
            "activeSlotIndex": 0,
            "slots": [{
              "slotID": "S-1",
              "input": { "kind": "shader", "name": "discoTexture", "customInputMeta": "keep" },
              "selectedWarpIDs": ["W-1"],
              "fxStack": [
                "fx_kaleido",
                { "kind": "crt", "enabled": false, "params": { "amount": 0.75 } }
              ],
              "fxCropSplitIndex": 1,
              "futureModulationGraph": [1, 2, 3]
            }]
          }
        }
        """

        let doc = try PresetLoader.decode(from: Data(json.utf8))
        XCTAssertEqual(doc.extraFields["customTopKey"], .object(["flag": .bool(true), "version": .number(42)]))
        XCTAssertEqual(doc.mapping.extraFields["futureGridSnap"], .number(0.05))
        XCTAssertEqual(doc.mapping.warpViews[0].extraFields["bendControl"], .array([.number(0.5), .number(0.2)]))

        let slot = doc.play.slots[0]
        XCTAssertEqual(slot.input.extraFields["customInputMeta"], .string("keep"))
        XCTAssertEqual(slot.extraFields["futureModulationGraph"], .array([.number(1), .number(2), .number(3)]))
        XCTAssertEqual(slot.fxStack.count, 2)
        XCTAssertEqual(slot.fxStack[0].normalizedKind, "kaleido")
        XCTAssertEqual(slot.fxStack[1].normalizedKind, "crt")
        XCTAssertEqual(slot.fxStack[1].isEnabled, false)
        XCTAssertEqual(slot.fxStack[1].params["amount"], 0.75)
        XCTAssertEqual(slot.preCropFX.count, 1)
        XCTAssertEqual(slot.postCropFX.count, 1)

        // Verify re-encoded JSON retains every unknown key
        let encoded = try PresetLoader.encode(doc)
        let roundTripped = try PresetLoader.decode(from: encoded)
        XCTAssertEqual(doc, roundTripped)
    }

    func testBuiltInPresetsAreValidAndNonDegenerate() {
        for preset in PresetLoader.BuiltInPreset.allCases {
            let doc = PresetLoader.makeBuiltIn(preset)
            XCTAssertFalse(doc.mapping.warpViews.isEmpty)
            XCTAssertFalse(doc.play.slots.isEmpty)
            for warp in doc.mapping.warpViews {
                XCTAssertNotNil(
                    HomographySolver.solve(quad: warp.points),
                    "Built-in preset \(preset.rawValue) has degenerate quad \(warp.warpID)"
                )
            }
        }
    }
}
