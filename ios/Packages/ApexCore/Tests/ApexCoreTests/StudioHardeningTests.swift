import XCTest
@testable import ApexCore

final class StudioHardeningTests: XCTestCase {
    private func repoRootURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // ApexCoreTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // ApexCore
            .deletingLastPathComponent() // Packages
            .deletingLastPathComponent() // ios
            .deletingLastPathComponent() // repo root
    }

    // MARK: - Legacy Imports & Typed Import Outcomes

    func testTypedImportSuccessForAllSixShippedLegacyPresets() throws {
        let presetsDir = repoRootURL().appendingPathComponent("lazylighting/presets")
        let files = [
            "preset-design-box.mapping.json",
            "preset-design-tiles.mapping.json",
            "preset-gift-tower.mapping.json",
            "preset-holiday-house.mapping.json",
            "preset-welcome.mapping.json",
            "preset-wrapped-presents.mapping.json"
        ]

        for filename in files {
            let data = try Data(contentsOf: presetsDir.appendingPathComponent(filename))
            let result = PresetLoader.importDocument(from: data)

            guard case .success(let imported) = result else {
                XCTFail("Expected typed success for \(filename), got \(result)")
                continue
            }

            XCTAssertTrue(imported.migratedLegacyShow, "\(filename) should report legacy migration")
            XCTAssertGreaterThan(imported.warpCount, 0)
            XCTAssertEqual(imported.sceneCount, 1)
            XCTAssertEqual(imported.clipCount, 0)
            XCTAssertNotNil(imported.document.play.show)
            XCTAssertTrue(imported.document.play.slots.allSatisfy(\.isVisible))

            // Re-encoding and re-importing should report migratedLegacyShow == false
            let encoded = try PresetLoader.encode(imported.document, prettyPrinted: false)
            let roundTrip = PresetLoader.importDocument(from: encoded)
            guard case .success(let reimported) = roundTrip else {
                XCTFail("Expected round-trip import success for \(filename)")
                continue
            }
            XCTAssertFalse(reimported.migratedLegacyShow)
            XCTAssertEqual(reimported.document, imported.document)
        }
    }

    func testTypedImportRejectsInvalidJSONFutureVersionAndMalformedLegacyIDs() throws {
        // 1. Corrupt JSON
        if case .failure(.invalidJSON) = PresetLoader.importDocument(from: Data("{not json".utf8)) {
            // expected
        } else {
            XCTFail("Expected invalidJSON failure")
        }

        // 2. Future unsupported show schema version
        var futureDoc = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: PresetLoader.makeBuiltIn(.starterCube))
        futureDoc.play.show?.version = ShowSection.currentSchemaVersion + 1
        let futureData = try JSONEncoder().encode(futureDoc)
        XCTAssertEqual(
            PresetLoader.importDocument(from: futureData),
            .failure(.validationFailed(.unsupportedSchemaVersion(ShowSection.currentSchemaVersion + 1)))
        )

        // 3. Legacy file (play.show == nil) with empty warpID
        var emptyWarpDoc = PresetLoader.makeBuiltIn(.calibrationQuad)
        emptyWarpDoc.mapping.warpViews[0].warpID = "   "
        let emptyWarpData = try JSONEncoder().encode(emptyWarpDoc)
        XCTAssertEqual(
            PresetLoader.importDocument(from: emptyWarpData),
            .failure(.validationFailed(.emptyWarpID))
        )

        // 4. Legacy file with duplicate warpID
        var dupWarpDoc = PresetLoader.makeBuiltIn(.dualPanels)
        dupWarpDoc.mapping.warpViews[1].warpID = dupWarpDoc.mapping.warpViews[0].warpID
        let dupWarpData = try JSONEncoder().encode(dupWarpDoc)
        XCTAssertEqual(
            PresetLoader.importDocument(from: dupWarpData),
            .failure(.validationFailed(.duplicateWarpID(dupWarpDoc.mapping.warpViews[0].warpID)))
        )

        // 5. Legacy file (play.show == nil) with empty slotID
        var emptySlotDoc = PresetLoader.makeBuiltIn(.starterCube)
        emptySlotDoc.play.slots[0].slotID = ""
        let emptySlotData = try JSONEncoder().encode(emptySlotDoc)
        XCTAssertEqual(
            PresetLoader.importDocument(from: emptySlotData),
            .failure(.validationFailed(.emptySlotID(sceneID: ShowTimelineEngine.defaultMigratedSceneID)))
        )

        // 6. Legacy file (play.show == nil) with duplicate slotID
        var dupSlotDoc = PresetLoader.makeBuiltIn(.dualPanels)
        dupSlotDoc.play.slots[1].slotID = dupSlotDoc.play.slots[0].slotID
        let dupSlotData = try JSONEncoder().encode(dupSlotDoc)
        XCTAssertEqual(
            PresetLoader.importDocument(from: dupSlotData),
            .failure(.validationFailed(.duplicateSlotID(
                sceneID: ShowTimelineEngine.defaultMigratedSceneID,
                slotID: dupSlotDoc.play.slots[0].slotID
            )))
        )
    }

    // MARK: - Safe Timeline Bounds, ID Validation & Undo

    func testCallerSuppliedEmptyAndDuplicateIdentifiersAreRejected() throws {
        var doc = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: PresetLoader.makeBuiltIn(.starterCube))
        let existingSceneID = try XCTUnwrap(doc.play.show?.activeSceneID)

        XCTAssertThrowsError(
            try ShowTimelineEngine.captureScene(name: "Bad", id: "  ", in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .emptyIdentifier(kind: "scene"))
        }

        XCTAssertThrowsError(
            try ShowTimelineEngine.captureScene(name: "Dup", id: existingSceneID, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "scene", id: existingSceneID))
        }

        XCTAssertThrowsError(
            try ShowTimelineEngine.duplicateScene(id: existingSceneID, newID: existingSceneID, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "scene", id: existingSceneID))
        }

        let clip = try ShowTimelineEngine.appendClip(sceneID: existingSceneID, durationTicks: 1_200, id: "clip-1", in: &doc)

        XCTAssertThrowsError(
            try ShowTimelineEngine.appendClip(sceneID: existingSceneID, durationTicks: 600, id: clip.id, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "clip", id: clip.id))
        }

        XCTAssertThrowsError(
            try ShowTimelineEngine.duplicateClip(id: clip.id, newID: clip.id, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "clip", id: clip.id))
        }

        XCTAssertThrowsError(
            try ShowTimelineEngine.splitClip(at: 600, rightClipID: clip.id, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "clip", id: clip.id))
        }

        XCTAssertThrowsError(
            try ShowTimelineEngine.makeClipUnique(clipID: clip.id, newSceneID: existingSceneID, in: &doc)
        ) { error in
            XCTAssertEqual(error as? ShowOperationError, .duplicateIdentifier(kind: "scene", id: existingSceneID))
        }
    }

    func testSplitClipRejectsOverflowTimelineWithoutSilentSaturation() {
        let scene = ShowScene(id: "s1", name: "Scene 1")
        var show = ShowSection(
            activeSceneID: "s1",
            scenes: [scene],
            clips: [
                ShowClip(id: "c1", sceneID: "s1", sourceStartTicks: 0, durationTicks: Int64.max - 100),
                ShowClip(id: "c2", sceneID: "s1", sourceStartTicks: 0, durationTicks: 500)
            ]
        )

        XCTAssertThrowsError(try ShowTimelineEngine.splitClip(at: 600, in: &show)) { error in
            XCTAssertEqual(error as? ShowOperationError, .timelineOverflow)
        }
    }

    func testTimelineEditUndoGroupingNoOpGuardsAndLoopPlayFromEnd() throws {
        var session = ShowSession(document: PresetLoader.makeBuiltIn(.starterCube))
        let sceneID = session.activeSceneID
        let clip = try session.appendClip(sceneID: sceneID, durationTicks: 1_800, id: "c1")

        // Play to end, enable looping, and verify play() wraps back to 0 immediately
        session.isLooping = true
        session.seek(toTicks: 1_800)
        XCTAssertEqual(session.playheadTicks, 1_800)
        session.play()
        XCTAssertTrue(session.isPlaying)
        XCTAssertEqual(session.playheadTicks, 0)

        // beginTimelineEdit pauses playback and collapses multiple trims into one undo step
        session.beginTimelineEdit()
        XCTAssertFalse(session.isPlaying)
        try session.trimClip(id: clip.id, durationTicks: 1_500)
        try session.trimClip(id: clip.id, durationTicks: 1_200)
        try session.trimClip(id: clip.id, durationTicks: 900)
        session.endTimelineEdit()
        XCTAssertEqual(session.clips[0].durationTicks, 900)

        // No-op trim and no-op updateScene must not push redundant undo entries
        try session.trimClip(id: clip.id, durationTicks: 900)
        try session.updateScene(id: sceneID, name: session.scenes[0].name, color: session.scenes[0].color)

        // Single undo reverts all three grouped trims straight back to 1800
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.clips[0].durationTicks, 1_800)

        // Redo restores 900
        XCTAssertTrue(session.redo())
        XCTAssertEqual(session.clips[0].durationTicks, 900)
    }

    // MARK: - Layer Reorder, Same-Side Effect Reorder, Slot Move / Duplicate / Hide

    func testLayerReorderBoundsSafetyAndUndo() {
        var session = ShowSession(document: PresetLoader.makeBuiltIn(.starterCube))
        let originalOrder = session.document.mapping.warpViews.map(\.warpID)
        XCTAssertEqual(originalOrder.count, 3)

        // Out-of-bounds IndexSet and toOffset must fail safely without crashing
        XCTAssertFalse(session.moveWarps(fromOffsets: IndexSet(integer: 99), toOffset: 0))
        XCTAssertFalse(session.moveWarps(fromOffsets: IndexSet(integer: 0), toOffset: 99))
        XCTAssertFalse(session.moveWarps(fromOffsets: IndexSet(integer: 0), toOffset: -1))
        XCTAssertFalse(session.canUndo)

        // Valid reorder by ID and by IndexSet
        XCTAssertTrue(session.moveWarp(id: originalOrder[2], toIndex: 0))
        XCTAssertEqual(
            session.document.mapping.warpViews.map(\.warpID),
            [originalOrder[2], originalOrder[0], originalOrder[1]]
        )

        XCTAssertTrue(session.moveWarps(fromOffsets: IndexSet(integer: 0), toOffset: 3))
        XCTAssertEqual(session.document.mapping.warpViews.map(\.warpID), originalOrder)

        XCTAssertTrue(session.undo())
        XCTAssertEqual(
            session.document.mapping.warpViews.map(\.warpID),
            [originalOrder[2], originalOrder[0], originalOrder[1]]
        )
        XCTAssertTrue(session.undo())
        XCTAssertEqual(session.document.mapping.warpViews.map(\.warpID), originalOrder)
    }

    func testSameSideEffectReorderPreservesSplitBoundaryAndBlocksCrossBoundary() {
        var doc = PresetLoader.makeBuiltIn(.calibrationQuad)
        doc.play.slots[0].fxStack = [
            FXItem.make(.invert),
            FXItem.make(.tile),
            FXItem.make(.kaleido),
            FXItem.make(.zoom),
            FXItem.make(.crt)
        ]
        doc.play.slots[0].fxCropSplitIndex = 2 // pre: [invert, tile], post: [kaleido, zoom, crt]

        var session = ShowSession(document: doc)

        // Cross-boundary reorder is refused
        XCTAssertFalse(session.moveFXWithinSameSide(from: 0, to: 2))
        XCTAssertFalse(session.moveFXWithinSameSide(from: 2, to: 1))
        XCTAssertFalse(session.canUndo)

        // Pre-crop same-side reorder
        XCTAssertTrue(session.moveFX(fromLocalIndex: 0, toLocalIndex: 1, preCrop: true))
        XCTAssertEqual(session.document.play.slots[0].fxCropSplitIndex, 2)
        XCTAssertEqual(
            session.document.play.slots[0].preCropFX.map(\.normalizedKind),
            ["tile", "invert"]
        )
        XCTAssertEqual(
            session.document.play.slots[0].postCropFX.map(\.normalizedKind),
            ["kaleido", "zoom", "crt"]
        )

        // Post-crop same-side reorder
        XCTAssertTrue(session.moveFX(fromLocalIndex: 2, toLocalIndex: 0, preCrop: false))
        XCTAssertEqual(session.document.play.slots[0].fxCropSplitIndex, 2)
        XCTAssertEqual(
            session.document.play.slots[0].postCropFX.map(\.normalizedKind),
            ["crt", "kaleido", "zoom"]
        )

        // Active scene stays synchronized with active bank
        XCTAssertEqual(
            session.activeScene?.slots[0].fxStack.map(\.normalizedKind),
            ["tile", "invert", "crt", "kaleido", "zoom"]
        )

        // IndexSet helper works cleanly on post-crop slice and guards out-of-bounds
        var slotCopy = session.document.play.slots[0]
        XCTAssertFalse(ShowTimelineEngine.moveFX(in: &slotCopy, fromOffsets: IndexSet(integer: 5), toOffset: 0, preCrop: false))
        XCTAssertTrue(ShowTimelineEngine.moveFX(in: &slotCopy, fromOffsets: IndexSet(integer: 0), toOffset: 3, preCrop: false))
        XCTAssertEqual(slotCopy.fxCropSplitIndex, 2)
        XCTAssertEqual(slotCopy.postCropFX.map(\.normalizedKind), ["kaleido", "zoom", "crt"])

        // Undo restores post-crop then pre-crop order
        XCTAssertTrue(session.undo())
        XCTAssertEqual(
            session.document.play.slots[0].postCropFX.map(\.normalizedKind),
            ["kaleido", "zoom", "crt"]
        )
        XCTAssertTrue(session.undo())
        XCTAssertEqual(
            session.document.play.slots[0].preCropFX.map(\.normalizedKind),
            ["invert", "tile"]
        )
    }

    func testSlotMoveDuplicateHideAndRemoveTrackActiveSlotAndRoundTrip() throws {
        var session = ShowSession(document: PresetLoader.makeBuiltIn(.dualPanels))
        let slotA = session.document.play.slots[0].slotID
        let slotB = session.document.play.slots[1].slotID
        XCTAssertEqual(session.document.play.activeSlotIndex, 0)

        // Duplicate slotA -> inserts at index 1 with fresh ID and selects it
        let copy = try XCTUnwrap(session.duplicateSlot(id: slotA, newID: "slot-a-copy"))
        XCTAssertEqual(copy.slotID, "slot-a-copy")
        XCTAssertEqual(session.document.play.slots.map(\.slotID), [slotA, "slot-a-copy", slotB])
        XCTAssertEqual(session.document.play.activeSlotIndex, 1)
        XCTAssertEqual(session.activeScene?.slots.map(\.slotID), [slotA, "slot-a-copy", slotB])

        // Move active slot ("slot-a-copy") from index 1 to index 2 -> activeSlotIndex follows it to 2
        XCTAssertTrue(session.moveSlot(id: "slot-a-copy", toIndex: 2))
        XCTAssertEqual(session.document.play.slots.map(\.slotID), [slotA, slotB, "slot-a-copy"])
        XCTAssertEqual(session.document.play.activeSlotIndex, 2)
        XCTAssertEqual(session.activeScene?.activeSlotIndex, 2)

        // Hide slot and verify persistence through JSON encode/decode
        XCTAssertTrue(session.setSlotVisibility(id: "slot-a-copy", isVisible: false))
        XCTAssertFalse(session.document.play.slots[2].isVisible)
        XCTAssertFalse(session.setSlotVisibility(id: "slot-a-copy", isVisible: false)) // no-op

        let encoded = try PresetLoader.encode(session.document, prettyPrinted: false)
        let decoded = try PresetLoader.decode(from: encoded)
        XCTAssertFalse(decoded.play.slots[2].isVisible)
        XCTAssertTrue(decoded.play.slots[0].isVisible)

        // Toggle visibility back on and undo
        XCTAssertTrue(session.toggleSlotVisibility(id: "slot-a-copy"))
        XCTAssertTrue(session.document.play.slots[2].isVisible)
        XCTAssertTrue(session.undo())
        XCTAssertFalse(session.document.play.slots[2].isVisible)

        // removeSlot removes by ID and refuses deleting the last remaining slot
        var play = session.document.play
        XCTAssertNotNil(ShowTimelineEngine.removeSlot(id: "slot-a-copy", in: &play))
        XCTAssertNotNil(ShowTimelineEngine.removeSlot(id: slotB, in: &play))
        XCTAssertNil(ShowTimelineEngine.removeSlot(id: slotA, in: &play))
        XCTAssertEqual(play.slots.map(\.slotID), [slotA])
    }
}
