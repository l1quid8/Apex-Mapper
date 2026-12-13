import XCTest
@testable import ApexCore

/// Acceptance Gates 1–3 verification suite covering `docs/studio.md` engine invariants:
/// - Gate 1: Built-in M3 presets, legacy `.mapping.json` migration, unknown-field preservation,
///   `ProjectRecoveryStore` atomic save/relaunch/backup fallback, and strict decode validation.
/// - Gate 2: Shared mapping geometry across repeated A/B scene recalls, shared corner edits,
///   cross-scene warp deletion + undo restoration, and scene deletion guards.
/// - Gate 3: Contiguous timeline resolution (`A 3s / B 2s / A 3s`), playback isolation from undo
///   and active bank, split offset preservation, boundary split rejection, trim/reorder/undo,
///   shared-scene editing vs. `makeClipUnique` isolation, backward scrubbing, end hold, and looping.
final class StudioAcceptanceGateTests: XCTestCase {
    private var tempDirectoryURL: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("StudioAcceptanceGateTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDownWithError() throws {
        if let tempDirectoryURL, FileManager.default.fileExists(atPath: tempDirectoryURL.path) {
            try? FileManager.default.removeItem(at: tempDirectoryURL)
        }
        tempDirectoryURL = nil
        try super.tearDownWithError()
    }

    // MARK: - Gate 1: Presets, Legacy JSON, Round-Trip, Unknown Fields, Validation & Recovery

    func testGate1BuiltInPresetsMigrateEditSaveRelaunchAndRoundTrip() throws {
        let allPresets = PresetLoader.BuiltInPreset.allCases
        XCTAssertEqual(Set(allPresets), Set([.starterCube, .dualPanels, .calibrationQuad]))

        for preset in allPresets {
            let presetDir = tempDirectoryURL.appendingPathComponent(preset.rawValue.replacingOccurrences(of: " ", with: "-"), isDirectory: true)
            let store = ProjectRecoveryStore(directoryURL: presetDir)

            // Built-in preset starts legacy (no play.show), encodes cleanly, and migrates via decodeForEditing
            let rawBuiltIn = PresetLoader.makeBuiltIn(preset)
            XCTAssertNil(rawBuiltIn.play.show)

            let rawBytes = try PresetLoader.encode(rawBuiltIn, prettyPrinted: false)
            let editable = try PresetLoader.decodeForEditing(from: rawBytes)
            let initialShow = try XCTUnwrap(editable.play.show)
            XCTAssertEqual(initialShow.version, ShowSection.currentSchemaVersion)
            XCTAssertEqual(initialShow.scenes.count, 1)
            XCTAssertEqual(initialShow.scenes[0].id, ShowTimelineEngine.defaultMigratedSceneID)
            XCTAssertTrue(initialShow.clips.isEmpty)
            XCTAssertEqual(editable.play.slots, initialShow.scenes[0].slots)
            XCTAssertEqual(editable.play.activeSlotIndex, initialShow.scenes[0].clampedActiveSlotIndex)

            // Edit scenes, warp assignments, and timeline clips in ShowSession
            var session = ShowSession(document: editable, selectedWarpID: editable.mapping.warpViews.first?.warpID)
            let firstSceneID = session.activeSceneID
            let warpIDs = session.document.mapping.warpViews.map(\.warpID)
            let firstWarpID = try XCTUnwrap(warpIDs.first)

            let capturedScene = try session.captureScene(
                name: "\(preset.rawValue) Look B",
                color: "#34D399",
                id: "scene-b-\(preset.rawValue)"
            )
            session.mutateActiveBank { play in
                play.slots[0].input = VisualInput(kind: .shader, name: "flowGradient")
                play.slots[0].selectedWarpIDs = [firstWarpID]
                play.slots[0].opacity = 0.72
                play.slots[0].cropRect = NormalizedRect(x: 0.1, y: 0.15, w: 0.75, h: 0.7)
            }
            let clip1 = try session.appendClip(sceneID: firstSceneID, durationTicks: 1_800, sourceStartTicks: 0, id: "clip-1")
            let clip2 = try session.appendClip(sceneID: capturedScene.id, durationTicks: 1_200, sourceStartTicks: 300, id: "clip-2")

            // Persist via ProjectRecoveryStore and simulate relaunch into a brand-new store instance
            try store.save(session.document)
            let relaunchedStore = ProjectRecoveryStore(directoryURL: presetDir)
            guard case .loaded(let recovered) = relaunchedStore.loadLatest() else {
                XCTFail("Expected .loaded recovery result for \(preset.rawValue)")
                return
            }

            // Round-trip through PresetLoader encode/decode
            let exported = try PresetLoader.encode(recovered, prettyPrinted: true)
            let roundTripped = try PresetLoader.decode(from: exported)
            try ShowTimelineEngine.validate(document: roundTripped)

            let finalShow = try XCTUnwrap(roundTripped.play.show)
            XCTAssertEqual(roundTripped, session.document)
            XCTAssertEqual(finalShow.activeSceneID, capturedScene.id)
            XCTAssertEqual(finalShow.scenes.count, 2)
            XCTAssertEqual(finalShow.clips, [clip1, clip2])
            XCTAssertEqual(finalShow.clips[1].sourceStartTicks, 300)
            XCTAssertEqual(finalShow.clips[1].durationTicks, 1_200)

            // Active scene bank stays synchronized with legacy play.slots / activeSlotIndex
            let activeScene = try XCTUnwrap(finalShow.activeScene)
            XCTAssertEqual(roundTripped.play.slots, activeScene.slots)
            XCTAssertEqual(roundTripped.play.activeSlotIndex, activeScene.clampedActiveSlotIndex)
            XCTAssertEqual(roundTripped.play.slots[0].selectedWarpIDs, [firstWarpID])
        }
    }

