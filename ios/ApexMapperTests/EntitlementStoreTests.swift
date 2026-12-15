import XCTest
import ApexCore
@testable import ApexMapper

/// Stands in for the App Store. Ownership, purchase results and timing are all set by the test.
@MainActor
final class FakeEntitlementSource: EntitlementSource {
    struct PurchaseFailed: LocalizedError {
        var errorDescription: String? { "Purchase failed." }
    }

    var owned: Set<String> = []
    /// Seconds `ownedProductIDs()` waits before answering.
    var delay: TimeInterval = 0
    /// While true, `ownedProductIDs()` doesn't answer until `answer()`.
    var holdsAnswer = false
    var purchaseOutcome: PurchaseOutcome = .purchased
    var purchaseError: Error?
    /// Ownership granted when a purchase completes.
    var ownsAfterPurchase = true
    var price: String? = "$9.99"
    private(set) var restoreCount = 0
    private var continuation: AsyncStream<Void>.Continuation?
    private var held: [CheckedContinuation<Void, Never>] = []

    func ownedProductIDs() async -> Set<String> {
        if delay > 0 {
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
        if holdsAnswer {
            await withCheckedContinuation { held.append($0) }
        }
        return owned
    }

    func answer() {
        holdsAnswer = false
        held.forEach { $0.resume() }
        held = []
    }

    func transactionUpdates() -> AsyncStream<Void> {
        AsyncStream { continuation = $0 }
    }

    func sendTransactionUpdate() {
        continuation?.yield()
    }

    func displayPrice(productID: String) async -> String? { price }

    func purchase(productID: String) async throws -> PurchaseOutcome {
        if let purchaseError { throw purchaseError }
        if purchaseOutcome == .purchased, ownsAfterPurchase {
            owned.insert(productID)
        }
        return purchaseOutcome
    }

    func restore() async throws {
        restoreCount += 1
    }
}

@MainActor
final class EntitlementStoreTests: XCTestCase {
    private let unlock = EntitlementStore.unlockProductID

    private func makeStore(_ source: FakeEntitlementSource, timeout: TimeInterval = 3) -> EntitlementStore {
        addTeardownBlock { @MainActor in source.answer() }
        return EntitlementStore(source: source, resolveTimeout: timeout)
    }

    private func waitFor(
        _ condition: @MainActor () -> Bool,
        timeout: TimeInterval = 2,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                XCTFail("Timed out waiting for condition", file: file, line: line)
                return
            }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    func testStartResolvesFreeWhenNotOwned() async {
        let store = makeStore(FakeEntitlementSource())
        XCTAssertEqual(store.entitlement, .pending)
        store.start()
        await waitFor { store.entitlement == .free }
        await waitFor { store.displayPrice == "$9.99" }
    }

    func testStartResolvesUnlockedWhenOwned() async {
        let source = FakeEntitlementSource()
        source.owned = [unlock]
        let store = makeStore(source)
        store.start()
        store.start()
        await waitFor { store.entitlement == .unlocked }
    }

    func testTimeoutFallsBackToFree() async {
        let source = FakeEntitlementSource()
        source.holdsAnswer = true
        let store = makeStore(source, timeout: 0.1)
        store.start()
        XCTAssertEqual(store.entitlement, .pending)
        await waitFor { store.entitlement == .free }
    }

    func testLateOwnershipStillUnlocksAfterTimeout() async {
        let source = FakeEntitlementSource()
        source.owned = [unlock]
        source.holdsAnswer = true
        let store = makeStore(source, timeout: 0.1)
        store.start()
        await waitFor { store.entitlement == .free }
        source.answer()
        await waitFor { store.entitlement == .unlocked }
    }

    func testSlowAnswerBeforeTimeoutNeverShowsFree() async {
        let source = FakeEntitlementSource()
        source.owned = [unlock]
        source.delay = 0.05
        let store = makeStore(source, timeout: 1)
        store.start()
        await waitFor { store.entitlement != .pending }
        XCTAssertEqual(store.entitlement, .unlocked)
    }

    func testPurchaseSuccessUnlocks() async {
        let store = makeStore(FakeEntitlementSource())
        await store.refresh()
        XCTAssertEqual(store.entitlement, .free)
        await store.purchase()
        XCTAssertEqual(store.entitlement, .unlocked)
        XCTAssertEqual(store.purchaseState, .idle)
    }

