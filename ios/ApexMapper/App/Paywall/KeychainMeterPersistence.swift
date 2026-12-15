import Foundation
import Security
import os
import ApexCore

private let paywallLog = Logger(subsystem: "com.apexmapper.ios", category: "Paywall")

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

    /// Finds the item. Never matches a synced copy.
    private var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: kCFBooleanFalse as Any,
        ]
    }

    func load() -> OutputMeterState? {
        let (status, data) = read()
        guard status == errSecSuccess else { return nil }
        return data.flatMap(OutputMeterState.decoded(from:))
    }

    /// Unlike `load()`, tells a missing item apart from a Keychain that can't be read yet, so the meter never
    /// replaces a stored lock with a fresh allowance. Unreadable data fails closed: the allowance counts as used.
    func loadResult() -> MeterLoadResult {
        let (status, data) = read()
        switch status {
        case errSecSuccess:
            if let state = data.flatMap(OutputMeterState.decoded(from:)) {
                return .found(state)
            }
            paywallLog.error("Meter item unreadable")
            return .found(OutputMeterState(usedSeconds: FreeTier.outputAllowance, lock: nil, highWaterWall: Date(), tamperEvents: 0))
        case errSecItemNotFound:
            return .empty
        default:
            paywallLog.error("Meter load failed: \(status, privacy: .public)")
            return .unavailable
        }
    }

    private func read() -> (OSStatus, Data?) {
        var request = query
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        return (status, result as? Data)
    }

    func save(_ state: OutputMeterState) {
        let data: Data
        do {
            data = try state.encoded()
        } catch {
            paywallLog.error("Meter encode failed: \(error.localizedDescription, privacy: .public)")
            return
        }
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        var status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var item = query
            item.merge(attributes) { _, new in new }
            status = SecItemAdd(item as CFDictionary, nil)
        }
        if status != errSecSuccess {
            paywallLog.error("Meter save failed: \(status, privacy: .public)")
        }
    }

    /// Deletes the item. Tests and the DEBUG reset only.
    func remove() {
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecSuccess, status != errSecItemNotFound {
            paywallLog.error("Meter remove failed: \(status, privacy: .public)")
        }
    }
}

/// The real clocks: wall time, uptime that keeps counting through sleep, and this boot's ID.
final class SystemClock: ClockSource {
    /// Fixed for the life of the process, so read it once.
    static let bootID: String = readBootID()

    func now() -> ClockSample {
        // CLOCK_MONOTONIC_RAW counts sleep and the person can't set it. CLOCK_UPTIME_RAW and
        // ProcessInfo.systemUptime stop while asleep.
        let uptime = Double(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1e9
        return ClockSample(wall: Date(), uptime: uptime, bootID: SystemClock.bootID)
    }

    private static func readBootID() -> String {
        var size = 0
        guard sysctlbyname("kern.bootsessionuuid", nil, &size, nil, 0) == 0, size > 0 else {
            paywallLog.error("Boot ID unavailable")
            return ""
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.bootsessionuuid", &buffer, &size, nil, 0) == 0 else {
            paywallLog.error("Boot ID unavailable")
            return ""
        }
        return String(cString: buffer)
    }
}