    func testGate1LegacyJSONMigrationPreservesAllUnknownFieldsAcrossRecoveryAndRoundTrip() throws {
        let legacyJSON = """
        {
          "name": "Legacy Club Stage",
          "createdAt": "2025-11-01T12:00:00Z",
          "updatedAt": "2025-11-02T12:00:00Z",
          "lastMode": "play",
          "customTopLevel": { "author": "stage-ops", "revision": 9, "locked": true },
          "mapping": {
            "canvasRect": { "x": 0, "y": 0, "w": 1, "h": 1 },
            "customMappingKey": "wall-a",
            "warpViews": [
              {
                "warpID": "W-MAIN",
                "kind": "quad",
                "points": [
                  { "x": 0.1, "y": 0.15 },
                  { "x": 0.6, "y": 0.12 },
                  { "x": 0.62, "y": 0.85 },
                  { "x": 0.08, "y": 0.82 }
                ],
                "isVisible": true,
                "isSelected": true,
                "customWarpKey": [1, 2, 3]
              },
              {
                "warpID": "W-MASK",
                "kind": "quad",
                "points": [
                  { "x": 0.65, "y": 0.2 },
                  { "x": 0.92, "y": 0.2 },
                  { "x": 0.92, "y": 0.8 },
                  { "x": 0.65, "y": 0.8 }
                ],
                "isVisible": true,
                "isSelected": false,
                "customWarpTag": "pillar"
              }
            ]
          },
          "play": {
            "activeSlotIndex": 0,
            "customPlayKey": { "bpm": 128 },
            "slots": [
              {
                "slotID": "SLOT-LEGACY-1",
                "name": "Legacy Visual",
                "input": {
                  "kind": "shader",
                  "name": "discoTexture",
                  "customInputKey": "keep-me-verbatim"
                },
                "cropRect": { "x": 0.05, "y": 0.1, "w": 0.8, "h": 0.75 },
                "opacity": 0.9,
                "selectedWarpIDs": ["W-MAIN"],
                "maskWarpIDs": ["W-MASK"],
                "maskInverse": true,
                "fxStack": [
                  { "kind": "fx_kaleido", "isEnabled": true, "params": { "intensity": 0.8, "slices": 6 } }
                ],
                "fxCropSplitIndex": 1,
                "customSlotKey": "slot-extra-value"
              }
            ]
          }
        }
        """

        let legacyData = Data(legacyJSON.utf8)

        // Raw decode keeps play.show nil
        let rawDecoded = try PresetLoader.decode(from: legacyData)
        XCTAssertNil(rawDecoded.play.show)

        // Both migration entry points produce identical 1-scene + empty-timeline documents
        let migratedViaLoader = try PresetLoader.decodeForEditing(from: legacyData)
        let migratedViaEngine = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: rawDecoded)
        XCTAssertEqual(migratedViaLoader, migratedViaEngine)

        let migratedShow = try XCTUnwrap(migratedViaLoader.play.show)
        XCTAssertEqual(migratedShow.scenes.count, 1)
        XCTAssertTrue(migratedShow.clips.isEmpty)
        XCTAssertEqual(migratedShow.activeSceneID, ShowTimelineEngine.defaultMigratedSceneID)
        XCTAssertEqual(migratedShow.scenes[0].slots, rawDecoded.play.slots)

        // Edit scenes, clips, warp assignments, and verify unknown fields survive recovery + round-trip
        var session = ShowSession(document: migratedViaLoader, selectedWarpID: "W-MAIN")
        let sceneA = session.activeSceneID
        let sceneB = try session.captureScene(name: "Scene B", color: "#38BDF8", id: "scene-b")
        session.mutateActiveBank { play in
            play.slots[0].input = VisualInput(
                kind: .shader,
                name: "flowGradient",
                extraFields: ["customInputB": .string("scene-b-input")]
            )
            play.slots[0].selectedWarpIDs = ["W-MAIN", "W-MASK"]
            play.slots[0].maskWarpIDs = []
            play.slots[0].extraFields["customSlotB"] = .number(42)
        }
        let clipA = try session.appendClip(sceneID: sceneA, durationTicks: 1_800, sourceStartTicks: 0, id: "clip-a")
        let clipB = try session.appendClip(sceneID: sceneB.id, durationTicks: 900, sourceStartTicks: 150, id: "clip-b")

        // Also verify ShowSection / ShowScene / ShowClip extraFields survive encode/decode
        var docWithShowExtras = session.document
        docWithShowExtras.play.show?.extraFields["showMeta"] = .string("v1-stage")
        docWithShowExtras.play.show?.scenes[0].extraFields["sceneNote"] = .string("opener")
        docWithShowExtras.play.show?.clips[1].extraFields["transitionHint"] = .string("cut")

        // Save via ProjectRecoveryStore and relaunch into fresh store
        let store = ProjectRecoveryStore(directoryURL: tempDirectoryURL)
        try store.save(docWithShowExtras)

        let relaunchedStore = ProjectRecoveryStore(directoryURL: tempDirectoryURL)
        guard case .loaded(let recovered) = relaunchedStore.loadLatest() else {
            XCTFail("Expected .loaded from relaunched ProjectRecoveryStore")
            return
        }

        // Export and decode again via PresetLoader
        let roundTripData = try PresetLoader.encode(recovered, prettyPrinted: false)
        let roundTripped = try PresetLoader.decode(from: roundTripData)

        // Assert every unknown field at every nesting level survived losslessly
        XCTAssertEqual(
            roundTripped.extraFields["customTopLevel"],
            .object(["author": .string("stage-ops"), "revision": .number(9), "locked": .bool(true)])
        )
        XCTAssertEqual(roundTripped.mapping.extraFields["customMappingKey"], .string("wall-a"))
        XCTAssertEqual(
            roundTripped.mapping.warpViews[0].extraFields["customWarpKey"],
            .array([.number(1), .number(2), .number(3)])
        )
        XCTAssertEqual(roundTripped.mapping.warpViews[1].extraFields["customWarpTag"], .string("pillar"))
        XCTAssertEqual(roundTripped.play.extraFields["customPlayKey"], .object(["bpm": .number(128)]))

