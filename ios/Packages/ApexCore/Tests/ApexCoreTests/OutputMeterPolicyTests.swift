import XCTest
@testable import ApexCore

/// Random walks of clock changes, reboots, reconciles and charges against `OutputMeterPolicy`.
final class OutputMeterPolicyTests: XCTestCase {
    /// Fixed-seed generator so every failure replays.
    private struct LCG: RandomNumberGenerator {
        var state: UInt64
        init(seed: UInt64) { state = seed }
        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state
        }
    }

    /// Plays a walk and checks that whenever the shown status goes from locked to unlocked,
    /// at least `lockDuration` of real time has passed since it locked, less `slack`.
    private struct Walk {
        let clock = ManualClock()
        var state: OutputMeterState
        var realTime: TimeInterval = 0
        var lockedSince: TimeInterval?
        var slack: TimeInterval = 0
        /// Allow the time real time was ahead of the high-water mark when the lock started.
        var allowsLagSlack = false
        var bootCount = 0
        var locksEnded = 0
        var trail: [String] = []

        init() {
            state = .fresh(at: clock.now())
        }

        var realWall: Date {
            Date(timeIntervalSince1970: 1_800_000_000 + realTime)
        }

        mutating func advance(_ seconds: TimeInterval) {
            clock.advance(by: seconds)
            realTime += seconds
            trail.append("advance \(seconds)")
        }

        mutating func setWall(_ delta: TimeInterval) {
            clock.setWall(by: delta)
            trail.append("setWall \(delta)")
        }

        mutating func reconcile() {
            state = OutputMeterPolicy.reconcile(state, at: clock.now())
            trail.append("reconcile")
        }

        mutating func charge(_ seconds: TimeInterval) {
            let now = clock.now()
            state = OutputMeterPolicy.charge(OutputMeterPolicy.reconcile(state, at: now), seconds: seconds, at: now)
            trail.append("charge \(seconds)")
        }

        /// Reboots, then sets the wall clock to real time plus `wallOffset`.
        mutating func reboot(offFor: TimeInterval, uptimeAfterBoot: TimeInterval, wallOffset: TimeInterval, withBootIDs: Bool) {
            bootCount += 1
            clock.reboot(bootID: withBootIDs ? "boot-\(bootCount)" : "", offFor: offFor, uptimeAfterBoot: uptimeAfterBoot)
            realTime += offFor + uptimeAfterBoot
            clock.sample.wall = realWall.addingTimeInterval(wallOffset)
            trail.append("reboot off \(offFor) up \(uptimeAfterBoot) wall \(wallOffset)")
        }

        mutating func check(file: StaticString = #filePath, line: UInt = #line) {
            let locked = OutputMeterPolicy.status(state, at: clock.now()).isLocked
            if locked, lockedSince == nil {
                lockedSince = realTime
                let highWater = OutputMeterPolicy.reconcile(state, at: clock.now()).highWaterWall
                slack = allowsLagSlack ? max(0, realWall.timeIntervalSince(highWater)) : 0
            } else if !locked, let since = lockedSince {
                XCTAssertGreaterThanOrEqual(
                    realTime - since + slack, FreeTier.lockDuration - 0.001,
                    "lock ended early after: \(trail.joined(separator: ", "))", file: file, line: line
                )
                lockedSince = nil
                locksEnded += 1
                // The person sees the allowance, so the app has reconciled.
                reconcile()
            }
        }
    }

    func testNoSequenceOfClockChangesEndsALockEarlierThanRealTimeWithoutAReboot() {
        var locksEnded = 0
        for seed in 1...60 as ClosedRange<UInt64> {
            var rng = LCG(seed: seed)
            var walk = Walk()
            for _ in 0..<200 {
                switch Int.random(in: 0..<4, using: &rng) {
                case 0: walk.advance(Double(Int.random(in: 0...20_000, using: &rng)))
                case 1: walk.setWall(Double(Int.random(in: -300_000...300_000, using: &rng)))
                case 2: walk.reconcile()
                default: walk.charge(Double(Int.random(in: 0...300, using: &rng)))
                }
                walk.check()
            }
            locksEnded += walk.locksEnded
        }
        XCTAssertGreaterThan(locksEnded, 20)
    }

    /// Each reboot opens the app with the clock right or behind, never ahead (that is the known offline hole).
    /// Once the app has seen the boot, the clock can go anywhere.
    /// Known gap: real time spent with the clock behind the high-water mark before the lock starts counts as
    /// served after a reboot. The state has no trusted time to bound it, so the walk allows exactly that.
    func testRebootWithClockBehindNeverShortensLock() {
        var locksEnded = 0
        for seed in 1...120 as ClosedRange<UInt64> {
            var rng = LCG(seed: seed)
            var walk = Walk()
            walk.allowsLagSlack = true
            let withBootIDs = seed % 3 != 0
            for _ in 0..<200 {
                switch Int.random(in: 0..<5, using: &rng) {
                case 0: walk.advance(Double(Int.random(in: 0...20_000, using: &rng)))
                case 1: walk.setWall(Double(Int.random(in: -300_000...300_000, using: &rng)))
                case 2: walk.reconcile()
                case 3: walk.charge(Double(Int.random(in: 0...300, using: &rng)))
                default:
                    let offset = Bool.random(using: &rng) ? 0 : -Double(Int.random(in: 0...300_000, using: &rng))
                    walk.reboot(
                        offFor: Double(Int.random(in: 0...20_000, using: &rng)),
                        uptimeAfterBoot: Double(Int.random(in: 1...2_000, using: &rng)),
                        wallOffset: offset,
                        withBootIDs: withBootIDs
                    )
                    walk.check()
                    walk.reconcile()
                }
                walk.check()
            }
            locksEnded += walk.locksEnded
        }
        XCTAssertGreaterThan(locksEnded, 20)
    }

    func testUsageNeverDecreasesWhileUnlockedAllowanceIsRunning() {
        for seed in 1...60 as ClosedRange<UInt64> {
            var rng = LCG(seed: seed)
            var walk = Walk()
            for _ in 0..<200 {
                var before = walk.state
                switch Int.random(in: 0..<5, using: &rng) {
                case 0: walk.advance(Double(Int.random(in: 0...20_000, using: &rng)))
                case 1: walk.setWall(Double(Int.random(in: -300_000...300_000, using: &rng)))
                case 2: walk.reconcile()
                case 3:
                    // Charging reconciles first. Check that step on its own.
                    walk.reconcile()
                    assertUsageKept(from: before, to: walk.state, walk.trail)
                    before = walk.state
                    walk.charge(Double(Int.random(in: -50...300, using: &rng)))
                default:
                    walk.reboot(
                        offFor: Double(Int.random(in: 0...20_000, using: &rng)),
                        uptimeAfterBoot: Double(Int.random(in: 1...2_000, using: &rng)),
                        wallOffset: Double(Int.random(in: -300_000...300_000, using: &rng)),
                        withBootIDs: seed % 2 == 0
                    )
                }
                assertUsageKept(from: before, to: walk.state, walk.trail)
            }
        }
    }

    /// Only a lock ending gives the allowance back, and then all of it.
    private func assertUsageKept(from before: OutputMeterState, to after: OutputMeterState, _ trail: [String], line: UInt = #line) {
        guard after.usedSeconds < before.usedSeconds else { return }
        let message = trail.joined(separator: ", ")
        XCTAssertNotNil(before.lock, message, line: line)
        XCTAssertNil(after.lock, message, line: line)
        XCTAssertEqual(after.usedSeconds, 0, message, line: line)
    }

    func testSanitizedFailsClosed() {
        let clock = ManualClock()
        var state = OutputMeterState.fresh(at: clock.now())

        state.usedSeconds = .nan
        XCTAssertTrue(OutputMeterPolicy.status(OutputMeterPolicy.reconcile(state, at: clock.now()), at: clock.now()).isLocked)

        state.usedSeconds = .infinity
        XCTAssertTrue(OutputMeterPolicy.status(state, at: clock.now()).isLocked)

        state.usedSeconds = -5
        XCTAssertEqual(OutputMeterPolicy.status(state, at: clock.now()), .allowance(remaining: 600))

        state.usedSeconds = 0
        state.tamperEvents = -3
        XCTAssertEqual(OutputMeterPolicy.reconcile(state, at: clock.now()).tamperEvents, 0)
    }

    /// Set the clock back, use up the allowance, put the clock right and reboot.
    func testClockBehindWhenTheLockStartsDoesNotShortenItAfterAReboot() {
        let clock = ManualClock()
        var state = OutputMeterState.fresh(at: clock.now())
        clock.setWall(by: -86_400)
        state = OutputMeterPolicy.charge(OutputMeterPolicy.reconcile(state, at: clock.now()), seconds: 600, at: clock.now())
        clock.setWall(by: 86_400)
        clock.reboot(bootID: "boot-b", offFor: 60, uptimeAfterBoot: 30)
        XCTAssertEqual(OutputMeterPolicy.status(state, at: clock.now()).isLocked, true)
    }

    /// Reboot with the clock back (the lock restarts), then put it right and reboot again.
    func testPuttingTheClockRightAfterATamperRestartDoesNotEndTheLock() {
        let clock = ManualClock()
        var state = OutputMeterState.fresh(at: clock.now())
        state = OutputMeterPolicy.charge(state, seconds: 600, at: clock.now())
        clock.reboot(bootID: "boot-b", offFor: 60, uptimeAfterBoot: 30)
        clock.setWall(by: -172_800)
        state = OutputMeterPolicy.reconcile(state, at: clock.now())
        XCTAssertEqual(state.tamperEvents, 1)
        clock.setWall(by: 172_800)
        clock.reboot(bootID: "boot-c", offFor: 60, uptimeAfterBoot: 30)
        XCTAssertEqual(OutputMeterPolicy.status(state, at: clock.now()).isLocked, true)
    }
}
