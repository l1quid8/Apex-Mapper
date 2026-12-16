import XCTest
@testable import ApexCore

final class CurveBendTests: XCTestCase {
    private func lane(_ keyframes: [ParamKeyframe]) -> ClipParamLane {
        ClipParamLane(id: "lane", slotID: "s1", param: .opacity, keyframes: keyframes)
    }

    private func segment(bend: Double, from v0: Double = 0, to v1: Double = 1) -> ClipParamLane {
        lane([ParamKeyframe(id: "a", time: 0, value: v0, bend: bend), ParamKeyframe(id: "b", time: 1, value: v1)])
    }

    // MARK: - Shape

    func testReferenceVectors() {
        XCTAssertEqual(segment(bend: 0.5).evaluate(at: 0.5), 0.725, accuracy: 1e-9)
        XCTAssertEqual(segment(bend: 0.5).evaluate(at: 0.25), 0.41481, accuracy: 1e-4)
        XCTAssertEqual(segment(bend: -1).evaluate(at: 0.5), 0.05, accuracy: 1e-9)
        XCTAssertEqual(segment(bend: 1).evaluate(at: 0.5), 0.95, accuracy: 1e-9)
        XCTAssertEqual(segment(bend: 0.5, from: 1, to: 0).evaluate(at: 0.5), 0.275, accuracy: 1e-9)
        for t in stride(from: 0.0, through: 1.0, by: 0.05) {
            XCTAssertEqual(segment(bend: 0).evaluate(at: t), t)
        }
    }

    func testShapeEndpointsAndClamping() {
        for bend in [-1.0, -0.3, 0, 0.7, 1] {
            XCTAssertEqual(CurveBend.shape(0, bend: bend), 0, accuracy: 1e-12)
            XCTAssertEqual(CurveBend.shape(1, bend: bend), 1, accuracy: 1e-12)
        }
        XCTAssertEqual(CurveBend.shape(-2, bend: 0.5), 0)
        XCTAssertEqual(CurveBend.shape(3, bend: 0.5), 1)
        XCTAssertEqual(CurveBend.shape(0.5, bend: 5), 0.95, accuracy: 1e-9)
        XCTAssertEqual(CurveBend.shape(0.5, bend: .nan), 0.5)
        XCTAssertEqual(CurveBend.clamped(.infinity), 0)
        XCTAssertEqual(CurveBend.clamped(-3), -1)
        XCTAssertEqual(CurveBend.clamped(0.4), 0.4)
    }

    func testInverse() {
        XCTAssertEqual(CurveBend.bend(forMidFraction: 0.725), 0.5, accuracy: 1e-9)
        XCTAssertEqual(CurveBend.bend(forMidFraction: 2), 1)
        XCTAssertEqual(CurveBend.bend(forMidFraction: -2), -1)
        XCTAssertEqual(CurveBend.bend(from: 1, to: 0, through: 0.275), 0.5, accuracy: 1e-9)
        XCTAssertEqual(CurveBend.bend(from: 0.4, to: 0.4, through: 0.9), 0)
        for bend in [-0.8, -0.2, 0.35, 1] {
            let mid = CurveBend.shape(0.5, bend: bend)
            XCTAssertEqual(CurveBend.bend(forMidFraction: mid), bend, accuracy: 1e-9)
        }
    }

    // MARK: - Lane editing

    func testSetBendIgnoresLastAndUnknown() {
        var l = segment(bend: 0)
        l.setBend(0.6, forSegmentStartingAt: "a")
        l.setBend(0.6, forSegmentStartingAt: "b")
        l.setBend(0.6, forSegmentStartingAt: "missing")
        XCTAssertEqual(l.keyframes.map(\.bend), [0.6, 0])
        l.setBend(9, forSegmentStartingAt: "a")
        XCTAssertEqual(l.keyframes[0].bend, 1)
    }

    func testInsertOnCurveRefitsBothHalves() {
        let original = segment(bend: 0.5, from: 0.2, to: 0.9)
        var l = original
        let id = l.insertKeyframe(time: 0.3, value: nil)
        XCTAssertEqual(l.keyframes.map(\.id), ["a", id, "b"])
        let point = l.keyframes[1]
        XCTAssertEqual(point.time, 0.3)
        XCTAssertEqual(point.value, original.evaluate(at: 0.3), accuracy: 1e-12)
        XCTAssertNotEqual(point.bend, 0)
        // Each half's half-time value matches the original curve.
        XCTAssertEqual(l.evaluate(at: 0.15), original.evaluate(at: 0.15), accuracy: 1e-9)
        XCTAssertEqual(l.evaluate(at: 0.65), original.evaluate(at: 0.65), accuracy: 1e-9)
    }

    func testInsertOnStraightSegmentStaysStraight() {
        var l = segment(bend: 0)
        l.insertKeyframe(time: 0.4, value: nil)
        XCTAssertEqual(l.keyframes.map(\.bend), [0, 0, 0])
        XCTAssertEqual(l.keyframes[1].value, 0.4, accuracy: 1e-12)
    }

    func testInsertWithExplicitValueKeepsBends() {
        var l = segment(bend: 0.5)
        let id = l.insertKeyframe(time: 0.5, value: 0.1)
        XCTAssertEqual(l.keyframes.map(\.bend), [0.5, 0, 0])
        XCTAssertEqual(l.keyframes.first { $0.id == id }?.value, 0.1)
    }

