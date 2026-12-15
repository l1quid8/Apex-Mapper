import Foundation
import ApexCore

/// Keeps the meter in the Keychain, which outlives deleting and reinstalling the app.
/// One generic-password item: service `com.apexmapper.ios.paywall`, account `output-meter.v1`,
/// `kSecAttrAccessibleAfterFirstUnlock`, never synchronizable. The value is `OutputMeterState.encoded()`.
final class KeychainMeterPersistence: OutputMeterPersistence {
    static let service = "com.apexmapper.ios.paywall"
    static let account = "output-meter.v1"

    let service: String
    let account: String

    /// Tests pass their own account so they never touch the real meter.
    init(service: String = KeychainMeterPersistence.service, account: String = KeychainMeterPersistence.account) {
        self.service = service
        self.account = account
    }

    func load() -> OutputMeterState? {
        // Task 2 implements.
        nil
    }

    func save(_ state: OutputMeterState) {
        // Task 2 implements.
    }

    /// Deletes the item. Tests and the DEBUG reset only.
    func remove() {
        // Task 2 implements.
    }
}

/// The real clocks: wall time, uptime that keeps counting through sleep, and this boot's ID.
final class SystemClock: ClockSource {
    func now() -> ClockSample {
        // Task 2 implements: clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) and sysctl kern.bootsessionuuid.
        ClockSample(wall: Date(), uptime: ProcessInfo.processInfo.systemUptime, bootID: "")
    }
}
