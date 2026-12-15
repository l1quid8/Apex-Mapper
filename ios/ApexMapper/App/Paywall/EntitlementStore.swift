import Foundation
import ApexCore

/// Result of asking the App Store to sell the unlock.
enum PurchaseOutcome: Equatable, Sendable {
    case purchased
    /// Ask to Buy or another approval is outstanding. The unlock arrives later through `transactionUpdates()`.
    case pending
    case cancelled
}

/// The App Store as the entitlement store sees it. `StoreKitEntitlementSource` is the real one; tests use a fake.
@MainActor
protocol EntitlementSource: AnyObject {
    /// Product IDs owned right now: verified transactions only, without a revocation date, Family Sharing included.
    func ownedProductIDs() async -> Set<String>
    /// Yields once per incoming transaction (purchase on another device, refund, Ask to Buy approval).
    func transactionUpdates() -> AsyncStream<Void>
    /// Localised price, e.g. "$9.99", or nil when the product can't be loaded (offline, not configured).
    func displayPrice(productID: String) async -> String?
    func purchase(productID: String) async throws -> PurchaseOutcome
    /// `AppStore.sync()`. May ask the person to sign in.
    func restore() async throws
}

/// Owns the one-time unlock. Never caches the entitlement itself: StoreKit keeps verified transactions on
/// the device and answers offline, so there is nothing for a person to edit.
@MainActor
final class EntitlementStore: ObservableObject {
    static let unlockProductID = "com.apexmapper.ios.unlock"
    static let shared = EntitlementStore(source: StoreKitEntitlementSource())

    enum PurchaseState: Equatable {
        case idle
        case purchasing
        case awaitingApproval
        case failed(String)
    }

    @Published private(set) var entitlement: Entitlement = .pending
    @Published private(set) var displayPrice: String?
    @Published private(set) var purchaseState: PurchaseState = .idle

    let source: EntitlementSource
    let resolveTimeout: TimeInterval

    init(source: EntitlementSource, resolveTimeout: TimeInterval = 3) {
        self.source = source
        self.resolveTimeout = resolveTimeout
    }

    /// Loads the price and current entitlement, then listens for transactions for the life of the app.
    /// Falls back to `.free` if StoreKit hasn't answered within `resolveTimeout`.
    func start() {
        // Task 5 implements.
    }

    /// Re-reads owned products and sets `entitlement` to `.unlocked` or `.free`.
    func refresh() async {
        // Task 5 implements.
    }

    func purchase() async {
        // Task 5 implements.
    }

    func restore() async {
        // Task 5 implements.
    }
}

/// StoreKit 2 implementation of `EntitlementSource`.
@MainActor
final class StoreKitEntitlementSource: EntitlementSource {
    func ownedProductIDs() async -> Set<String> { [] }
    func transactionUpdates() -> AsyncStream<Void> { AsyncStream { $0.finish() } }
    func displayPrice(productID: String) async -> String? { nil }
    func purchase(productID: String) async throws -> PurchaseOutcome { .cancelled }
    func restore() async throws {}
}
