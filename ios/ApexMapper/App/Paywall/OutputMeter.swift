import Foundation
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

    init(persistence: OutputMeterPersistence, clock: ClockSource) {
        self.persistence = persistence
        self.clock = clock
        let now = clock.now()
        let reconciled = OutputMeterPolicy.reconcile(persistence.load() ?? .fresh(at: now), at: now)
        self.state = reconciled
        self.status = OutputMeterPolicy.status(reconciled, at: now)
    }

    /// The production meter: Keychain storage and the system clocks.
    static func keychain() -> OutputMeter {
        OutputMeter(persistence: KeychainMeterPersistence(), clock: SystemClock())
    }

    /// Starts or stops counting. Stopping writes the exact usage.
    func setOutputLive(_ live: Bool) {
        // Task 3 implements: 1 s timer while live, flush on stop.
        isOutputLive = live
    }

    /// Adds `elapsed` monotonic seconds of live output (clamped to 0...2), reconciling first.
    /// Called by the timer; exposed for tests.
    func tick(elapsed: TimeInterval) {
        // Task 3 implements.
    }

    /// Reconciles against the clocks now (launch, foreground) and publishes the status.
    func reconcileNow() {
        // Task 3 implements.
    }

    /// Writes the exact usage, dropping any pre-charge (resign active, background, output stopped).
    func flush() {
        // Task 3 implements.
    }

    #if DEBUG
    func debugReset() {}
    func debugSetUsed(_ seconds: TimeInterval) {}
    func debugExpireLock() {}
    #endif
}