    func testSampledSegment() {
        let l = segment(bend: 0.5, from: 1, to: 0)
        let pts = l.sampledSegment(at: 0, count: 5)
        XCTAssertEqual(pts.count, 5)
        XCTAssertEqual(pts.first?.time, 0)
        XCTAssertEqual(pts.first?.value, 1)
        XCTAssertEqual(pts.last?.time, 1)
        XCTAssertEqual(pts.last?.value ?? -1, 0, accuracy: 1e-12)
        XCTAssertEqual(pts[2].value, 0.275, accuracy: 1e-9)
        XCTAssertTrue(l.sampledSegment(at: 1, count: 5).isEmpty)
        XCTAssertTrue(l.sampledSegment(at: -1, count: 5).isEmpty)
    }

    func testSplittingRefitsAndPreservesCurve() throws {
        let original = lane([
            ParamKeyframe(id: "a", time: 0, value: 0, bend: -0.7),
            ParamKeyframe(id: "b", time: 0.6, value: 1, bend: 0.4),
            ParamKeyframe(id: "c", time: 1, value: 0.2)
        ])
        let (left, right) = try XCTUnwrap(original.splitting(at: 0.3))
        XCTAssertEqual(left.keyframes.count, 2)
        XCTAssertEqual(right.keyframes.count, 3)
        XCTAssertEqual(left.keyframes.last?.value ?? -1, original.evaluate(at: 0.3), accuracy: 1e-12)
        XCTAssertEqual(right.keyframes.first?.value ?? -1, original.evaluate(at: 0.3), accuracy: 1e-12)
        XCTAssertEqual(left.evaluate(at: 0.5), original.evaluate(at: 0.15), accuracy: 1e-9)
        XCTAssertEqual(right.evaluate(at: 0.5 * 0.3 / 0.7), original.evaluate(at: 0.45), accuracy: 1e-9)
        XCTAssertEqual(right.keyframes[1].bend, 0.4)
        XCTAssertNotEqual(right.id, original.id)
        XCTAssertNil(original.splitting(at: 0))
    }

    // MARK: - Persistence

    func testEncodeOmitsZeroBend() throws {
        let straight = try JSONSerialization.jsonObject(
            with: JSONEncoder().encode(ParamKeyframe(id: "k", time: 0.25, value: 0.5))
        ) as? [String: Any]
        XCTAssertEqual(Set(straight?.keys ?? [:].keys), ["id", "time", "value"])

        let bent = try JSONSerialization.jsonObject(
            with: JSONEncoder().encode(ParamKeyframe(id: "k", time: 0.25, value: 0.5, bend: -0.25))
        ) as? [String: Any]
        XCTAssertEqual(bent?["bend"] as? Double, -0.25)
    }

    func testTolerantDecode() throws {
        func decode(_ bend: String) throws -> Double {
            let json = #"{"id":"k","time":0.5,"value":0.5\#(bend)}"#
            return try JSONDecoder().decode(ParamKeyframe.self, from: Data(json.utf8)).bend
        }
        XCTAssertEqual(try decode(""), 0)
        XCTAssertEqual(try decode(#","bend":0.3"#), 0.3)
        XCTAssertEqual(try decode(#","bend":"wild""#), 0)
        XCTAssertEqual(try decode(#","bend":null"#), 0)
        XCTAssertEqual(try decode(#","bend":true"#), 0)
        XCTAssertEqual(try decode(#","bend":4"#), 1)
        XCTAssertEqual(try decode(#","bend":-7.5"#), -1)
    }

    func testClipRoundTripKeepsBends() throws {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.paramLanes = [
            lane([ParamKeyframe(id: "a", time: 0, value: 0, bend: 0.5), ParamKeyframe(id: "b", time: 1, value: 1)]),
            ClipParamLane(
                id: "fx", slotID: "s1", param: .opacity,
                effect: EffectCurveTarget(kind: .kaleido, key: "slices"),
                keyframes: [ParamKeyframe(time: 0, value: 1, bend: -0.6), ParamKeyframe(time: 1, value: 0)]
            )
        ]
        let decoded = try JSONDecoder().decode(ShowClip.self, from: JSONEncoder().encode(clip))
        XCTAssertEqual(decoded.paramLanes.map { $0.keyframes.map(\.bend) }, [[0.5, 0], [-0.6, 0]])
        XCTAssertEqual(decoded.paramLanes[0].evaluate(at: 0.5), 0.725, accuracy: 1e-9)

        guard case .array(let plain)? = decoded.extraFields["apexParamLanes"],
              case .object(let record) = plain[0],
              case .array(let keys)? = record["keyframes"],
              case .object(let last) = keys[1] else { return XCTFail("Missing lane fields") }
        XCTAssertNil(last["bend"])
    }

    func testBadBendDoesNotDropLane() {
        var clip = ShowClip(id: "c1", sceneID: "scene", durationTicks: ShowTime.ticks(for: 4))
        clip.extraFields["apexParamLanes"] = .array([.object([
            "id": .string("l1"), "slotID": .string("s1"), "param": .string(TimelineParamKind.opacity.rawValue),
            "keyframes": .array([
                .object(["id": .string("a"), "time": .number(0), "value": .number(0), "bend": .string("x")]),
                .object(["id": .string("b"), "time": .number(1), "value": .number(1), "bend": .number(3)])
            ])
        ])])
        XCTAssertEqual(clip.paramLanes.first?.keyframes.map(\.bend), [0, 1])
    }
}
