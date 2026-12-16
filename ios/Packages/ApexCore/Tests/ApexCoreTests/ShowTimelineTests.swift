import XCTest
@testable import ApexCore

final class ShowTimelineTests: XCTestCase {
    // MARK: - Helpers

    private func makeSampleDocument() -> MappingDocument {
        let warpA = WarpView(
            warpID: "warp-a",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.1, y: 0.1),
                NormalizedPoint(x: 0.45, y: 0.1),
                NormalizedPoint(x: 0.45, y: 0.9),
                NormalizedPoint(x: 0.1, y: 0.9)
            ],
            isSelected: true
        )
        let warpB = WarpView(
            warpID: "warp-b",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.55, y: 0.1),
                NormalizedPoint(x: 0.9, y: 0.1),
                NormalizedPoint(x: 0.9, y: 0.9),
                NormalizedPoint(x: 0.55, y: 0.9)
            ]
        )
        let slot1 = VisualSlot(
            slotID: "slot-1",
            name: "Primary",
            input: VisualInput(kind: .shader, name: "discoTexture"),
            selectedWarpIDs: ["warp-a", "warp-b"],
            maskWarpIDs: ["warp-b"]
        )
        let slot2 = VisualSlot(
            slotID: "slot-2",
            name: "Secondary",
            input: VisualInput(kind: .video, name: "loopClip", ext: "mp4"),
            selectedWarpIDs: ["warp-b"],
            maskWarpIDs: ["warp-a"]
        )
        return MappingDocument(
            name: "Test Show",
            createdAt: "2026-12-13T00:00:00Z",
            updatedAt: "2026-12-13T00:00:00Z",
            lastMode: "play",
            mapping: MappingSection(canvasRect: .unit, warpViews: [warpA, warpB]),
            play: PlaySection(activeSlotIndex: 0, slots: [slot1, slot2])
        )
    }

    private func makeTwoSceneShow() -> ShowSection {
        let slotA = VisualSlot(
            slotID: "slot-a",
            name: "Scene A Slot",
            input: VisualInput(kind: .shader, name: "discoTexture"),
            selectedWarpIDs: ["warp-a"]
        )
        let slotB = VisualSlot(
            slotID: "slot-b",
            name: "Scene B Slot",
            input: VisualInput(kind: .video, name: "clipB", ext: "mp4"),
            selectedWarpIDs: ["warp-b"]
        )
        let sceneA = ShowScene(
            id: "scene-a",
            name: "Intro",
            color: ShowScenePalette.colorHex(forIndex: 0),
            slots: [slotA],
            activeSlotIndex: 0
        )
        let sceneB = ShowScene(
            id: "scene-b",
            name: "Drop",
            color: ShowScenePalette.colorHex(forIndex: 1),
            slots: [slotB],
            activeSlotIndex: 0
        )
        return ShowSection(
            version: ShowSection.currentSchemaVersion,
            activeSceneID: "scene-a",
            scenes: [sceneA, sceneB],
            clips: [
                ShowClip(id: "clip-1", sceneID: "scene-a", sourceStartTicks: 0, durationTicks: 1_800),
                ShowClip(id: "clip-2", sceneID: "scene-b", sourceStartTicks: 300, durationTicks: 1_200)
            ]
        )
    }

    // MARK: - ShowTime & ShowScenePalette

    func testShowTimeConversionsAndFormatting() {
        XCTAssertEqual(ShowTime.ticksPerSecond, 600)
        XCTAssertEqual(ShowTime.defaultClipDurationTicks, 1_800)
        XCTAssertEqual(ShowTime.minClipDurationTicks, 60)

        XCTAssertEqual(ShowTime.seconds(for: 0), 0.0, accuracy: 1e-12)
        XCTAssertEqual(ShowTime.seconds(for: 1_800), 3.0, accuracy: 1e-12)
        XCTAssertEqual(ShowTime.seconds(for: 900), 1.5, accuracy: 1e-12)

        XCTAssertEqual(ShowTime.ticks(for: 3.0), 1_800)
        XCTAssertEqual(ShowTime.ticks(for: 0.1), 60)
        XCTAssertEqual(ShowTime.ticks(for: -1.5), -900)
        XCTAssertEqual(ShowTime.ticks(for: .nan), 0)
        XCTAssertEqual(ShowTime.ticks(for: .infinity), Int64.max)
        XCTAssertEqual(ShowTime.ticks(for: -.infinity), Int64.min)
        XCTAssertEqual(ShowTime.ticks(for: 1e30), Int64.max)
        XCTAssertEqual(ShowTime.ticks(for: -1e30), Int64.min)

        XCTAssertEqual(ShowTime.formatTimecode(ticks: -600), "00:00.00")
        XCTAssertEqual(ShowTime.formatTimecode(ticks: 0), "00:00.00")
        XCTAssertEqual(ShowTime.formatTimecode(ticks: 1_799), "00:02.99")
        XCTAssertEqual(ShowTime.formatTimecode(ticks: 1_800), "00:03.00")
        XCTAssertEqual(ShowTime.formatTimecode(ticks: 600 * 65 + 300), "01:05.50")
        XCTAssertEqual(ShowTime.formatTimecode(ticks: 600 * 6_000), "100:00.00")
    }

    func testShowScenePaletteIndexing() {
        XCTAssertEqual(ShowScenePalette.defaultColorHex, "#8B5CF6")
        XCTAssertEqual(ShowScenePalette.swatchHexes.count, 8)
        XCTAssertEqual(ShowScenePalette.colorHex(forIndex: 0), "#8B5CF6")
        XCTAssertEqual(ShowScenePalette.colorHex(forIndex: 8), "#8B5CF6")
        XCTAssertEqual(ShowScenePalette.colorHex(forIndex: -1), "#FB7185")
        XCTAssertEqual(ShowScenePalette.colorHex(forIndex: 9), "#34D399")
    }

    // MARK: - Codable & Unknown Fields Round-Trip

    func testShowTypesCodablePreservesUnknownFieldsAndDefaults() throws {
        let json = """
        {
          "name": "Carbon Show",
          "createdAt": "2026-12-13T00:00:00Z",
          "updatedAt": "2026-12-13T00:00:00Z",
          "lastMode": "play",
          "mapping": {
            "canvasRect": { "x": 0, "y": 0, "w": 1, "h": 1 },
            "warpViews": []
          },
          "play": {
            "activeSlotIndex": 0,
            "slots": [],
            "playExtra": "keepMe",
            "show": {
              "version": 1,
              "activeSceneID": "s1",
              "showExtra": { "bpm": 124 },
              "scenes": [
                {
                  "id": "s1",
                  "name": "Opening",
                  "sceneExtra": true,
                  "slots": [
                    {
                      "slotID": "slot-1",
                      "input": { "kind": "shader", "name": "discoTexture" }
                    }
                  ]
                }
              ],
              "clips": [
                {
                  "id": "c1",
                  "sceneID": "s1",
                  "durationTicks": 1800,
                  "clipExtra": [1, 2]
                }
              ]
            }
          }
        }
        """

        let decoded = try PresetLoader.decode(from: Data(json.utf8))
        XCTAssertEqual(decoded.play.extraFields["playExtra"], .string("keepMe"))

        let show = try XCTUnwrap(decoded.play.show)
        XCTAssertEqual(show.version, 1)
        XCTAssertEqual(show.extraFields["showExtra"], .object(["bpm": .number(124)]))
        XCTAssertEqual(show.scenes.count, 1)
        XCTAssertEqual(show.scenes[0].color, ShowScenePalette.defaultColorHex)
        XCTAssertEqual(show.scenes[0].activeSlotIndex, 0)
        XCTAssertEqual(show.scenes[0].extraFields["sceneExtra"], .bool(true))
        XCTAssertEqual(show.clips.count, 1)
        XCTAssertEqual(show.clips[0].sourceStartTicks, 0)
        XCTAssertEqual(show.clips[0].extraFields["clipExtra"], .array([.number(1), .number(2)]))

        // Encode synchronizes active bank from active scene
        let encoded = try PresetLoader.encode(decoded, prettyPrinted: false)
        let roundTripped = try PresetLoader.decode(from: encoded)
        XCTAssertEqual(roundTripped.play.slots.map(\.slotID), ["slot-1"])
        XCTAssertEqual(roundTripped.play.show, show)
        XCTAssertEqual(roundTripped.play.extraFields["playExtra"], .string("keepMe"))
    }

    func testLegacyDocumentEncodesWithoutShowKey() throws {
        let legacy = makeSampleDocument()
        XCTAssertNil(legacy.play.show)

        let data = try PresetLoader.encode(legacy, prettyPrinted: false)
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertFalse(text.contains("\"show\""))

        let decoded = try PresetLoader.decode(from: data)
        XCTAssertNil(decoded.play.show)
        XCTAssertEqual(decoded, legacy)

        let editingDoc = try PresetLoader.decodeForEditing(from: data)
        let migratedShow = try XCTUnwrap(editingDoc.play.show)
        XCTAssertEqual(migratedShow.activeSceneID, ShowTimelineEngine.defaultMigratedSceneID)
        XCTAssertEqual(migratedShow.scenes.count, 1)
        XCTAssertEqual(migratedShow.scenes[0].name, "Scene 1")
        XCTAssertEqual(migratedShow.scenes[0].slots, legacy.play.slots)
        XCTAssertTrue(migratedShow.clips.isEmpty)
    }

    // MARK: - Validation Errors

    func testValidationRejectsAllMalformedShowConditions() throws {
        let validSlot = VisualSlot(slotID: "s-1", input: VisualInput(kind: .shader, name: "discoTexture"))
        let validScene = ShowScene(id: "scene-1", name: "S1", slots: [validSlot])

        // 1. Unsupported schema version
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            version: 0,
            activeSceneID: "scene-1",
            scenes: [validScene]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .unsupportedSchemaVersion(0))
        }

        // 2. No scenes
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: []
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .noScenes)
        }

        // 3. Empty scene ID
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "   ",
            scenes: [ShowScene(id: "   ", name: "Blank")]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .emptySceneID)
        }

        // 4. Duplicate scene ID
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene, ShowScene(id: "scene-1", name: "Dup")]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .duplicateSceneID("scene-1"))
        }

        // 5. Empty slot ID
        let emptySlotScene = ShowScene(
            id: "scene-1",
            name: "S1",
            slots: [VisualSlot(slotID: " ", input: VisualInput(kind: .shader, name: "discoTexture"))]
        )
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [emptySlotScene]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .emptySlotID(sceneID: "scene-1"))
        }

        // 6. Duplicate slot ID within a scene
        let dupSlotScene = ShowScene(
            id: "scene-1",
            name: "S1",
            slots: [validSlot, validSlot]
        )
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [dupSlotScene]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .duplicateSlotID(sceneID: "scene-1", slotID: "s-1"))
        }

        // 7. Missing active scene
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "ghost-scene",
            scenes: [validScene]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .missingActiveScene("ghost-scene"))
        }

        // 8. Empty clip ID
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "", sceneID: "scene-1", durationTicks: 600)]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .emptyClipID)
        }

        // 9. Duplicate clip ID
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [
                ShowClip(id: "c1", sceneID: "scene-1", durationTicks: 600),
                ShowClip(id: "c1", sceneID: "scene-1", durationTicks: 600)
            ]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .duplicateClipID("c1"))
        }

        // 10. Dangling clip scene reference
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "c1", sceneID: "missing-scene", durationTicks: 600)]
        ))) { error in
            XCTAssertEqual(
                error as? ShowValidationError,
                .danglingClipSceneReference(clipID: "c1", sceneID: "missing-scene")
            )
        }

        // 11. Zero / negative clip duration
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "c1", sceneID: "scene-1", durationTicks: 0)]
        ))) { error in
            XCTAssertEqual(
                error as? ShowValidationError,
                .nonPositiveClipDuration(clipID: "c1", durationTicks: 0)
            )
        }

        // 12. Negative source start
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "c1", sceneID: "scene-1", sourceStartTicks: -10, durationTicks: 600)]
        ))) { error in
            XCTAssertEqual(
                error as? ShowValidationError,
                .negativeSourceStart(clipID: "c1", sourceStartTicks: -10)
            )
        }

        // 13. Clip time overflow (sourceStart + duration > Int64.max)
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "c-ovf", sceneID: "scene-1", sourceStartTicks: Int64.max - 5, durationTicks: 10)]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .clipTimeOverflow(clipID: "c-ovf"))
        }

        // 14. Total timeline duration overflow
        XCTAssertThrowsError(try ShowTimelineEngine.validate(show: ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [
                ShowClip(id: "c1", sceneID: "scene-1", durationTicks: Int64.max - 5),
                ShowClip(id: "c2", sceneID: "scene-1", durationTicks: 10)
            ]
        ))) { error in
            XCTAssertEqual(error as? ShowValidationError, .timelineDurationOverflow)
        }

        // 15. PresetLoader.decode enforces show validation on load
        var badDoc = makeSampleDocument()
        badDoc.play.show = ShowSection(
            activeSceneID: "scene-1",
            scenes: [validScene],
            clips: [ShowClip(id: "bad-clip", sceneID: "dangling", durationTicks: 600)]
        )
        let rawEncoded = try JSONEncoder().encode(badDoc)
        XCTAssertThrowsError(try PresetLoader.decode(from: rawEncoded)) { error in
            XCTAssertEqual(
                error as? ShowValidationError,
                .danglingClipSceneReference(clipID: "bad-clip", sceneID: "dangling")
            )
        }
    }

    // MARK: - Contiguous Half-Open Resolution

    func testContiguousHalfOpenTimelineResolution() throws {
        var show = makeTwoSceneShow()
        // Clip 0: [0, 1800) scene-a, sourceStart 0
        // Clip 1: [1800, 3000) scene-b, sourceStart 300

        // Empty timeline resolves nil
        var emptyShow = show
        emptyShow.clips = []
        XCTAssertNil(ShowTimelineEngine.resolve(ticks: 0, in: emptyShow))

        // Negative & 0 -> start of clip 0
        let atNeg = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: -50, in: show))
        XCTAssertEqual(atNeg.clipIndex, 0)
        XCTAssertEqual(atNeg.clip.id, "clip-1")
        XCTAssertEqual(atNeg.scene.id, "scene-a")
        XCTAssertEqual(atNeg.clipLocalTicks, 0)
        XCTAssertEqual(atNeg.mediaSourceTicks, 0)
        XCTAssertFalse(atNeg.isHoldingLastFrame)

        // 1799 -> last tick inside clip 0
        let at1799 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 1_799, in: show))
        XCTAssertEqual(at1799.clipIndex, 0)
        XCTAssertEqual(at1799.scene.id, "scene-a")
        XCTAssertEqual(at1799.clipLocalTicks, 1_799)
        XCTAssertEqual(at1799.mediaSourceTicks, 1_799)
        XCTAssertEqual(at1799.remainingClipSeconds, 1.0 / 600.0, accuracy: 1e-12)
        XCTAssertFalse(at1799.isHoldingLastFrame)

        // 1800 -> exact boundary transitions to clip 1 (half-open [0, 1800), [1800, 3000))
        let at1800 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 1_800, in: show))
        XCTAssertEqual(at1800.clipIndex, 1)
        XCTAssertEqual(at1800.clip.id, "clip-2")
        XCTAssertEqual(at1800.scene.id, "scene-b")
        XCTAssertEqual(at1800.clipStartTicks, 1_800)
        XCTAssertEqual(at1800.clipEndTicks, 3_000)
        XCTAssertEqual(at1800.clipLocalTicks, 0)
        XCTAssertEqual(at1800.mediaSourceTicks, 300)
        XCTAssertEqual(at1800.mediaSourceSeconds, 0.5, accuracy: 1e-12)
        XCTAssertEqual(at1800.remainingClipSeconds, 2.0, accuracy: 1e-12)
        XCTAssertFalse(at1800.isHoldingLastFrame)

        // 3000 (end) -> holds last frame of clip 1
        let at3000 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 3_000, in: show))
        XCTAssertEqual(at3000.clipIndex, 1)
        XCTAssertEqual(at3000.scene.id, "scene-b")
        XCTAssertEqual(at3000.clipLocalTicks, 1_200)
        XCTAssertEqual(at3000.mediaSourceTicks, 1_500)
        XCTAssertEqual(at3000.remainingClipSeconds, 0.0, accuracy: 1e-12)
        XCTAssertTrue(at3000.isHoldingLastFrame)

        // Beyond end -> still holds last frame
        let at9999 = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 9_999, in: show))
        XCTAssertEqual(at9999, at3000)

        // Verify totalDurationTicks
        XCTAssertEqual(try ShowTimelineEngine.totalDurationTicks(for: show.clips), 3_000)
        show.clips[1].durationTicks = 0
        XCTAssertThrowsError(try ShowTimelineEngine.totalDurationTicks(for: show.clips))
    }

    // MARK: - Split, Trim, Reorder, Duplicate, Make Unique

    func testSplitAt2400PreservesMediaContinuityAndRejectsBoundaries() throws {
        var show = makeTwoSceneShow()
        // Clip 0: [0, 1800), Clip 1: [1800, 3600) with sourceStart 0
        show.clips[1] = ShowClip(id: "clip-2", sceneID: "scene-b", sourceStartTicks: 0, durationTicks: 1_800)

        // Boundary rejections
        for boundary in [Int64(0), Int64(1_800), Int64(3_600)] {
            XCTAssertThrowsError(try ShowTimelineEngine.splitClip(at: boundary, in: &show)) { error in
                XCTAssertEqual(error as? ShowOperationError, .splitAtBoundary(ticks: boundary))
            }
        }

        // Out of bounds rejections
        for oob in [Int64(-1), Int64(3_601)] {
            XCTAssertThrowsError(try ShowTimelineEngine.splitClip(at: oob, in: &show)) { error in
                XCTAssertEqual(error as? ShowOperationError, .splitOutOfBounds(ticks: oob))
            }
        }

        // Valid split at 2400 -> left duration 600 (sourceStart 0), right duration 1200 (sourceStart 600)
        let (left, right) = try ShowTimelineEngine.splitClip(at: 2_400, rightClipID: "clip-2-right", in: &show)
        XCTAssertEqual(show.clips.count, 3)
        XCTAssertEqual(left.id, "clip-2")
        XCTAssertEqual(left.sourceStartTicks, 0)
        XCTAssertEqual(left.durationTicks, 600)

        XCTAssertEqual(right.id, "clip-2-right")
        XCTAssertEqual(right.sceneID, "scene-b")
        XCTAssertEqual(right.sourceStartTicks, 600)
        XCTAssertEqual(right.durationTicks, 1_200)

        // Verify media source ticks stay continuous across the cut (2399 -> 599, 2400 -> 600)
        let beforeCut = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 2_399, in: show))
        let atCut = try XCTUnwrap(ShowTimelineEngine.resolve(ticks: 2_400, in: show))
        XCTAssertEqual(beforeCut.mediaSourceTicks, 599)
        XCTAssertEqual(atCut.mediaSourceTicks, 600)
        XCTAssertEqual(atCut.clip.id, "clip-2-right")
    }

    func testSplitClipCutsAutomationCurvesLikeWeb() throws {
        var show = makeTwoSceneShow()
        let index = try XCTUnwrap(show.clips.firstIndex { $0.id == "clip-2" })
        let original = ClipParamLane(id: "lane", slotID: "s1", param: .opacity, keyframes: [
            ParamKeyframe(id: "a", time: 0, value: 0, bend: -0.7),
            ParamKeyframe(id: "b", time: 0.6, value: 1, bend: 0.4),
            ParamKeyframe(id: "c", time: 1, value: 0.2)
        ])
        show.clips[index].paramLanes = [original]
        let duration = show.clips[index].durationTicks

        // clip-2 runs 1800..<3600, so a cut at 2400 is a third of the way in.
        let (left, right) = try ShowTimelineEngine.splitClip(at: 2_400, rightClipID: "clip-2-right", in: &show)
        let ratio = Double(left.durationTicks) / Double(duration)
        let leftLane = try XCTUnwrap(left.paramLanes.first)
        let rightLane = try XCTUnwrap(right.paramLanes.first)

        // Each half replays only its own stretch of the original curve: exact at the cut and at the
        // refitted midpoint, and close elsewhere (a bend refit matches the midpoint, as on web).
        let cutValue = original.evaluate(at: ratio)
        XCTAssertEqual(leftLane.evaluate(at: 1), cutValue, accuracy: 1e-12)
        XCTAssertEqual(rightLane.evaluate(at: 0), cutValue, accuracy: 1e-12)
        XCTAssertEqual(leftLane.evaluate(at: 0), original.evaluate(at: 0), accuracy: 1e-12)
        XCTAssertEqual(rightLane.evaluate(at: 1), original.evaluate(at: 1), accuracy: 1e-12)
        XCTAssertEqual(leftLane.evaluate(at: 0.5), original.evaluate(at: 0.5 * ratio), accuracy: 1e-9)
        for f in stride(from: 0.0, through: 1.0, by: 0.125) {
            XCTAssertEqual(leftLane.evaluate(at: f), original.evaluate(at: f * ratio), accuracy: 0.02)
            XCTAssertEqual(rightLane.evaluate(at: f), original.evaluate(at: ratio + f * (1 - ratio)), accuracy: 0.02)
        }
        XCTAssertEqual(leftLane.id, "lane")
        XCTAssertNotEqual(rightLane.id, "lane")
        XCTAssertEqual(show.clips.first { $0.id == "clip-2-right" }?.paramLanes.first?.id, rightLane.id)
    }

    func testTrimMoveDuplicateAndMakeClipUnique() throws {
        var show = makeTwoSceneShow()

        // Trim rejects non-positive duration, negative source start, and overflow
        XCTAssertThrowsError(try ShowTimelineEngine.trimClip(id: "clip-1", durationTicks: 0, in: &show)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidClipDuration(0))
        }
        XCTAssertThrowsError(try ShowTimelineEngine.trimClip(id: "clip-1", sourceStartTicks: -5, in: &show)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidSourceStart(-5))
        }
        XCTAssertThrowsError(try ShowTimelineEngine.trimClip(
            id: "clip-1",
            sourceStartTicks: Int64.max - 10,
            durationTicks: 20,
            in: &show
        )) { error in
            XCTAssertEqual(error as? ShowOperationError, .timelineOverflow)
        }

        // Valid trim
        let trimmed = try ShowTimelineEngine.trimClip(id: "clip-1", sourceStartTicks: 120, durationTicks: 900, in: &show)
        XCTAssertEqual(trimmed.sourceStartTicks, 120)
        XCTAssertEqual(trimmed.durationTicks, 900)

        // Duplicate clip-1 so scene-a has 2 clips referencing it
        let dupClip = try ShowTimelineEngine.duplicateClip(id: "clip-1", newID: "clip-1-dup", in: &show)
        XCTAssertEqual(dupClip.sceneID, "scene-a")
        XCTAssertEqual(ShowTimelineEngine.usageCount(ofSceneID: "scene-a", in: show), 2)

        // Move clip-1-dup to end
        try ShowTimelineEngine.moveClip(id: "clip-1-dup", toIndex: 2, in: &show)
        XCTAssertEqual(show.clips.map(\.id), ["clip-1", "clip-2", "clip-1-dup"])

        // Invalid destination index
        XCTAssertThrowsError(try ShowTimelineEngine.moveClip(id: "clip-1", toIndex: 5, in: &show)) { error in
            XCTAssertEqual(error as? ShowOperationError, .invalidDestinationIndex(5))
        }

        // Make clip-1-dup unique -> creates new scene with fresh slot IDs and rebinds ONLY clip-1-dup
        let originalSceneSlots = try XCTUnwrap(show.scene(id: "scene-a")).slots.map(\.slotID)
        let (reboundClip, uniqueScene) = try ShowTimelineEngine.makeClipUnique(
            clipID: "clip-1-dup",
            newSceneName: "Intro Solo",
            newSceneID: "scene-a-solo",
            in: &show
        )
        XCTAssertEqual(reboundClip.id, "clip-1-dup")
        XCTAssertEqual(reboundClip.sceneID, "scene-a-solo")
        XCTAssertEqual(uniqueScene.name, "Intro Solo")
        XCTAssertEqual(uniqueScene.slots.count, originalSceneSlots.count)
        XCTAssertTrue(Set(uniqueScene.slots.map(\.slotID)).isDisjoint(with: Set(originalSceneSlots)))

        // Original clip-1 still references scene-a
        XCTAssertEqual(show.clips.first(where: { $0.id == "clip-1" })?.sceneID, "scene-a")
        XCTAssertEqual(ShowTimelineEngine.usageCount(ofSceneID: "scene-a", in: show), 1)
        XCTAssertEqual(ShowTimelineEngine.usageCount(ofSceneID: "scene-a-solo", in: show), 1)
    }

    // MARK: - Scene Operations, Fresh Slot IDs & Blocked Deletion

    func testSceneOperationsFreshSlotIDsAndBlockedDeletion() throws {
        var doc = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: makeSampleDocument())
        let scene1 = try XCTUnwrap(doc.play.show?.scenes.first)
        let scene1SlotIDs = Set(scene1.slots.map(\.slotID))

        // Deleting last remaining scene is blocked
        XCTAssertThrowsError(try ShowTimelineEngine.removeScene(id: scene1.id, in: &doc)) { error in
            XCTAssertEqual(error as? ShowOperationError, .cannotDeleteLastScene)
        }

        // Capture creates fresh slot IDs and activates captured scene
        let captured = try ShowTimelineEngine.captureScene(name: "Chorus", id: "scene-chorus", in: &doc)
        let capturedSlotIDs = Set(captured.slots.map(\.slotID))
        XCTAssertEqual(captured.slots.count, scene1.slots.count)
        XCTAssertTrue(capturedSlotIDs.isDisjoint(with: scene1SlotIDs))
        XCTAssertEqual(doc.play.show?.activeSceneID, "scene-chorus")
        XCTAssertEqual(Set(doc.play.slots.map(\.slotID)), capturedSlotIDs)

        // Duplicate scene also creates fresh slot IDs
        let duplicated = try ShowTimelineEngine.duplicateScene(id: "scene-chorus", newID: "scene-chorus-copy", in: &doc)
        let duplicatedSlotIDs = Set(duplicated.slots.map(\.slotID))
        XCTAssertTrue(duplicatedSlotIDs.isDisjoint(with: capturedSlotIDs))
        XCTAssertTrue(duplicatedSlotIDs.isDisjoint(with: scene1SlotIDs))

        // Empty scene name rejected
        XCTAssertThrowsError(try ShowTimelineEngine.updateScene(id: "scene-chorus", name: "   ", in: &doc)) { error in
            XCTAssertEqual(error as? ShowOperationError, .emptySceneName)
        }

        // Reference scene-chorus in two clips -> deletion blocked with clip count 2
        try ShowTimelineEngine.appendClip(sceneID: "scene-chorus", durationTicks: 1_200, id: "c1", in: &doc)
        try ShowTimelineEngine.appendClip(sceneID: "scene-chorus", durationTicks: 600, id: "c2", in: &doc)
        XCTAssertThrowsError(try ShowTimelineEngine.removeScene(id: "scene-chorus", in: &doc)) { error in
            XCTAssertEqual(
                error as? ShowOperationError,
                .sceneReferencedByTimeline(sceneID: "scene-chorus", clipCount: 2)
            )
        }

        // Removing unreferenced scene succeeds
        try ShowTimelineEngine.removeScene(id: "scene-chorus-copy", in: &doc)
        XCTAssertEqual(doc.play.show?.scenes.map(\.id), [scene1.id, "scene-chorus"])

        // Recall switches active bank back to scene 1
        try ShowTimelineEngine.recallScene(id: scene1.id, in: &doc)
        XCTAssertEqual(doc.play.show?.activeSceneID, scene1.id)
        XCTAssertEqual(Set(doc.play.slots.map(\.slotID)), scene1SlotIDs)
    }

    // MARK: - Cross-Scene Warp Deletion + Undo

    func testDeleteWarpRemovesReferencesAcrossAllScenesAndRestoresOnUndo() throws {
        var session = ShowSession(document: makeSampleDocument(), selectedWarpID: "warp-b")
        _ = try session.captureScene(name: "Scene 2", id: "scene-2")

        // Verify both scenes reference warp-b in selectedWarpIDs and maskWarpIDs
        for scene in session.scenes {
            XCTAssertTrue(scene.slots.contains(where: { $0.selectedWarpIDs.contains("warp-b") }))
            XCTAssertTrue(scene.slots.contains(where: { $0.maskWarpIDs.contains("warp-b") }))
        }

        let deleted = session.deleteWarp(id: "warp-b")
        XCTAssertTrue(deleted)
        XCTAssertEqual(session.document.mapping.warpViews.map(\.warpID), ["warp-a"])
        XCTAssertEqual(session.selectedWarpID, "warp-a")

        // Play bank and every scene must have zero references to warp-b
        XCTAssertFalse(session.document.play.slots.contains(where: {
            $0.selectedWarpIDs.contains("warp-b") || $0.maskWarpIDs.contains("warp-b")
        }))
        for scene in session.scenes {
            XCTAssertFalse(scene.slots.contains(where: {
                $0.selectedWarpIDs.contains("warp-b") || $0.maskWarpIDs.contains("warp-b")
            }))
        }

        // Undo restores warp-b, selectedWarpID, and all cross-scene references
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.document.mapping.warpViews.map(\.warpID), ["warp-a", "warp-b"])
        XCTAssertEqual(session.selectedWarpID, "warp-b")
        for scene in session.scenes {
            XCTAssertTrue(scene.slots.contains(where: { $0.selectedWarpIDs.contains("warp-b") }))
            XCTAssertTrue(scene.slots.contains(where: { $0.maskWarpIDs.contains("warp-b") }))
        }
    }

    // MARK: - ShowSession Invariants (Playback, Loop, Hold, Undo Isolation, Bank Sync)

    func testShowSessionPlaybackNeverWritesUndoOrOverwritesActiveScene() throws {
        var doc = makeSampleDocument()
        doc.play.show = makeTwoSceneShow()
        ShowTimelineEngine.synchronizeActiveBankFromShow(&doc.play)

        var session = ShowSession(document: doc, selectedWarpID: "warp-a")
        XCTAssertFalse(session.canUndo)
        XCTAssertEqual(session.activeSceneID, "scene-a")
        XCTAssertEqual(session.document.play.slots.map(\.slotID), ["slot-a"])

        // Live mode presentation shows active scene A
        XCTAssertEqual(session.presentationDocument.play.slots.map(\.slotID), ["slot-a"])

        // Play and step into clip 2 (scene-b)
        session.play()
        XCTAssertTrue(session.isPlaying)
        XCTAssertTrue(session.isTimelinePreviewActive)

        let pos = try XCTUnwrap(session.stepClock(deltaTicks: 2_100))
        XCTAssertEqual(pos.scene.id, "scene-b")
        XCTAssertEqual(pos.clipLocalTicks, 300)
        XCTAssertEqual(pos.mediaSourceTicks, 600)

        // Presentation reflects clip 2's scene-b, while document active bank & scene stay scene-a!
        XCTAssertEqual(session.presentationDocument.play.slots.map(\.slotID), ["slot-b"])
        XCTAssertEqual(session.activeSceneID, "scene-a")
        XCTAssertEqual(session.document.play.slots.map(\.slotID), ["slot-a"])
        XCTAssertFalse(session.canUndo)

        // Non-looping playback reaching end stops and holds last frame
        let endPos = try XCTUnwrap(session.stepClock(deltaTicks: 2_000))
        XCTAssertFalse(session.isPlaying)
        XCTAssertEqual(session.playheadTicks, 3_000)
        XCTAssertTrue(endPos.isHoldingLastFrame)
        XCTAssertEqual(session.presentationDocument.play.slots.map(\.slotID), ["slot-b"])

        // Seek & restartTimeline never write undo or overwrite active scene
        session.seek(toTicks: 900)
        XCTAssertEqual(session.playheadTicks, 900)
        XCTAssertEqual(session.presentationDocument.play.slots.map(\.slotID), ["slot-a"])
        session.restartTimeline()
        XCTAssertEqual(session.playheadTicks, 0)
        session.pause()
        XCTAssertFalse(session.canUndo)
        XCTAssertEqual(session.activeSceneID, "scene-a")
    }

    func testShowSessionLoopingAndTimelineMutationPauseClamp() throws {
        var doc = makeSampleDocument()
        doc.play.show = makeTwoSceneShow()
        ShowTimelineEngine.synchronizeActiveBankFromShow(&doc.play)

        var session = ShowSession(document: doc, isLooping: true)
        session.play()
        _ = session.stepClock(deltaTicks: 2_900)
        XCTAssertEqual(session.playheadTicks, 2_900)
        XCTAssertTrue(session.isPlaying)

        // Wrap around 3000 -> 150 while remaining playing
        let wrapped = try XCTUnwrap(session.stepClock(deltaTicks: 250))
        XCTAssertEqual(session.playheadTicks, 150)
        XCTAssertTrue(session.isPlaying)
        XCTAssertEqual(wrapped.scene.id, "scene-a")
        XCTAssertFalse(wrapped.isHoldingLastFrame)

        // Move playhead to 2500, start playing, then remove clip-2 (total shrinks from 3000 -> 1800)
        session.seek(toTicks: 2_500)
        session.play()
        XCTAssertTrue(session.isPlaying)

        _ = try session.removeClip(id: "clip-2")
        XCTAssertFalse(session.isPlaying)
        XCTAssertEqual(session.totalTimelineTicks, 1_800)
        XCTAssertEqual(session.playheadTicks, 1_800) // Clamped to shortened timeline!

        // Toggle isLooping off, then undo clip removal -> isLooping must NOT be undone!
        session.isLooping = false
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.totalTimelineTicks, 3_000)
        XCTAssertFalse(session.isLooping)
        XCTAssertFalse(session.isPlaying)

        // Redo while playhead is at 2900 -> playhead clamps back to 1800!
        session.seek(toTicks: 2_900)
        XCTAssertTrue(session.redo())
        XCTAssertEqual(session.totalTimelineTicks, 1_800)
        XCTAssertEqual(session.playheadTicks, 1_800)
    }

    func testShowSessionMutateActiveBankSyncsAndUndoGroupsCollapse() throws {
        var session = ShowSession(document: makeSampleDocument(), selectedWarpID: "warp-a")
        XCTAssertEqual(session.activeScene?.slots.count, 2)

        session.beginUndoGroup()
        session.mutateActiveBank { play in
            play.slots[0].opacity = 0.5
        }
        session.mutateActiveBank { play in
            play.slots[0].opacity = 0.25
            play.activeSlotIndex = 1
        }
        session.endUndoGroup()

        XCTAssertEqual(session.document.play.slots[0].opacity, 0.25, accuracy: 1e-12)
        XCTAssertEqual(session.activeScene?.slots[0].opacity ?? -1, 0.25, accuracy: 1e-12)
        XCTAssertEqual(session.activeScene?.activeSlotIndex, 1)

        // Single undo reverts the entire undo group back to opacity 1.0 and activeSlotIndex 0
        XCTAssertTrue(session.undo())
        XCTAssertFalse(session.canUndo)
        XCTAssertEqual(session.document.play.slots[0].opacity, 1.0, accuracy: 1e-12)
        XCTAssertEqual(session.activeScene?.slots[0].opacity ?? -1, 1.0, accuracy: 1e-12)
        XCTAssertEqual(session.activeScene?.activeSlotIndex, 0)
    }
}
