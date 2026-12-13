import XCTest
@testable import ApexCore

final class StudioParametersTests: XCTestCase {
    func testSlotAdjustParamsRoundTripAndClamping() throws {
        var slot = VisualSlot(
            slotID: "slot-1",
            name: "Slot 1",
            input: VisualInput(kind: .shader, name: "Neon Grid")
        )
        slot.adjustParams = SlotAdjustParams(
            speed: 1.5, // clamps to 1.0
            density: -0.2, // clamps to 0.0
            glow: 0.75,
            hue: 0.42,
            saturation: 0.8,
            brightness: 0.65,
            fitMode: .aspect,
            solidColorHex: "#6454EC"
        )
        XCTAssertTrue(slot.borderGlowEnabled)

        let data = try JSONEncoder().encode(slot)
        let decoded = try JSONDecoder().decode(VisualSlot.self, from: data)
        let params = decoded.adjustParams
        XCTAssertEqual(params.speed, 1.0, accuracy: 1e-6)
        XCTAssertEqual(params.density, 0.0, accuracy: 1e-6)
        XCTAssertEqual(params.glow, 0.75, accuracy: 1e-6)
        XCTAssertEqual(params.hue, 0.42, accuracy: 1e-6)
        XCTAssertEqual(params.saturation, 0.8, accuracy: 1e-6)
        XCTAssertEqual(params.brightness, 0.65, accuracy: 1e-6)
        XCTAssertEqual(params.fitMode, .aspect)
        XCTAssertEqual(params.solidColorHex, "#6454EC")
    }

    func testClipParamLanePiecewiseLinearEvaluation() {
        let lane = ClipParamLane(
            slotID: "slot-1",
            param: .opacity,
            keyframes: [
                ParamKeyframe(time: 0.5, value: 0.2),
                ParamKeyframe(time: 0.0, value: 1.0),
                ParamKeyframe(time: 1.0, value: 0.8)
            ]
        )
        XCTAssertEqual(lane.evaluate(at: -0.5), 1.0, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 0.0), 1.0, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 0.25), 0.6, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 0.5), 0.2, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 0.75), 0.5, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 1.0), 0.8, accuracy: 1e-6)
        XCTAssertEqual(lane.evaluate(at: 1.5), 0.8, accuracy: 1e-6)
    }

    func testShowClipApplyingAutomationAndTimelineEngine() throws {
        let warp = WarpView(
            warpID: "warp-a",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.1, y: 0.1),
                NormalizedPoint(x: 0.9, y: 0.1),
                NormalizedPoint(x: 0.9, y: 0.9),
                NormalizedPoint(x: 0.1, y: 0.9)
            ],
            isSelected: true
        )
        let slot = VisualSlot(
            slotID: "slot-1",
            name: "Primary",
            input: VisualInput(kind: .shader, name: "Neon Grid"),
            selectedWarpIDs: ["warp-a"]
        )
        var doc = MappingDocument(
            name: "Automation Test",
            createdAt: "2026-12-13T00:00:00Z",
            updatedAt: "2026-12-13T00:00:00Z",
            lastMode: "play",
            mapping: MappingSection(canvasRect: .unit, warpViews: [warp]),
            play: PlaySection(activeSlotIndex: 0, slots: [slot])
        )
        let slotID = slot.slotID
        let scene = ShowScene(
            id: "scene-1",
            name: "Scene 1",
            color: ShowScenePalette.colorHex(forIndex: 0),
            slots: doc.play.slots,
            activeSlotIndex: 0
        )
        var clip = ShowClip(id: "clip-1", sceneID: scene.id, durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [
            ClipParamLane(
                id: "lane-op",
                slotID: slotID,
                param: .opacity,
                keyframes: [
                    ParamKeyframe(time: 0.0, value: 1.0),
                    ParamKeyframe(time: 1.0, value: 0.0)
                ]
            ),
            ClipParamLane(
                id: "lane-speed",
                slotID: slotID,
                param: .speed,
                keyframes: [
                    ParamKeyframe(time: 0.0, value: 0.0), // -> speed -1.0
                    ParamKeyframe(time: 1.0, value: 1.0)  // -> speed +1.0
                ]
            ),
            ClipParamLane(
                id: "lane-hue",
                slotID: slotID,
                param: .hue,
                keyframes: [
                    ParamKeyframe(time: 0.0, value: 0.2),
                    ParamKeyframe(time: 1.0, value: 0.8)
                ]
            )
        ]

        // Verify persistence through ShowClip Codable round-trip
        let encodedClip = try JSONEncoder().encode(clip)
        let decodedClip = try JSONDecoder().decode(ShowClip.self, from: encodedClip)
        XCTAssertEqual(decodedClip.paramLanes.count, 3)

        var show = ShowSection(
            version: ShowSection.currentSchemaVersion,
            activeSceneID: scene.id,
            scenes: [scene],
            clips: [decodedClip]
        )
        show.audioTrack = ShowAudioTrack(
            fileName: "track.mp3",
            displayName: "Demo Track",
            durationSeconds: 32.5,
            volume: 0.85
        )
        doc.play.show = show

        let midDoc = ShowTimelineEngine.presentationDocument(
            from: doc,
            at: ShowTime.ticks(for: 2),
            useTimeline: true
        )
        let midSlot = try XCTUnwrap(midDoc.play.slots.first)
        XCTAssertEqual(midSlot.opacity, 0.5, accuracy: 1e-5)
        XCTAssertEqual(midSlot.adjustParams.speed, 0.0, accuracy: 1e-5)
        XCTAssertEqual(midSlot.adjustParams.hue, 0.5, accuracy: 1e-5)
        XCTAssertEqual(doc.play.show?.audioTrack?.displayName, "Demo Track")
    }

    func testStudioPreferencesCodableRoundTrip() throws {
        var prefs = StudioPreferences()
        prefs.showBorder = true
        prefs.enableMaskMode = true
        prefs.projectorOrientation = .verticalLeft
        prefs.outputResolution = .p4K
        prefs.targetFPS = 30
        prefs.deviceMappingStyle.pattern = .grid
        prefs.deviceMappingStyle.checkerboardSections = 10

        let data = try JSONEncoder().encode(prefs)
        let decoded = try JSONDecoder().decode(StudioPreferences.self, from: data)
        XCTAssertEqual(decoded, prefs)
    }
}
