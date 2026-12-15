import Foundation
import QuartzCore
import ApexCore

/// Runs `OutputMeterPolicy` against the real clocks and storage: counts projected seconds while output is live,
/// writes usage ahead of time so a force-quit can't refund it, and publishes the status.
@MainActor
final class OutputMeter: ObservableObject {
    @Published private(set) var status: MeterStatus

    let persistence: OutputMeterPersistence
    let clock: ClockSource
    private(set) var state: OutputMeterState
    private(set) var isOutputLive = false

    /// The copy last written to (or read from) storage. While live its usage runs up to `precharge` ahead.
    private var persisted: OutputMeterState?
    private var timer: Timer?
    private var lastTickTime: CFTimeInterval = 0
    /// False while storage can't be read (before the first unlock after a reboot). Nothing is written until a
    /// read succeeds, so a lock stored there is never replaced by this session's fresh allowance.
    private var storageReadable: Bool
    /// Fires when the current lock is due to end, so the watermark comes off without waiting for output.
    private var lockEndTimer: Timer?
    private var lockEndDate: Date?

    init(persistence: OutputMeterPersistence, clock: ClockSource) {
        self.persistence = persistence
        self.clock = clock
        let now = clock.now()
        let loaded: OutputMeterState?
        switch persistence.loadResult() {
        case .found(let stored):
            loaded = stored
            storageReadable = true
        case .empty:
            loaded = nil
            storageReadable = true
        case .unavailable:
            loaded = nil
            storageReadable = false
        }
        let reconciled = OutputMeterPolicy.reconcile(loaded ?? .fresh(at: now), at: now)
        self.state = reconciled
        self.status = OutputMeterPolicy.status(reconciled, at: now)
        self.persisted = loaded
        // Keep a lock that started at launch (a killed, pre-charged session) from moving on every launch.
        if reconciled != loaded {
            save(reconciled)
        }
        scheduleLockEnd(for: status)
    }

    /// The production meter: Keychain storage and the system clocks.
    static func keychain() -> OutputMeter {
        OutputMeter(persistence: KeychainMeterPersistence(), clock: SystemClock())
    }

    /// Starts or stops counting. Stopping writes the exact usage.
    func setOutputLive(_ live: Bool) {
        guard live != isOutputLive else { return }
        isOutputLive = live
        if live {
            lastTickTime = CACurrentMediaTime()
            let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    let now = CACurrentMediaTime()
                    let elapsed = now - self.lastTickTime
                    self.lastTickTime = now
                    self.tick(elapsed: elapsed)
                }
            }
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        } else {
            timer?.invalidate()
            timer = nil
            flush()
        }
    }

    /// Adds `elapsed` monotonic seconds of live output (clamped to 0...2), reconciling first.
    /// Called by the timer; exposed for tests.
    func tick(elapsed: TimeInterval) {
        guard isOutputLive else { return }
        let seconds = elapsed.isFinite ? min(max(elapsed, 0), 2) : 0
        let now = clock.now()
        recoverStorageIfNeeded(at: now)
        state = OutputMeterPolicy.charge(OutputMeterPolicy.reconcile(state, at: now), seconds: seconds, at: now)

        // Write ahead before the in-memory usage can pass what's stored, so a kill never refunds time.
        let ahead = precharged(state)
        let storedUsage = persisted?.usedSeconds ?? -1
        let lockChanged = persisted?.lock != state.lock
        if lockChanged || (state.usedSeconds + 1 > storedUsage && ahead.usedSeconds > storedUsage) {
            save(ahead)
        }
        publish(at: now)
    }

    /// Reconciles against the clocks now (launch, foreground) and publishes the status.
    func reconcileNow() {
        let now = clock.now()
        recoverStorageIfNeeded(at: now)
        let before = state
        state = OutputMeterPolicy.reconcile(state, at: now)
        if state != before {
            save(isOutputLive ? precharged(state) : state)
        }
        publish(at: now)
    }

    /// Writes the exact usage, dropping any pre-charge (resign active, background, output stopped).
    func flush() {
        recoverStorageIfNeeded(at: clock.now())
        guard state != persisted else { return }
        save(state)
    }

    #if DEBUG
    func debugReset() {
        state = .fresh(at: clock.now())
        debugCommit()
    }

    func debugSetUsed(_ seconds: TimeInterval) {
        state.lock = nil
        state.usedSeconds = seconds
        debugCommit()
    }

    func debugExpireLock() {
        guard state.lock != nil else { return }
        let now = clock.now()
        state.lock = OutputMeterState.Lock(
            startedWall: now.wall.addingTimeInterval(-FreeTier.lockDuration),
            startedUptime: now.uptime - FreeTier.lockDuration,
            bootID: now.bootID
        )
        debugCommit()
    }

    private func debugCommit() {
        let now = clock.now()
        state = OutputMeterPolicy.reconcile(state, at: now)
        save(isOutputLive ? precharged(state) : state)
        publish(at: now)
    }
    #endif

    // MARK: - Private

    private func precharged(_ state: OutputMeterState) -> OutputMeterState {
        var copy = state
        copy.usedSeconds = min(FreeTier.outputAllowance, state.usedSeconds + FreeTier.precharge)
        return copy
    }

    private func save(_ copy: OutputMeterState) {
        guard storageReadable else { return }
        persistence.save(copy)
        persisted = copy
    }

    /// Once storage can be read again, adopts what it holds and adds this session's usage on top.
    private func recoverStorageIfNeeded(at now: ClockSample) {
        guard !storageReadable else { return }
        switch persistence.loadResult() {
        case .found(let stored):
            storageReadable = true
            persisted = stored
            let sessionUsage = state.usedSeconds
            state = OutputMeterPolicy.charge(OutputMeterPolicy.reconcile(stored, at: now), seconds: sessionUsage, at: now)
            if state != stored {
                save(isOutputLive ? precharged(state) : state)
            }
        case .empty:
            storageReadable = true
        case .unavailable:
            break
        }
    }

    /// Keeps one timer aimed at the end of the current lock.
    private func scheduleLockEnd(for status: MeterStatus) {
        guard case .locked(_, let until) = status else {
            lockEndTimer?.invalidate()
            lockEndTimer = nil
            lockEndDate = nil
            return
        }
        if let lockEndDate, abs(lockEndDate.timeIntervalSince(until)) < 5 { return }
        lockEndTimer?.invalidate()
        let timer = Timer(fire: until.addingTimeInterval(1), interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.reconcileNow() }
        }
        RunLoop.main.add(timer, forMode: .common)
        lockEndTimer = timer
        lockEndDate = until
    }

    /// Publishes only when the status changed at whole-second resolution, to keep SwiftUI quiet.
    private func publish(at now: ClockSample) {
        let next = OutputMeterPolicy.status(state, at: now)
        if Self.wholeSeconds(next) != Self.wholeSeconds(status) {
            status = next
        }
        scheduleLockEnd(for: next)
    }

    private static func wholeSeconds(_ status: MeterStatus) -> (locked: Bool, seconds: Int) {
        switch status {
        case .allowance(let remaining): return (false, Int(remaining.rounded(.up)))
        case .locked(let remaining, _): return (true, Int(remaining.rounded(.up)))
        }
    }
}
