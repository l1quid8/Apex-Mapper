import XCTest
@testable import ApexCore

/// Runs `docs/paywall/meter-scenarios.json`, the scenario table web's meter must also pass.
final class OutputMeterScenarioTests: XCTestCase {
    private struct Fixture: Decodable {
        struct Start: Decodable {
            let wall: Double
            let uptime: Double
            let bootID: String
        }
        struct Step: Decodable {
            let op: String
            let seconds: Double?
            let delta: Double?
            let bootID: String?
            let offFor: Double?
            let uptimeAfterBoot: Double?
            let status: String?
            let remaining: Double?
            let tamperEvents: Int?
        }
        struct Scenario: Decodable {
            let name: String
            let start: Start?
            let steps: [Step]
        }
        let start: Start
        let scenarios: [Scenario]
    }

    static var fixtureURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // ApexCoreTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // ApexCore
            .deletingLastPathComponent() // Packages
            .deletingLastPathComponent() // ios
            .deletingLastPathComponent() // repo root
            .appendingPathComponent("docs/paywall/meter-scenarios.json")
    }

    func testSharedScenarios() throws {
        let fixture = try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: Self.fixtureURL))
        XCTAssertFalse(fixture.scenarios.isEmpty)

        for scenario in fixture.scenarios {
            let start = scenario.start ?? fixture.start
            let clock = ManualClock(sample: ClockSample(
                wall: Date(timeIntervalSince1970: start.wall),
                uptime: start.uptime,
                bootID: start.bootID
            ))
            var state = OutputMeterState.fresh(at: clock.now())

            for (index, step) in scenario.steps.enumerated() {
                let label = "\(scenario.name) — step \(index + 1) (\(step.op))"
                switch step.op {
                case "charge":
                    let now = clock.now()
                    state = OutputMeterPolicy.charge(OutputMeterPolicy.reconcile(state, at: now), seconds: try XCTUnwrap(step.seconds, label), at: now)
                case "reconcile":
                    state = OutputMeterPolicy.reconcile(state, at: clock.now())
                case "setUsed":
                    state.usedSeconds = try XCTUnwrap(step.seconds, label)
                case "advance":
                    clock.advance(by: try XCTUnwrap(step.seconds, label))
                case "setWall":
                    clock.setWall(by: try XCTUnwrap(step.delta, label))
                case "reboot":
                    clock.reboot(
                        bootID: try XCTUnwrap(step.bootID, label),
                        offFor: try XCTUnwrap(step.offFor, label),
                        uptimeAfterBoot: try XCTUnwrap(step.uptimeAfterBoot, label)
                    )
                case "expect":
                    let status = OutputMeterPolicy.status(state, at: clock.now())
                    let expected = try XCTUnwrap(step.remaining, label)
                    switch (step.status, status) {
                    case ("allowance", .allowance(let remaining)), ("locked", .locked(let remaining, _)):
                        XCTAssertEqual(remaining, expected, accuracy: 0.001, label)
                    default:
                        XCTFail("\(label): expected \(step.status ?? "nil"), got \(status)")
                    }
                    if let tamper = step.tamperEvents {
                        XCTAssertEqual(OutputMeterPolicy.reconcile(state, at: clock.now()).tamperEvents, tamper, label)
                    }
                default:
                    XCTFail("\(label): unknown op")
                }
            }
        }
    }

    func testStoredFormRoundTrips() throws {
        let clock = ManualClock()
        var state = OutputMeterPolicy.charge(.fresh(at: clock.now()), seconds: 600, at: clock.now())
        state.tamperEvents = 2
        let decoded = try XCTUnwrap(OutputMeterState.decoded(from: state.encoded()))
        XCTAssertEqual(decoded, state)
    }

    func testUnknownVersionIsUnreadable() throws {
        var state = OutputMeterState.fresh(at: ManualClock().now())
        state.version = 99
        XCTAssertNil(OutputMeterState.decoded(from: try state.encoded()))
    }

    func testShapeGate() {
        XCTAssertTrue(ShapeGate.allows(adding: 1, existing: 3, entitlement: .free))
        XCTAssertFalse(ShapeGate.allows(adding: 1, existing: 4, entitlement: .free))
        XCTAssertFalse(ShapeGate.allows(adding: 3, existing: 2, entitlement: .free))
        XCTAssertFalse(ShapeGate.allows(adding: 1, existing: 4, entitlement: .pending))
        XCTAssertTrue(ShapeGate.allows(adding: 40, existing: 40, entitlement: .unlocked))
        XCTAssertTrue(ShapeGate.allows(adding: 0, existing: 9, entitlement: .free))
        XCTAssertTrue(ShapeGate.isOverCap(shapeCount: 5, entitlement: .free))
        XCTAssertFalse(ShapeGate.isOverCap(shapeCount: 4, entitlement: .free))
        XCTAssertFalse(ShapeGate.isOverCap(shapeCount: 5, entitlement: .pending))
        XCTAssertFalse(ShapeGate.isOverCap(shapeCount: 5, entitlement: .unlocked))
    }
}