        let finalShow = try XCTUnwrap(roundTripped.play.show)
        XCTAssertEqual(finalShow.extraFields["showMeta"], .string("v1-stage"))
        XCTAssertEqual(finalShow.scenes[0].extraFields["sceneNote"], .string("opener"))
        XCTAssertEqual(finalShow.clips[1].extraFields["transitionHint"], .string("cut"))

        // Scene A retains all legacy slot + input unknown fields and warp assignments
        let recoveredSceneA = try XCTUnwrap(finalShow.scene(id: sceneA))
        XCTAssertEqual(recoveredSceneA.slots[0].slotID, "SLOT-LEGACY-1")
        XCTAssertEqual(recoveredSceneA.slots[0].selectedWarpIDs, ["W-MAIN"])
        XCTAssertEqual(recoveredSceneA.slots[0].maskWarpIDs, ["W-MASK"])
        XCTAssertEqual(recoveredSceneA.slots[0].maskInverse, true)
        XCTAssertEqual(recoveredSceneA.slots[0].extraFields["customSlotKey"], .string("slot-extra-value"))
        XCTAssertEqual(recoveredSceneA.slots[0].input.extraFields["customInputKey"], .string("keep-me-verbatim"))

        // Active scene B and legacy play.slots / activeSlotIndex remain synchronized
        XCTAssertEqual(finalShow.activeSceneID, sceneB.id)
        let recoveredSceneB = try XCTUnwrap(finalShow.scene(id: sceneB.id))
        XCTAssertEqual(roundTripped.play.slots, recoveredSceneB.slots)
        XCTAssertEqual(roundTripped.play.activeSlotIndex, recoveredSceneB.clampedActiveSlotIndex)
        XCTAssertEqual(roundTripped.play.slots[0].selectedWarpIDs, ["W-MAIN", "W-MASK"])
        XCTAssertEqual(roundTripped.play.slots[0].extraFields["customSlotB"], .number(42))
        XCTAssertEqual(roundTripped.play.slots[0].input.extraFields["customInputB"], .string("scene-b-input"))

