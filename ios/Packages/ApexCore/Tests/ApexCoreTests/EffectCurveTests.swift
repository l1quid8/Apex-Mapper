import XCTest
@testable import ApexCore

final class EffectCurveTests: XCTestCase {
    private func slot(with fx: [FXItem]) -> VisualSlot {
        var s = VisualSlot(slotID: "s1", name: "Slot 1", input: VisualInput(kind: .shader, name: "Neon Grid"))
        s.fxStack = fx
        return s
    }

    func testEffectLanesPersistSeparatelyFromParamLanes() throws {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [
            .flat(slotID: "s1", param: .opacity, value: 1),
            ClipParamLane(
                id: "fx", slotID: "s1", param: .opacity,
                effect: EffectCurveTarget(kind: .kaleido, key: "slices"),
                keyframes: [ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 0.5, value: 1), ParamKeyframe(time: 1, value: 0)]
            )
        ]
        let decoded = try JSONDecoder().decode(ShowClip.self, from: JSONEncoder().encode(clip))
        XCTAssertEqual(decoded.paramLanes.count, 2)
        XCTAssertEqual(decoded.paramLanes[1].effect, EffectCurveTarget(kind: .kaleido, key: "slices"))
        XCTAssertEqual(decoded.paramLanes[1].keyframes.count, 3)

        // Builds without effect curves only read apexParamLanes, which must hold no effect lane.
        guard case .array(let plain)? = decoded.extraFields["apexParamLanes"],
              case .array(let fx)? = decoded.extraFields["apexFXLanes"],
              case .object(let record) = fx[0] else { return XCTFail("Missing lane fields") }
        XCTAssertEqual(plain.count, 1)
        XCTAssertEqual(record["effect"], .string("fx_kaleido"))
        XCTAssertEqual(record["key"], .string("slices"))

        var cleared = decoded
        cleared.paramLanes = []
        XCTAssertNil(cleared.extraFields["apexFXLanes"])
    }

    func testMalformedEffectLaneDoesNotDropOthers() throws {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [ClipParamLane(
            slotID: "s1", param: .opacity,
            effect: EffectCurveTarget(kind: .zoom, key: "zoom"),
            keyframes: [ParamKeyframe(time: 0, value: 0.5)]
        )]
        guard case .array(var fx)? = clip.extraFields["apexFXLanes"] else { return XCTFail() }
        fx.insert(.object(["effect": .string("fx_unknown")]), at: 0)
        clip.extraFields["apexFXLanes"] = .array(fx)
        XCTAssertEqual(clip.paramLanes.map(\.effect?.kind), [.zoom])
    }

    func testIntensityCurveUpDownAndDisablesAtZero() {
        let lane = ClipParamLane(
            slotID: "s1", param: .opacity,
            effect: EffectCurveTarget(kind: .kaleido, key: EffectDial.intensityKey),
            keyframes: [0.0, 0.25, 0.5, 0.75, 1.0].enumerated().map { i, t in
                ParamKeyframe(time: t, value: i.isMultiple(of: 2) ? 0 : 1)
            }
        )
        var s = slot(with: [.make(.kaleido)])
        for (t, expected) in [(0.0, 0.0), (0.25, 1.0), (0.375, 0.5), (0.5, 0.0), (0.75, 1.0)] {
            lane.effect!.apply(normalizedValue: lane.evaluate(at: t), to: &s)
            XCTAssertEqual(s.fxStack[0].resolvedIntensity, expected, accuracy: 1e-6)
            XCTAssertEqual(s.fxStack[0].isEnabled, expected > 0)
        }
    }

    func testDialCurveMapsOntoEffectRange() {
        let target = EffectCurveTarget(kind: .kaleido, key: "slices")
        var s = slot(with: [.make(.kaleido)])
        XCTAssertEqual(target.normalizedValue(from: s), (6 - 2) / 62.0, accuracy: 1e-6)
        target.apply(normalizedValue: 1, to: &s)
        XCTAssertEqual(s.fxStack[0].resolvedParam1, 64, accuracy: 1e-6)
        target.apply(normalizedValue: 0.5, to: &s)
        XCTAssertEqual(s.fxStack[0].resolvedParam1, 33, accuracy: 1e-6)
        XCTAssertTrue(s.fxStack[0].isEnabled)

        // A missing effect is supplied by the curve on the rendered copy.
        var empty = slot(with: [])
        target.apply(normalizedValue: 1, to: &empty)
        XCTAssertEqual(empty.fxStack.map(\.postFXKind), [.kaleido])
        XCTAssertEqual(empty.fxStack[0].resolvedParam1, 64, accuracy: 1e-6)
        XCTAssertTrue(empty.fxStack[0].isEnabled)
    }

    /// The curve owns an effect the scene lacks: playback renders it, the scene never gains it,
    /// so deleting the curve leaves nothing behind.
    func testCurveSuppliesMissingEffectWithoutChangingScene() {
        let scene = ShowScene(id: "scene", name: "Scene", slots: [slot(with: [])])
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 2))
        clip.paramLanes = [ClipParamLane(
            slotID: "s1", param: .opacity,
            effect: EffectCurveTarget(kind: .colorCycle, key: EffectDial.intensityKey),
            keyframes: [ParamKeyframe(time: 0, value: 1), ParamKeyframe(time: 0.5, value: 0), ParamKeyframe(time: 1, value: 1)]
        )]
        let start = clip.applyingAutomation(to: scene, localTicks: 0)
        XCTAssertEqual(start.slots[0].fxStack.map(\.postFXKind), [.colorCycle])
        XCTAssertTrue(start.slots[0].fxStack[0].isEnabled)
        let middle = clip.applyingAutomation(to: scene, localTicks: ShowTime.ticks(for: 1))
        XCTAssertFalse(middle.slots[0].fxStack[0].isEnabled)
        XCTAssertTrue(scene.slots[0].fxStack.isEmpty)

        clip.paramLanes = []
        XCTAssertTrue(clip.applyingAutomation(to: scene, localTicks: 0).slots[0].fxStack.isEmpty)
    }

    func testEveryEffectOffersIntensityFirst() {
        for kind in PostFXKind.allCases {
            XCTAssertEqual(kind.curveDials.first?.key, EffectDial.intensityKey)
        }
        XCTAssertEqual(PostFXKind.slide.curveDials.map(\.key), ["intensity", "speed", "speedY"])
    }

    func testMakeClipUniqueKeepsCurvesOnTheCopiedVisuals() throws {
        var show = ShowSection(
            activeSceneID: "scene",
            scenes: [ShowScene(id: "scene", name: "Scene", slots: [slot(with: [])])],
            clips: [ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 2))]
        )
        show.clips[0].paramLanes = [
            .flat(slotID: "s1", param: .hue, value: 0.5),
            ClipParamLane(
                slotID: "s1", param: .opacity,
                effect: EffectCurveTarget(kind: .invert, key: EffectDial.intensityKey),
                keyframes: [ParamKeyframe(time: 0, value: 1), ParamKeyframe(time: 1, value: 1)]
            )
        ]
        let (clip, scene) = try ShowTimelineEngine.makeClipUnique(clipID: "c1", in: &show)
        let newSlotID = scene.slots[0].slotID
        XCTAssertNotEqual(newSlotID, "s1")
        XCTAssertEqual(clip.paramLanes.map(\.slotID), [newSlotID, newSlotID])
        XCTAssertEqual(
            clip.applyingAutomation(to: scene, localTicks: 0).slots[0].fxStack.map(\.postFXKind),
            [.invert]
        )
    }
}
