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

    private func unknownFXRecord(id: String, effect: String, key: String) -> JSONValue {
        .object([
            "id": .string(id),
            "slotID": .string("s1"),
            "effect": .string(effect),
            "key": .string(key),
            "keyframes": .array([
                .object(["id": .string(id + "-a"), "time": .number(0), "value": .number(0.25)]),
                .object(["id": .string(id + "-b"), "time": .number(1), "value": .number(0.75)])
            ])
        ])
    }

    func testUnknownEffectLanesSurviveParamLaneEdits() throws {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [ClipParamLane(
            id: "known",
            slotID: "s1",
            param: .opacity,
            effect: EffectCurveTarget(kind: .kaleido, key: "slices"),
            keyframes: [ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 1, value: 1)]
        )]
        // One lane for an effect this build lacks and one for a dial this build lacks.
        let futureKind = unknownFXRecord(id: "u-kind", effect: "fx_future", key: "intensity")
        let futureDial = unknownFXRecord(id: "u-dial", effect: "fx_kaleido", key: "futureDial")
        guard case .array(var fx)? = clip.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
        fx.insert(futureKind, at: 0)
        fx.append(futureDial)
        clip.extraFields["apexFXLanes"] = .array(fx)
        XCTAssertEqual(clip.paramLanes.map(\.id), ["known"])

        // Editing a slot lane rewrites both lane arrays, but the unreadable ones stay untouched.
        var lanes = clip.paramLanes
        lanes.append(ClipParamLane(
            id: "hue",
            slotID: "s1",
            param: .hue,
            keyframes: [ParamKeyframe(time: 0, value: 0.2), ParamKeyframe(time: 1, value: 0.8)]
        ))
        clip.paramLanes = lanes
        XCTAssertEqual(clip.paramLanes.map(\.id), ["hue", "known"])
        guard case .array(let saved)? = clip.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
        XCTAssertEqual(saved.count, 3)
        XCTAssertTrue(saved.contains(futureKind))
        XCTAssertTrue(saved.contains(futureDial))

        let decoded = try JSONDecoder().decode(ShowClip.self, from: JSONEncoder().encode(clip))
        guard case .array(let roundTripped)? = decoded.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
        XCTAssertTrue(roundTripped.contains(futureKind))
        XCTAssertTrue(roundTripped.contains(futureDial))

        // Removing the known effect lane leaves the unreadable ones alone.
        clip.paramLanes = clip.paramLanes.filter { $0.effect == nil }
        XCTAssertEqual(clip.paramLanes.map(\.id), ["hue"])
        guard case .array(let remaining)? = clip.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
        XCTAssertEqual(remaining.count, 2)
        XCTAssertTrue(remaining.contains(futureKind))
        XCTAssertTrue(remaining.contains(futureDial))
    }

    func testSplitClipPreservesUnknownEffectLanes() throws {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [ClipParamLane(
            id: "known",
            slotID: "s1",
            param: .opacity,
            effect: EffectCurveTarget(kind: .zoom, key: "zoom"),
            keyframes: [ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 1, value: 1)]
        )]
        let future = unknownFXRecord(id: "u", effect: "fx_future", key: "intensity")
        guard case .array(var fx)? = clip.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
        fx.append(future)
        clip.extraFields["apexFXLanes"] = .array(fx)

        var show = ShowSection(
            activeSceneID: "scene",
            scenes: [ShowScene(id: "scene", name: "Scene", slots: [])],
            clips: [clip]
        )
        let (left, right) = try ShowTimelineEngine.splitClip(
            at: ShowTime.ticks(for: 2),
            rightClipID: "c2",
            in: &show
        )
        XCTAssertEqual(left.paramLanes.map(\.effect?.kind), [.zoom])
        XCTAssertEqual(right.paramLanes.map(\.effect?.kind), [.zoom])
        for half in [left, right] {
            guard case .array(let saved)? = half.extraFields["apexFXLanes"] else { return XCTFail("Missing fx lanes") }
            XCTAssertTrue(saved.contains(future))
        }
    }
}
