import XCTest
@testable import ApexCore

/// Lanes this build cannot read (a newer web version's effect kind, dial key or slot parameter) are
/// invisible to `paramLanes` but must survive every read-modify-write, so re-saving a clip never
/// drops them. Only a lane this build reads and the user removes is actually deleted.
final class UnknownCurvePreservationTests: XCTestCase {
    private let unknownFX: JSONValue = .object([
        "id": .string("fx-unknown"),
        "slotID": .string("s1"),
        "effect": .string("fx_somethingNew"),
        "key": .string("amount"),
        "keyframes": .array([
            .object(["id": .string("k1"), "time": .number(0), "value": .number(0)]),
            .object(["id": .string("k2"), "time": .number(1), "value": .number(1)])
        ])
    ])

    private func clip(fx: [JSONValue] = [], plain: [JSONValue] = []) -> ShowClip {
        var c = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        if !fx.isEmpty { c.extraFields["apexFXLanes"] = .array(fx) }
        if !plain.isEmpty { c.extraFields["apexParamLanes"] = .array(plain) }
        return c
    }

    private func opacityLane(id: String = "lane-op") -> ClipParamLane {
        ClipParamLane(
            id: id,
            slotID: "s1",
            param: .opacity,
            keyframes: [ParamKeyframe(time: 0, value: 1), ParamKeyframe(time: 1, value: 0)]
        )
    }

    private func laneIDForTest(_ raw: JSONValue) -> String? {
        guard case .object(let fields) = raw, case .string(let id)? = fields["id"] else { return nil }
        return id
    }

    private func storedFX(_ clip: ShowClip) -> [JSONValue] {
        guard case .array(let items)? = clip.extraFields["apexFXLanes"] else { return [] }
        return items
    }

    func testUnknownEffectLaneSurvivesAReadModifyWrite() {
        var c = clip(fx: [unknownFX], plain: [])
        c.paramLanes = [opacityLane()]
        XCTAssertEqual(storedFX(c), [unknownFX])
        XCTAssertEqual(c.paramLanes.map(\.id), ["lane-op"])
    }

    func testUnknownEffectLaneSurvivesAnEditToAnotherLane() {
        var c = clip(fx: [unknownFX])
        c.paramLanes = [opacityLane()]
        var edited = c.paramLanes
        edited[0].keyframes = [ParamKeyframe(time: 0, value: 0.5)]
        c.paramLanes = edited
        XCTAssertEqual(storedFX(c), [unknownFX])
    }

    func testUnknownDialOnAKnownEffectIsPreserved() {
        let unknownDial: JSONValue = .object([
            "id": .string("fx-dial"),
            "slotID": .string("s1"),
            "effect": .string("fx_kaleido"),
            "key": .string("twist"),
            "keyframes": .array([
                .object(["id": .string("k1"), "time": .number(0), "value": .number(0.5)])
            ])
        ])
        var c = clip(fx: [unknownDial])
        c.paramLanes = [opacityLane()]
        XCTAssertEqual(storedFX(c), [unknownDial])
    }

    func testMalformedEffectEntryIsPreserved() {
        let malformed: JSONValue = .object(["id": .string("broken"), "effect": .string("fx_kaleido")])
        var c = clip(fx: [malformed])
        c.paramLanes = [opacityLane()]
        XCTAssertEqual(storedFX(c), [malformed])
    }

    /// One unreadable slot parameter used to fail the whole array decode and hide every other lane.
    /// Now readable lanes still come through and the unreadable one is kept.
    func testUnknownSlotParameterDoesNotHideReadableLanes() {
        let unknownParam: JSONValue = .object([
            "id": .string("lane-new"),
            "slotID": .string("s1"),
            "param": .string("vignette"),
            "keyframes": .array([
                .object(["id": .string("k1"), "time": .number(0), "value": .number(0.5)])
            ])
        ])
        let c = clip(plain: [unknownParam, .object([
            "id": .string("lane-hue"),
            "slotID": .string("s1"),
            "param": .string("hue"),
            "keyframes": .array([
                .object(["id": .string("k2"), "time": .number(0), "value": .number(0.2)])
            ])
        ])])
        XCTAssertEqual(c.paramLanes.map(\.id), ["lane-hue"])

        var edited = c
        edited.paramLanes = [opacityLane()]
        XCTAssertEqual(edited.paramLanes.map(\.id), ["lane-op"])
        guard case .array(let plain)? = edited.extraFields["apexParamLanes"] else { return XCTFail("unknown param dropped") }
        XCTAssertEqual(plain.first, unknownParam)
        XCTAssertEqual(plain.count, 2)
    }

