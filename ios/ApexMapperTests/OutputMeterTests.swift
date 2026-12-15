import XCTest
import Combine
import ApexCore
@testable import ApexMapper

/// The meter runtime against in-memory storage and a hand-moved clock.
@MainActor
final class OutputMeterTests: XCTestCase {
    private var persistence: InMemoryMeterPersistence!
    private var clock: ManualClock!

    override func setUp() async throws {
        persistence = InMemoryMeterPersistence()
        clock = ManualClock()
    }

    private func liveMeter() -> OutputMeter {
        let meter = OutputMeter(persistence: persistence, clock: clock)
        meter.setOutputLive(true)
        addTeardownBlock { @MainActor in meter.setOutputLive(false) }
        return meter
    }

    private func tick(_ meter: OutputMeter, times: Int) {
        for _ in 0..<times {
            clock.advance(by: 1)
            meter.tick(elapsed: 1)
        }
    }

    private func remaining(_ status: MeterStatus) -> TimeInterval? {
        if case .allowance(let remaining) = status { return remaining }
        return nil
    }

    func testTickChargesUsage() {
        let meter = liveMeter()
        tick(meter, times: 30)
        XCTAssertEqual(meter.state.usedSeconds, 30)
        XCTAssertEqual(remaining(meter.status), 570)
    }

    func testTickIgnoredWhenNotLive() {
        let meter = OutputMeter(persistence: persistence, clock: clock)
        tick(meter, times: 10)
        XCTAssertEqual(meter.state.usedSeconds, 0)
        XCTAssertEqual(remaining(meter.status), 600)
    }

    func testTickClampsLargeGaps() {
        let meter = liveMeter()
        meter.tick(elapsed: 500)
        XCTAssertEqual(meter.state.usedSeconds, 2)
        meter.tick(elapsed: -40)
        meter.tick(elapsed: .nan)
        XCTAssertEqual(meter.state.usedSeconds, 2)
    }

    func testPrechargeIsPersistedBeforeUsage() throws {
        let meter = liveMeter()
        for elapsed in [1, 2, 0.4, 1.7, 2, 2, 0.1, 1, 2, 1.3] as [TimeInterval] {
            clock.advance(by: elapsed)
            meter.tick(elapsed: elapsed)
            let stored = try XCTUnwrap(persistence.stored).usedSeconds
            XCTAssertGreaterThanOrEqual(stored, meter.state.usedSeconds)
            XCTAssertLessThanOrEqual(stored, meter.state.usedSeconds + FreeTier.precharge)
        }
    }

    func testPrechargeDoesNotWriteEveryTick() {
        let meter = liveMeter()
        let before = persistence.saveCount
        tick(meter, times: 40)
        XCTAssertLessThanOrEqual(persistence.saveCount - before, 12)
    }

    func testFlushWritesExactUsage() {
        let meter = liveMeter()
        tick(meter, times: 7)
        XCTAssertGreaterThan(persistence.stored!.usedSeconds, meter.state.usedSeconds)
        meter.flush()
        XCTAssertEqual(persistence.stored, meter.state)
    }

    func testStoppingOutputFlushes() {
        let meter = liveMeter()
        tick(meter, times: 12)
        meter.setOutputLive(false)
        XCTAssertFalse(meter.isOutputLive)
        XCTAssertEqual(persistence.stored?.usedSeconds, 12)
        tick(meter, times: 5)
        XCTAssertEqual(meter.state.usedSeconds, 12)
    }

    func testReachingAllowanceLocksAndPublishes() {
        let meter = liveMeter()
        var published: [MeterStatus] = []
        let sink = meter.$status.dropFirst().sink { published.append($0) }
        defer { sink.cancel() }
        tick(meter, times: 600)
        XCTAssertTrue(meter.status.isLocked)
        XCTAssertNotNil(persistence.stored?.lock)
        XCTAssertEqual(persistence.stored?.usedSeconds, 600)
        // One publish per whole second, never more.
        XCTAssertEqual(published.count, 600)
        tick(meter, times: 3)
        XCTAssertEqual(meter.state.usedSeconds, 600)
    }