        // Clip timing intact
        XCTAssertEqual(finalShow.clips.count, 2)
        XCTAssertEqual(finalShow.clips[0].id, clipA.id)
        XCTAssertEqual(finalShow.clips[0].sourceStartTicks, 0)
        XCTAssertEqual(finalShow.clips[0].durationTicks, 1_800)
        XCTAssertEqual(finalShow.clips[1].id, clipB.id)
        XCTAssertEqual(finalShow.clips[1].sourceStartTicks, 150)
        XCTAssertEqual(finalShow.clips[1].durationTicks, 900)
    }

    func testGate1MalformedShowInputsRejectedByPresetLoaderDecode() throws {
        func assertDecodeRejects(
            show: ShowSection,
            expected expectedError: ShowValidationError,
            file: StaticString = #filePath,
            line: UInt = #line
        ) throws {
            var doc = PresetLoader.makeBuiltIn(.calibrationQuad)
            doc.play.show = show
            let encoder = JSONEncoder()
            let data = try encoder.encode(doc)
            XCTAssertThrowsError(try PresetLoader.decode(from: data), file: file, line: line) { error in
                XCTAssertEqual(error as? ShowValidationError, expectedError, file: file, line: line)
            }
        }

        let validSlot = PresetLoader.makeBuiltIn(.calibrationQuad).play.slots[0]
        let validSceneA = ShowScene(id: "scene-a", name: "Scene A", slots: [validSlot])
        let validSceneB = ShowScene(id: "scene-b", name: "Scene B", slots: [validSlot])

        // 1. Unsupported schema version < 1
        try assertDecodeRejects(
            show: ShowSection(version: 0, activeSceneID: "scene-a", scenes: [validSceneA]),
            expected: .unsupportedSchemaVersion(0)
        )
        try assertDecodeRejects(
            show: ShowSection(version: -3, activeSceneID: "scene-a", scenes: [validSceneA]),
            expected: .unsupportedSchemaVersion(-3)
        )

        // 2. Empty scene list
        try assertDecodeRejects(
            show: ShowSection(version: 1, activeSceneID: "scene-a", scenes: []),
            expected: .noScenes
        )

        // 3. Empty scene ID (blank and whitespace)
        try assertDecodeRejects(
            show: ShowSection(version: 1, activeSceneID: "", scenes: [ShowScene(id: "", name: "Bad", slots: [validSlot])]),
            expected: .emptySceneID
        )
        try assertDecodeRejects(
            show: ShowSection(version: 1, activeSceneID: "   ", scenes: [ShowScene(id: "   ", name: "Bad", slots: [validSlot])]),
            expected: .emptySceneID
        )

        // 4. Duplicate scene ID
        try assertDecodeRejects(
            show: ShowSection(version: 1, activeSceneID: "scene-a", scenes: [validSceneA, validSceneA]),
            expected: .duplicateSceneID("scene-a")
        )

        // 5. Missing active scene ID
        try assertDecodeRejects(
            show: ShowSection(version: 1, activeSceneID: "non-existent", scenes: [validSceneA]),
            expected: .missingActiveScene("non-existent")
        )

        // 6. Empty clip ID
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: 600)]
            ),
            expected: .emptyClipID
        )

        // 7. Duplicate clip ID
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA, validSceneB],
                clips: [
                    ShowClip(id: "dup-clip", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: 600),
                    ShowClip(id: "dup-clip", sceneID: "scene-b", sourceStartTicks: 0, durationTicks: 600)
                ]
            ),
            expected: .duplicateClipID("dup-clip")
        )

        // 8. Dangling clip sceneID
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "clip-dangling", sceneID: "missing-scene", sourceStartTicks: 0, durationTicks: 600)]
            ),
            expected: .danglingClipSceneReference(clipID: "clip-dangling", sceneID: "missing-scene")
        )

        // 9. Non-positive clip duration (0 and negative)
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "clip-zero", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: 0)]
            ),
            expected: .nonPositiveClipDuration(clipID: "clip-zero", durationTicks: 0)
        )
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "clip-neg", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: -120)]
            ),
            expected: .nonPositiveClipDuration(clipID: "clip-neg", durationTicks: -120)
        )

        // 10. Negative sourceStartTicks
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "clip-neg-start", sceneID: "scene-a", sourceStartTicks: -1, durationTicks: 600)]
            ),
            expected: .negativeSourceStart(clipID: "clip-neg-start", sourceStartTicks: -1)
        )

        // 11. Int64.max single-clip sourceStartTicks + durationTicks overflow
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [ShowClip(id: "clip-overflow", sceneID: "scene-a", sourceStartTicks: Int64.max - 10, durationTicks: 100)]
            ),
            expected: .clipTimeOverflow(clipID: "clip-overflow")
        )

        // 12. Int64.max total timeline duration overflow across multiple valid clips
        try assertDecodeRejects(
            show: ShowSection(
                version: 1,
                activeSceneID: "scene-a",
                scenes: [validSceneA],
                clips: [
                    ShowClip(id: "clip-big-1", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: Int64.max - 100),
                    ShowClip(id: "clip-big-2", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: 200)
                ]
            ),
            expected: .timelineDurationOverflow
        )
    }

    func testGate1RecoveryMissingFilesAndInterruptedWriteFallbackToBackup() throws {
        let store = ProjectRecoveryStore(directoryURL: tempDirectoryURL)

        // Missing recovery directory/files returns .empty
        XCTAssertEqual(store.loadLatest(), .empty)

        let docV1 = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: PresetLoader.makeBuiltIn(.starterCube))
        let docV2 = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: PresetLoader.makeBuiltIn(.dualPanels))

        try store.save(docV1)
        try store.save(docV2)
        XCTAssertEqual(store.loadLatest(), .loaded(docV2))

        // Simulate an interrupted/truncated write to the primary recovery file
        let truncatedBytes = Data(#"{"name":"Truncated During Power Loss","mapping":{"#.utf8)
        try truncatedBytes.write(to: store.recoveryFileURL, options: [])

        // Fresh store relaunch must cleanly fall back to valid backup (docV1)
        let relaunched = ProjectRecoveryStore(directoryURL: tempDirectoryURL)
        XCTAssertEqual(relaunched.loadLatest(), .loaded(docV1))

        // Corrupting backup as well reports .corrupted without crashing
        try Data("not-json".utf8).write(to: store.backupFileURL, options: [])
        switch relaunched.loadLatest() {
        case .corrupted(let message):
            XCTAssertFalse(message.isEmpty)
        default:
            XCTFail("Expected .corrupted when both primary and backup are unreadable")
        }
    }

    // MARK: - Gate 2: Shared Geometry, Scene Switching & Cross-Scene Warp Deletion + Undo

    func testGate2SharedGeometryTenABRecallsCornerEditWarpDeletionUndoAndGuards() throws {
        let mainQuadID = "warp-main-quad"
        let maskQuadID = "warp-mask-quad"
        let accentQuadID = "warp-accent-quad"

        let mainQuad = WarpView(
            warpID: mainQuadID,
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.10, y: 0.12),
                NormalizedPoint(x: 0.58, y: 0.14),
                NormalizedPoint(x: 0.56, y: 0.86),
                NormalizedPoint(x: 0.12, y: 0.84)
            ],
            isVisible: true,
            isSelected: true
        )
        let maskQuad = WarpView(
            warpID: maskQuadID,
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.25, y: 0.25),
                NormalizedPoint(x: 0.45, y: 0.25),
                NormalizedPoint(x: 0.45, y: 0.55),
                NormalizedPoint(x: 0.25, y: 0.55)
            ],
            isVisible: true,
            isSelected: false
        )
        let accentQuad = WarpView(
            warpID: accentQuadID,
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.64, y: 0.18),
                NormalizedPoint(x: 0.90, y: 0.18),
                NormalizedPoint(x: 0.90, y: 0.82),
                NormalizedPoint(x: 0.64, y: 0.82)
            ],
            isVisible: true,
            isSelected: false
        )

        let slotA = VisualSlot(
            slotID: "slot-a-1",
            name: "Look A",
            input: VisualInput(kind: .shader, name: "discoTexture"),
            cropRect: NormalizedRect(x: 0.0, y: 0.0, w: 0.5, h: 1.0),
            opacity: 1.0,
            selectedWarpIDs: [mainQuadID, maskQuadID],
            maskWarpIDs: [maskQuadID],
            maskInverse: false,
            borderGlowEnabled: true,
            fxStack: [
                FXItem.make(.kaleido, isEnabled: true, intensity: 0.8, param1: 6.0),
                FXItem.make(.crt, isEnabled: true, intensity: 0.6, param1: 1.0)
            ],
            fxCropSplitIndex: 1
        )

        let initialDoc = MappingDocument(
            name: "Gate 2 Stage",
            mapping: MappingSection(canvasRect: .unit, warpViews: [mainQuad, maskQuad, accentQuad]),
            play: PlaySection(activeSlotIndex: 0, slots: [slotA])
        )

        var session = ShowSession(document: initialDoc, selectedWarpID: mainQuadID)
        let sceneAID = session.activeSceneID
        try session.updateScene(id: sceneAID, name: "Scene A", color: "#8B5CF6")

        // Create Scene B with distinct assignments, mask, crop rect, and pre/post-crop FX
        let sceneB = try session.captureScene(name: "Scene B", color: "#34D399", id: "scene-b")
        session.mutateActiveBank { play in
            play.slots[0].name = "Look B"
            play.slots[0].input = VisualInput(kind: .shader, name: "flowGradient")
            play.slots[0].cropRect = NormalizedRect(x: 0.25, y: 0.2, w: 0.6, h: 0.65)
            play.slots[0].opacity = 0.78
            play.slots[0].selectedWarpIDs = [accentQuadID, maskQuadID]
            play.slots[0].maskWarpIDs = [maskQuadID]
            play.slots[0].maskInverse = true
            play.slots[0].borderGlowEnabled = false
            play.slots[0].fxStack = [
                FXItem.make(.tile, isEnabled: true, intensity: 1.0, param1: 2.0),
                FXItem.make(.invert, isEnabled: true, intensity: 1.0),
                FXItem.make(.vintage, isEnabled: true, intensity: 0.7)
            ]
            play.slots[0].fxCropSplitIndex = 2
        }

        let expectedSlotsA = try XCTUnwrap(session.show.scene(id: sceneAID)?.slots)
        let expectedSlotsB = try XCTUnwrap(session.show.scene(id: sceneB.id)?.slots)
        let originalGeometry = session.document.mapping.warpViews

        // Recall Scene A and Scene B alternately 10 times; geometry stays bit-identical every switch
        for iteration in 0..<10 {
            try session.recallScene(id: sceneAID)
            XCTAssertEqual(session.activeSceneID, sceneAID, "Iteration \(iteration) recall A")
            XCTAssertEqual(session.document.mapping.warpViews, originalGeometry, "Geometry drifted on recall A #\(iteration)")
            XCTAssertEqual(session.document.play.slots, expectedSlotsA)
            XCTAssertEqual(session.document.play.slots[0].selectedWarpIDs, [mainQuadID, maskQuadID])
            XCTAssertEqual(session.document.play.slots[0].maskWarpIDs, [maskQuadID])
            XCTAssertEqual(session.document.play.slots[0].cropRect, NormalizedRect(x: 0.0, y: 0.0, w: 0.5, h: 1.0))
            XCTAssertEqual(session.document.play.slots[0].preCropFX.map(\.postFXKind), [.kaleido])
            XCTAssertEqual(session.document.play.slots[0].postCropFX.map(\.postFXKind), [.crt])

            try session.recallScene(id: sceneB.id)
            XCTAssertEqual(session.activeSceneID, sceneB.id, "Iteration \(iteration) recall B")
            XCTAssertEqual(session.document.mapping.warpViews, originalGeometry, "Geometry drifted on recall B #\(iteration)")
            XCTAssertEqual(session.document.play.slots, expectedSlotsB)
            XCTAssertEqual(session.document.play.slots[0].selectedWarpIDs, [accentQuadID, maskQuadID])
            XCTAssertEqual(session.document.play.slots[0].maskWarpIDs, [maskQuadID])
            XCTAssertEqual(session.document.play.slots[0].cropRect, NormalizedRect(x: 0.25, y: 0.2, w: 0.6, h: 0.65))
            XCTAssertEqual(session.document.play.slots[0].preCropFX.map(\.postFXKind), [.tile, .invert])
            XCTAssertEqual(session.document.play.slots[0].postCropFX.map(\.postFXKind), [.vintage])
        }

        // Move a corner ONCE on the shared main quad and verify BOTH scenes see the updated geometry
        let movedCorner = NormalizedPoint(x: 0.16, y: 0.19)
        session.mutateMapping { mapping in
            mapping.warpViews[0].points[0] = movedCorner
        }
        XCTAssertNotNil(HomographySolver.solve(quad: session.document.mapping.warpViews[0].points))
        XCTAssertEqual(session.document.warpView(id: mainQuadID)?.points[0], movedCorner)

        try session.recallScene(id: sceneAID)
        XCTAssertEqual(session.document.warpView(id: mainQuadID)?.points[0], movedCorner)
        try session.recallScene(id: sceneB.id)
        XCTAssertEqual(session.document.warpView(id: mainQuadID)?.points[0], movedCorner)

        // Delete maskQuad via ShowSession.deleteWarp(id:) -> cleaned across BOTH Scene A & Scene B
        let geometryBeforeDelete = session.document.mapping.warpViews
        XCTAssertTrue(session.deleteWarp(id: maskQuadID))
        XCTAssertNil(session.document.warpView(id: maskQuadID))
        XCTAssertEqual(session.document.mapping.warpViews.count, 2)

        let sceneAAfterDelete = try XCTUnwrap(session.show.scene(id: sceneAID))
        let sceneBAfterDelete = try XCTUnwrap(session.show.scene(id: sceneB.id))
        XCTAssertEqual(sceneAAfterDelete.slots[0].selectedWarpIDs, [mainQuadID])
        XCTAssertTrue(sceneAAfterDelete.slots[0].maskWarpIDs.isEmpty)
        XCTAssertEqual(sceneBAfterDelete.slots[0].selectedWarpIDs, [accentQuadID])
        XCTAssertTrue(sceneBAfterDelete.slots[0].maskWarpIDs.isEmpty)
        XCTAssertEqual(session.document.play.slots[0].selectedWarpIDs, [accentQuadID])
        XCTAssertTrue(session.document.play.slots[0].maskWarpIDs.isEmpty)

        // Undo restores the deleted warp, selections, and masks across BOTH Scene A & Scene B
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.document.mapping.warpViews, geometryBeforeDelete)
        let sceneAAfterUndo = try XCTUnwrap(session.show.scene(id: sceneAID))
        let sceneBAfterUndo = try XCTUnwrap(session.show.scene(id: sceneB.id))
        XCTAssertEqual(sceneAAfterUndo.slots[0].selectedWarpIDs, [mainQuadID, maskQuadID])
        XCTAssertEqual(sceneAAfterUndo.slots[0].maskWarpIDs, [maskQuadID])
        XCTAssertEqual(sceneBAfterUndo.slots[0].selectedWarpIDs, [accentQuadID, maskQuadID])
        XCTAssertEqual(sceneBAfterUndo.slots[0].maskWarpIDs, [maskQuadID])
        XCTAssertEqual(session.document.play.slots[0].selectedWarpIDs, [accentQuadID, maskQuadID])
        XCTAssertEqual(session.document.play.slots[0].maskWarpIDs, [maskQuadID])

        // Deletion guards: scene referenced by timeline cannot be deleted; last scene cannot be deleted
        let refClip = try session.appendClip(sceneID: sceneB.id, durationTicks: 1_200, id: "clip-guard")
        XCTAssertThrowsError(try session.removeScene(id: sceneB.id)) { error in
            XCTAssertEqual(error as? ShowOperationError, .sceneReferencedByTimeline(sceneID: sceneB.id, clipCount: 1))
        }

        try session.removeClip(id: refClip.id)
        try session.removeScene(id: sceneB.id)
        XCTAssertEqual(session.scenes.count, 1)

        XCTAssertThrowsError(try session.removeScene(id: sceneAID)) { error in
            XCTAssertEqual(error as? ShowOperationError, .cannotDeleteLastScene)
        }
    }

    // MARK: - Gate 3: Timeline Sequence, Split, Trim, Reorder, Undo, Edit-All vs Make-Unique, Scrub & Loop

    func testGate3TimelineSequenceSplitTrimReorderUndoUniqueScrubHoldAndLoop() throws {
        // Build Scene A (discoTexture + kaleido) and Scene B (flowGradient + crt)
        var baseDoc = PresetLoader.makeBuiltIn(.calibrationQuad)
        baseDoc.play.slots[0].name = "Slot A"
        baseDoc.play.slots[0].input = VisualInput(kind: .shader, name: "discoTexture")
        baseDoc.play.slots[0].opacity = 1.0
        baseDoc.play.slots[0].fxStack = [FXItem.make(.kaleido, isEnabled: true, intensity: 0.75, param1: 6.0)]
        baseDoc.play.slots[0].fxCropSplitIndex = 0

        var session = ShowSession(document: baseDoc, selectedWarpID: baseDoc.mapping.warpViews[0].warpID)
        let sceneAID = session.activeSceneID
        try session.updateScene(id: sceneAID, name: "Scene A", color: "#8B5CF6")

        let sceneB = try session.captureScene(name: "Scene B", color: "#34D399", id: "scene-b")
        session.mutateActiveBank { play in
            play.slots[0].name = "Slot B"
            play.slots[0].input = VisualInput(kind: .shader, name: "flowGradient")
            play.slots[0].opacity = 0.85
            play.slots[0].fxStack = [FXItem.make(.crt, isEnabled: true, intensity: 0.65, param1: 1.0)]
            play.slots[0].fxCropSplitIndex = 0
        }

        // Recall Scene A as the active editable bank
        try session.recallScene(id: sceneAID)

        // Append sequence: A 3s (1800), B 2s (1200), A 3s (1800) -> total 4800 ticks
        let clipA1 = try session.appendClip(sceneID: sceneAID, durationTicks: 1_800, id: "clip-a1")
        let clipB = try session.appendClip(sceneID: sceneB.id, durationTicks: 1_200, id: "clip-b")
        let clipA2 = try session.appendClip(sceneID: sceneAID, durationTicks: 1_800, id: "clip-a2")
        XCTAssertEqual(session.totalTimelineTicks, 4_800)
        XCTAssertEqual(ShowTimelineEngine.usageCount(ofSceneID: sceneAID, in: session.show), 2)
        XCTAssertEqual(ShowTimelineEngine.usageCount(ofSceneID: sceneB.id, in: session.show), 1)

        // Assert resolve & presentationDocument at 1799 -> A, 1800 -> B, 3000 -> A
        let pos1799 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 1_799, in: session.show))
        XCTAssertEqual(pos1799.clip.id, clipA1.id)
        XCTAssertEqual(pos1799.scene.id, sceneAID)
        XCTAssertEqual(pos1799.clipLocalTicks, 1_799)
        XCTAssertEqual(pos1799.mediaSourceTicks, 1_799)
        XCTAssertFalse(pos1799.isHoldingLastFrame)

        let pos1800 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 1_800, in: session.show))
        XCTAssertEqual(pos1800.clip.id, clipB.id)
        XCTAssertEqual(pos1800.scene.id, sceneB.id)
        XCTAssertEqual(pos1800.clipLocalTicks, 0)
        XCTAssertEqual(pos1800.mediaSourceTicks, 0)
        XCTAssertFalse(pos1800.isHoldingLastFrame)

        let pos3000 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 3_000, in: session.show))
        XCTAssertEqual(pos3000.clip.id, clipA2.id)
        XCTAssertEqual(pos3000.scene.id, sceneAID)
        XCTAssertEqual(pos3000.clipLocalTicks, 0)
        XCTAssertEqual(pos3000.mediaSourceTicks, 0)
        XCTAssertFalse(pos3000.isHoldingLastFrame)

        // Check presentationDocument at 1799 / 1800 / 3000
        session.seek(toTicks: 1_799)
        XCTAssertEqual(session.presentationDocument.play.slots[0].input.name, "discoTexture")
        session.seek(toTicks: 1_800)
        XCTAssertEqual(session.presentationDocument.play.slots[0].input.name, "flowGradient")
        session.seek(toTicks: 3_000)
        XCTAssertEqual(session.presentationDocument.play.slots[0].input.name, "discoTexture")

        // Verify playback stepping NEVER appends to undo stack and NEVER overwrites activeSceneID / document.play.slots
        var playbackIsolationSession = ShowSession(document: session.document, selectedWarpID: session.selectedWarpID)
        let savedActiveSceneID = playbackIsolationSession.activeSceneID
        let savedActiveBankSlots = playbackIsolationSession.document.play.slots
        XCTAssertFalse(playbackIsolationSession.canUndo)
        XCTAssertEqual(savedActiveSceneID, sceneAID)

        playbackIsolationSession.play()
        playbackIsolationSession.stepClock(deltaTicks: 1_800) // lands in Scene B
        playbackIsolationSession.stepClock(deltaTicks: 300)   // 2100 inside Scene B
        XCTAssertEqual(playbackIsolationSession.playheadTicks, 2_100)
        XCTAssertEqual(playbackIsolationSession.presentationDocument.play.slots[0].input.name, "flowGradient")
        XCTAssertFalse(playbackIsolationSession.canUndo, "Playback stepping must never append to undo stack")
        XCTAssertEqual(playbackIsolationSession.activeSceneID, savedActiveSceneID, "Playback must never overwrite activeSceneID")
        XCTAssertEqual(playbackIsolationSession.document.play.slots, savedActiveBankSlots, "Playback must never overwrite document.play.slots")
        playbackIsolationSession.pause()
        XCTAssertFalse(playbackIsolationSession.canUndo)

        // Split B at 2400 -> left B (sourceStart 0, dur 600) and right B (sourceStart 600, dur 600)
        let (leftB, rightB) = try session.splitClip(at: 2_400, rightClipID: "clip-b-right")
        XCTAssertEqual(leftB.id, clipB.id)
        XCTAssertEqual(leftB.sceneID, sceneB.id)
        XCTAssertEqual(leftB.sourceStartTicks, 0)
        XCTAssertEqual(leftB.durationTicks, 600)
        XCTAssertEqual(rightB.id, "clip-b-right")
        XCTAssertEqual(rightB.sceneID, sceneB.id)
        XCTAssertEqual(rightB.sourceStartTicks, 600)
        XCTAssertEqual(rightB.durationTicks, 600)
        XCTAssertEqual(session.clips.count, 4)
        XCTAssertEqual(session.totalTimelineTicks, 4_800)

        let posRightB = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 2_400, in: session.show))
        XCTAssertEqual(posRightB.clip.id, rightB.id)
        XCTAssertEqual(posRightB.clipLocalTicks, 0)
        XCTAssertEqual(posRightB.mediaSourceTicks, 600)

        // Boundary splits at 0, 1800, 2400, 3000, 4800 must all be rejected with .splitAtBoundary
        for boundary in [Int64(0), 1_800, 2_400, 3_000, 4_800] {
            XCTAssertThrowsError(try session.splitClip(at: boundary)) { error in
                XCTAssertEqual(error as? ShowOperationError, .splitAtBoundary(ticks: boundary))
            }
        }
        // Out-of-bounds splits rejected with .splitOutOfBounds
        XCTAssertThrowsError(try session.splitClip(at: -1)) { error in
            XCTAssertEqual(error as? ShowOperationError, .splitOutOfBounds(ticks: -1))
        }
        XCTAssertThrowsError(try session.splitClip(at: 4_801)) { error in
            XCTAssertEqual(error as? ShowOperationError, .splitOutOfBounds(ticks: 4_801))
        }

        // Trim validation: zero/negative duration and negative source start rejected
        XCTAssertThrowsError(try session.trimClip(id: clipA2.id, durationTicks: 0)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidClipDuration(0))
        }
        XCTAssertThrowsError(try session.trimClip(id: clipA2.id, durationTicks: -60)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidClipDuration(-60))
        }
        XCTAssertThrowsError(try session.trimClip(id: clipA2.id, sourceStartTicks: -10)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidSourceStart(-10))
        }

        // Valid trim clamps playheadTicks when timeline shortens
        let clipsBeforeTrim = session.clips
        session.seek(toTicks: 4_800)
        XCTAssertEqual(session.playheadTicks, 4_800)
        let trimmedA2 = try session.trimClip(id: clipA2.id, durationTicks: 1_200)
        XCTAssertEqual(trimmedA2.durationTicks, 1_200)
        XCTAssertEqual(session.totalTimelineTicks, 4_200)
        XCTAssertEqual(session.playheadTicks, 4_200, "Shortening timeline must clamp playheadTicks")

        // Reorder clips
        try session.moveClip(id: clipA2.id, toIndex: 0)
        XCTAssertEqual(session.clips.map(\.id), [clipA2.id, clipA1.id, leftB.id, rightB.id])

        // Undo reorder and undo trim -> exact restoration
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.clips.map(\.id), [clipA1.id, leftB.id, rightB.id, clipA2.id])
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.clips, clipsBeforeTrim)
        XCTAssertEqual(session.totalTimelineTicks, 4_800)

        // Edit Scene A -> BOTH A uses (clip 1 and clip 4) reflect the edit in presentationDocument
        try session.recallScene(id: sceneAID)
        let originalSceneASlotIDs = Set(session.document.play.slots.map(\.slotID))
        session.mutateActiveBank { play in
            play.slots[0].opacity = 0.55
            play.slots[0].fxStack.append(FXItem.make(.invert, isEnabled: true, intensity: 1.0))
        }

        session.seek(toTicks: 600) // Clip A1
        XCTAssertEqual(session.presentationDocument.play.slots[0].opacity, 0.55, accuracy: 1e-6)
        XCTAssertEqual(session.presentationDocument.play.slots[0].fxStack.map(\.postFXKind), [.kaleido, .invert])

        session.seek(toTicks: 3_600) // Clip A2
        XCTAssertEqual(session.presentationDocument.play.slots[0].opacity, 0.55, accuracy: 1e-6)
        XCTAssertEqual(session.presentationDocument.play.slots[0].fxStack.map(\.postFXKind), [.kaleido, .invert])

        // Isolate second A clip via makeClipUnique
        let (uniqueClip, uniqueScene) = try session.makeClipUnique(
            clipID: clipA2.id,
            newSceneName: "Scene A Copy",
            newSceneID: "scene-a-copy"
        )
        XCTAssertEqual(uniqueClip.id, clipA2.id)
        XCTAssertEqual(uniqueClip.sceneID, uniqueScene.id)
        XCTAssertNotEqual(uniqueScene.id, sceneAID)
        XCTAssertEqual(uniqueScene.name, "Scene A Copy")

        // Duplicated slots in unique scene must have fresh, disjoint slot IDs
        let uniqueSlotIDs = Set(uniqueScene.slots.map(\.slotID))
        XCTAssertFalse(uniqueSlotIDs.isEmpty)
        XCTAssertTrue(originalSceneASlotIDs.isDisjoint(with: uniqueSlotIDs), "Unique scene slots must receive fresh IDs")

        // Edit the unique scene and verify clip 1 (original A) is unchanged while clip 4 (A Copy) updates
        try session.recallScene(id: uniqueScene.id)
        session.mutateActiveBank { play in
            play.slots[0].input = VisualInput(kind: .shader, name: "calibrationGrid")
            play.slots[0].opacity = 0.92
            play.slots[0].fxStack = [FXItem.make(.tile, isEnabled: true, intensity: 1.0, param1: 3.0)]
        }

        session.seek(toTicks: 600) // Original Scene A clip
        XCTAssertEqual(session.presentationDocument.play.slots[0].input.name, "discoTexture")
        XCTAssertEqual(session.presentationDocument.play.slots[0].opacity, 0.55, accuracy: 1e-6)
        XCTAssertEqual(session.presentationDocument.play.slots[0].fxStack.map(\.postFXKind), [.kaleido, .invert])
        XCTAssertTrue(originalSceneASlotIDs.contains(session.presentationDocument.play.slots[0].slotID))

        session.seek(toTicks: 3_600) // Isolated Scene A Copy clip
        XCTAssertEqual(session.presentationDocument.play.slots[0].input.name, "calibrationGrid")
        XCTAssertEqual(session.presentationDocument.play.slots[0].opacity, 0.92, accuracy: 1e-6)
        XCTAssertEqual(session.presentationDocument.play.slots[0].fxStack.map(\.postFXKind), [.tile])
        XCTAssertTrue(uniqueSlotIDs.contains(session.presentationDocument.play.slots[0].slotID))

        // Scrub backward across split B and into A -> playheadTicks & mediaSourceTicks move backward cleanly
        session.seek(toTicks: 2_850) // rightB: local 450, sourceStart 600 -> mediaSource 1050
        XCTAssertEqual(session.playheadTicks, 2_850)
        XCTAssertEqual(session.activeTimelinePosition?.clip.id, rightB.id)
        XCTAssertEqual(session.activeTimelinePosition?.mediaSourceTicks, 1_050)

        session.seek(toTicks: 2_550) // rightB: local 150, sourceStart 600 -> mediaSource 750
        XCTAssertEqual(session.playheadTicks, 2_550)
        XCTAssertEqual(session.activeTimelinePosition?.clip.id, rightB.id)
        XCTAssertEqual(session.activeTimelinePosition?.mediaSourceTicks, 750)

        session.seek(toTicks: 1_950) // leftB: local 150, sourceStart 0 -> mediaSource 150
        XCTAssertEqual(session.playheadTicks, 1_950)
        XCTAssertEqual(session.activeTimelinePosition?.clip.id, leftB.id)
        XCTAssertEqual(session.activeTimelinePosition?.mediaSourceTicks, 150)

        session.seek(toTicks: 900) // clipA1: local 900 -> mediaSource 900
        XCTAssertEqual(session.playheadTicks, 900)
        XCTAssertEqual(session.activeTimelinePosition?.clip.id, clipA1.id)
        XCTAssertEqual(session.activeTimelinePosition?.mediaSourceTicks, 900)

        // Hold last frame at end (4800) when not looping
        session.isLooping = false
        session.seek(toTicks: 4_500)
        session.play()
        let endPosition = try XCTUnwrap(session.stepClock(deltaTicks: 600))
        XCTAssertEqual(session.playheadTicks, 4_800)
        XCTAssertTrue(endPosition.isHoldingLastFrame)
        XCTAssertFalse(session.isPlaying)
        XCTAssertEqual(endPosition.clip.id, clipA2.id)

        // Enable loop and step to/past 4800 -> wraps cleanly back to 0 (and handles overshoot)
        session.isLooping = true
        session.seek(toTicks: 4_500)
        session.play()
        let exactWrapPos = try XCTUnwrap(session.stepClock(deltaTicks: 300))
        XCTAssertEqual(session.playheadTicks, 0)
        XCTAssertTrue(session.isPlaying)
        XCTAssertFalse(exactWrapPos.isHoldingLastFrame)
        XCTAssertEqual(exactWrapPos.clip.id, clipA1.id)
        XCTAssertEqual(exactWrapPos.mediaSourceTicks, 0)

        session.seek(toTicks: 4_700)
        let overshootWrapPos = try XCTUnwrap(session.stepClock(deltaTicks: 300))
        XCTAssertEqual(session.playheadTicks, 200)
        XCTAssertTrue(session.isPlaying)
        XCTAssertFalse(overshootWrapPos.isHoldingLastFrame)
        XCTAssertEqual(overshootWrapPos.clip.id, clipA1.id)
        XCTAssertEqual(overshootWrapPos.mediaSourceTicks, 200)
    }
}