    func testRemovingAReadableLaneStillDeletesIt() {
        var c = clip()
        c.paramLanes = [opacityLane(id: "lane-a"), opacityLane(id: "lane-b")]
        c.paramLanes = [opacityLane(id: "lane-b")]
        XCTAssertEqual(c.paramLanes.map(\.id), ["lane-b"])
        guard case .array(let plain)? = c.extraFields["apexParamLanes"] else { return XCTFail("lane dropped") }
        XCTAssertEqual(plain.count, 1)
    }

    func testUnknownLaneSurvivesSplitOnBothHalves() throws {
        var show = ShowSection(
            activeSceneID: "scene",
            scenes: [ShowScene(id: "scene", name: "Scene", slots: [])],
            clips: [clip(fx: [unknownFX])]
        )
        show.clips[0].paramLanes = [opacityLane()]
        let at = ShowTime.ticks(for: 2)
        let (left, right) = try ShowTimelineEngine.splitClip(at: at, in: &show)
        XCTAssertEqual(storedFX(left), [unknownFX])
        XCTAssertEqual(storedFX(right), [unknownFX])
        XCTAssertEqual(left.paramLanes.count, 1)
        XCTAssertEqual(right.paramLanes.count, 1)
    }

    func testUnknownLaneSurvivesAJSONRoundTrip() throws {
        var c = clip(fx: [unknownFX])
        c.paramLanes = [opacityLane()]
        var decoded = try JSONDecoder().decode(ShowClip.self, from: JSONEncoder().encode(c))
        XCTAssertEqual(storedFX(decoded), [unknownFX])
        decoded.paramLanes = decoded.paramLanes
        XCTAssertEqual(storedFX(decoded), [unknownFX])
    }

    /// An unreadable lane keeps its row while a readable neighbour before it is removed.
    func testUnreadableLaneKeepsItsPlaceWhenANeighbourIsRemoved() {
        var c = clip(plain: [
            .object([
                "id": .string("lane-new"),
                "slotID": .string("s1"),
                "param": .string("vignette"),
                "keyframes": .array([
                    .object(["id": .string("k1"), "time": .number(0), "value": .number(0.5)])
                ])
            ]),
            .object([
                "id": .string("lane-hue"),
                "slotID": .string("s1"),
                "param": .string("hue"),
                "keyframes": .array([
                    .object(["id": .string("k2"), "time": .number(0), "value": .number(0.2)])
                ])
            ])
        ])
        c.paramLanes = [opacityLane()]
        guard case .array(let plain)? = c.extraFields["apexParamLanes"] else { return XCTFail("lanes dropped") }
        XCTAssertEqual(plain.compactMap(laneIDForTest), ["lane-new", "lane-op"])
    }

    func testReadableEffectLaneStillRoundTripsAndCanBeRemoved() {
        var c = clip()
        c.paramLanes = [
            opacityLane(),
            ClipParamLane(
                id: "fx-known",
                slotID: "s1",
                param: .opacity,
                effect: EffectCurveTarget(kind: .kaleido, key: "slices"),
                keyframes: [ParamKeyframe(time: 0, value: 0), ParamKeyframe(time: 1, value: 1)]
            )
        ]
        XCTAssertEqual(c.paramLanes.map(\.id), ["lane-op", "fx-known"])
        c.paramLanes = [opacityLane()]
        XCTAssertEqual(c.paramLanes.map(\.id), ["lane-op"])
        XCTAssertNil(c.extraFields["apexFXLanes"])
    }
}