    func testPurchasePendingSetsAwaitingApproval() async {
        let source = FakeEntitlementSource()
        source.purchaseOutcome = .pending
        let store = makeStore(source)
        store.start()
        await waitFor { store.entitlement == .free }
        await store.purchase()
        XCTAssertEqual(store.purchaseState, .awaitingApproval)
        XCTAssertEqual(store.entitlement, .free)

        // Ask to Buy approved later.
        source.owned = [unlock]
        source.sendTransactionUpdate()
        await waitFor { store.entitlement == .unlocked }
        XCTAssertEqual(store.purchaseState, .idle)
    }

    func testPurchaseCancelledReturnsToIdle() async {
        let source = FakeEntitlementSource()
        source.purchaseOutcome = .cancelled
        let store = makeStore(source)
        await store.refresh()
        await store.purchase()
        XCTAssertEqual(store.purchaseState, .idle)
        XCTAssertEqual(store.entitlement, .free)
    }

    func testPurchaseErrorSetsFailed() async {
        let source = FakeEntitlementSource()
        source.purchaseError = FakeEntitlementSource.PurchaseFailed()
        let store = makeStore(source)
        await store.refresh()
        await store.purchase()
        XCTAssertEqual(store.purchaseState, .failed("Purchase failed."))
        XCTAssertEqual(store.entitlement, .free)
    }

    func testTransactionUpdateRefreshes() async {
        let source = FakeEntitlementSource()
        let store = makeStore(source)
        store.start()
        await waitFor { store.entitlement == .free }
        source.owned = [unlock]
        source.sendTransactionUpdate()
        await waitFor { store.entitlement == .unlocked }
    }

    func testRefundLocksAgain() async {
        let source = FakeEntitlementSource()
        source.owned = [unlock]
        let store = makeStore(source)
        store.start()
        await waitFor { store.entitlement == .unlocked }
        source.owned = []
        source.sendTransactionUpdate()
        await waitFor { store.entitlement == .free }
    }

    func testRestoreRefreshes() async {
        let source = FakeEntitlementSource()
        let store = makeStore(source)
        await store.refresh()
        XCTAssertEqual(store.entitlement, .free)
        source.owned = [unlock]
        await store.restore()
        XCTAssertEqual(source.restoreCount, 1)
        XCTAssertEqual(store.entitlement, .unlocked)
    }

    func testOtherProductsDoNotUnlock() async {
        let source = FakeEntitlementSource()
        source.owned = ["com.apexmapper.ios.other"]
        let store = makeStore(source)
        await store.refresh()
        XCTAssertEqual(store.entitlement, .free)
    }

    func testUnlockedLastTimeWaitsLongerBeforeFallingBackToFree() {
        let suite = "apex.paywall.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        addTeardownBlock { UserDefaults().removePersistentDomain(forName: suite) }
        let store = EntitlementStore(source: FakeEntitlementSource(), resolveTimeout: 3, unlockedResolveTimeout: 30, launchHints: defaults)
        XCTAssertEqual(store.effectiveResolveTimeout, 3)
        defaults.set(true, forKey: EntitlementStore.lastKnownUnlockedKey)
        XCTAssertEqual(store.effectiveResolveTimeout, 30)
    }

    func testRefreshRecordsTheLaunchHint() async {
        let suite = "apex.paywall.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        addTeardownBlock { UserDefaults().removePersistentDomain(forName: suite) }
        let source = FakeEntitlementSource()
        source.owned = [EntitlementStore.unlockProductID]
        let store = EntitlementStore(source: source, launchHints: defaults)
        await store.refresh()
        XCTAssertTrue(defaults.bool(forKey: EntitlementStore.lastKnownUnlockedKey))
        source.owned = []
        await store.refresh()
        XCTAssertFalse(defaults.bool(forKey: EntitlementStore.lastKnownUnlockedKey))
    }

    func testClosingTheSheetClearsAWaitingApproval() async {
        let source = FakeEntitlementSource()
        source.purchaseOutcome = .pending
        let store = makeStore(source)
        await store.purchase()
        XCTAssertEqual(store.purchaseState, .awaitingApproval)
        store.sheetDidClose()
        XCTAssertEqual(store.purchaseState, .idle)
    }
}