    func testSubSecondTicksPublishOncePerSecond() {
        let meter = liveMeter()
        var published = 0
        let sink = meter.$status.dropFirst().sink { _ in published += 1 }
        defer { sink.cancel() }
        for _ in 0..<40 {
            clock.advance(by: 0.25)
            meter.tick(elapsed: 0.25)
        }
        XCTAssertEqual(meter.state.usedSeconds, 10, accuracy: 1e-9)
        XCTAssertEqual(published, 10)
    }

    func testKilledWhilePrechargedLocksOnNextLaunch() {
        persistence.stored = OutputMeterState(usedSeconds: 595, lock: nil, highWaterWall: clock.sample.wall, tamperEvents: 0)
        let meter = liveMeter()
        tick(meter, times: 3)
        XCTAssertEqual(meter.state.usedSeconds, 598)
        XCTAssertFalse(meter.status.isLocked)
        XCTAssertEqual(persistence.stored?.usedSeconds, 600)
        XCTAssertNil(persistence.stored?.lock)

        // Force-quit: no flush. The next launch reads the pre-charged copy.
        clock.advance(by: 30)
        let relaunched = OutputMeter(persistence: persistence, clock: clock)
        XCTAssertTrue(relaunched.status.isLocked)
        XCTAssertNotNil(persistence.stored?.lock)
    }

    func testReconcileNowClearsExpiredLock() {
        let meter = liveMeter()
        tick(meter, times: 600)
        meter.setOutputLive(false)
        XCTAssertTrue(meter.status.isLocked)
        clock.advance(by: 86_400)
        meter.reconcileNow()
        XCTAssertEqual(remaining(meter.status), 600)
        XCTAssertNil(persistence.stored?.lock)
        XCTAssertEqual(persistence.stored?.usedSeconds, 0)
    }

    #if DEBUG
    func testDebugHooks() {
        let meter = OutputMeter(persistence: persistence, clock: clock)
        meter.debugSetUsed(590)
        XCTAssertEqual(remaining(meter.status), 10)
        XCTAssertEqual(persistence.stored?.usedSeconds, 590)

        meter.debugSetUsed(600)
        XCTAssertTrue(meter.status.isLocked)
        XCTAssertNotNil(persistence.stored?.lock)

        meter.debugExpireLock()
        XCTAssertEqual(remaining(meter.status), 600)
        XCTAssertNil(persistence.stored?.lock)

        meter.debugSetUsed(300)
        meter.debugReset()
        XCTAssertEqual(remaining(meter.status), 600)
        XCTAssertEqual(persistence.stored?.usedSeconds, 0)
    }
    #endif

    func testUnreadableStorageIsNeverOverwritten() {
        // Before the first unlock the Keychain can't be read. A stored lock must survive this session.
        let locked = OutputMeterPolicy.charge(.fresh(at: clock.now()), seconds: FreeTier.outputAllowance, at: clock.now())
        persistence.stored = locked
        persistence.isUnavailable = true
        let meter = liveMeter()
        tick(meter, times: 20)
        meter.flush()
        XCTAssertEqual(persistence.saveCount, 0)
        XCTAssertEqual(persistence.stored, locked)

        // Once it can be read, the stored lock wins and this session's usage can't undo it.
        persistence.isUnavailable = false
        tick(meter, times: 1)
        XCTAssertTrue(meter.status.isLocked)
        XCTAssertNotNil(persistence.stored?.lock)
    }

    func testUnreadableStorageAddsSessionUsageOnceReadable() {
        persistence.stored = OutputMeterPolicy.charge(.fresh(at: clock.now()), seconds: 500, at: clock.now())
        persistence.isUnavailable = true
        let meter = liveMeter()
        tick(meter, times: 30)
        persistence.isUnavailable = false
        meter.reconcileNow()
        XCTAssertEqual(meter.state.usedSeconds, 530, accuracy: 0.001)
    }

    func testLockEndIsNoticedWithoutOutput() {
        let meter = OutputMeter(persistence: persistence, clock: clock)
        meter.debugSetUsed(FreeTier.outputAllowance)
        XCTAssertTrue(meter.status.isLocked)
        clock.advance(by: FreeTier.lockDuration + 1)
        // The one-shot timer fires at the lock's end; calling what it calls stands in for waiting a day.
        meter.reconcileNow()
        XCTAssertFalse(meter.status.isLocked)
    }
}
