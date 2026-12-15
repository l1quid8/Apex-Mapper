import XCTest
import Security
import ApexCore
@testable import ApexMapper

/// Each test uses its own Keychain account and deletes it afterwards.
@MainActor
final class KeychainMeterPersistenceTests: XCTestCase {
    private var persistence: KeychainMeterPersistence!

    override func setUpWithError() throws {
        try super.setUpWithError()
        persistence = KeychainMeterPersistence(account: "test-\(UUID())")
        // An unsigned build (CI uses CODE_SIGNING_ALLOWED=NO) has no Keychain on the simulator. Signed builds,
        // including every shipped one, do. Run the tests signed to cover this file.
        let probe: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: persistence.service,
            kSecAttrAccount as String: "probe",
        ]
        if SecItemCopyMatching(probe as CFDictionary, nil) == errSecMissingEntitlement {
            throw XCTSkip("Keychain needs a signed build (errSecMissingEntitlement).")
        }
    }

    override func tearDown() {
        persistence?.remove()
        persistence = nil
        super.tearDown()
    }

    private func state(used: TimeInterval, lockedAt uptime: TimeInterval?, tamperEvents: Int = 0) -> OutputMeterState {
        let lock = uptime.map {
            OutputMeterState.Lock(startedWall: Date(timeIntervalSince1970: 1_800_000_000), startedUptime: $0, bootID: "boot-a")
        }
        return OutputMeterState(usedSeconds: used, lock: lock,
                                highWaterWall: Date(timeIntervalSince1970: 1_800_000_100), tamperEvents: tamperEvents)
    }

    func testLoadReturnsNilWhenEmpty() {
        XCTAssertNil(persistence.load())
    }

    func testSaveThenLoadRoundTrips() {
        let saved = state(used: 600, lockedAt: 1_234.5, tamperEvents: 2)
        persistence.save(saved)
        XCTAssertEqual(persistence.load(), saved)
    }

    func testSaveOverwrites() {
        persistence.save(state(used: 10, lockedAt: nil))
        let second = state(used: 600, lockedAt: 50, tamperEvents: 1)
        persistence.save(second)
        XCTAssertEqual(persistence.load(), second)
    }

    func testRemoveDeletes() {
        persistence.save(state(used: 10, lockedAt: nil))
        persistence.remove()
        XCTAssertNil(persistence.load())
    }

    func testUndecodableItemLoadsNil() {
        let item: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: persistence.service,
            kSecAttrAccount as String: persistence.account,
            kSecAttrSynchronizable as String: kCFBooleanFalse as Any,
            kSecValueData as String: Data("junk".utf8),
        ]
        XCTAssertEqual(SecItemAdd(item as CFDictionary, nil), errSecSuccess)
        XCTAssertNil(persistence.load())
    }

    func testSystemClockUptimeIsMonotonicAndBootIDStable() throws {
        let clock = SystemClock()
        let first = clock.now()
        Thread.sleep(forTimeInterval: 0.05)
        let second = clock.now()
        XCTAssertGreaterThan(second.uptime, first.uptime)
        XCTAssertGreaterThanOrEqual(second.uptime - first.uptime, 0.04)
        XCTAssertFalse(first.bootID.isEmpty)
        XCTAssertEqual(first.bootID, second.bootID)
    }
}
