import Foundation
import StoreKit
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
    static let shared = EntitlementStore(source: StoreKitEntitlementSource(), launchHints: .standard)
    /// UserDefaults key for "the last answer was unlocked". Only ever lengthens the wait before falling back
    /// to free, so a paying user on a slow launch never sees the watermark. It never grants anything.
    static let lastKnownUnlockedKey = "apex.paywall.lastKnownUnlocked"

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
    /// How long to wait instead when the last launch was unlocked.
    let unlockedResolveTimeout: TimeInterval
    /// Where the launch hint lives. Nil in tests.
    let launchHints: UserDefaults?

    init(
        source: EntitlementSource,
        resolveTimeout: TimeInterval = 3,
        unlockedResolveTimeout: TimeInterval = 30,
        launchHints: UserDefaults? = nil
    ) {
        self.source = source
        self.resolveTimeout = resolveTimeout
        self.unlockedResolveTimeout = unlockedResolveTimeout
        self.launchHints = launchHints
    }

    /// The wait before an unanswered launch falls back to `.free`.
    var effectiveResolveTimeout: TimeInterval {
        launchHints?.bool(forKey: Self.lastKnownUnlockedKey) == true
            ? max(resolveTimeout, unlockedResolveTimeout)
            : resolveTimeout
    }

    private var started = false
    private var refreshGeneration = 0

    /// Loads the price and current entitlement, then listens for transactions for the life of the app.
    /// Falls back to `.free` if StoreKit hasn't answered within `resolveTimeout`.
    func start() {
        guard !started else { return }
        started = true

        let updates = source.transactionUpdates()
        Task { [weak self] in
            for await _ in updates {
                await self?.refresh()
            }
        }
        Task { [weak self] in await self?.refresh() }
        Task { [weak self] in await self?.loadPrice() }
        Task { [weak self, timeout = effectiveResolveTimeout] in
            try? await Task.sleep(nanoseconds: UInt64(max(0, timeout) * 1_000_000_000))
            guard let self, self.entitlement == .pending else { return }
            self.entitlement = .free
        }
    }

    /// Re-reads owned products and sets `entitlement` to `.unlocked` or `.free`.
    func refresh() async {
        refreshGeneration += 1
        let generation = refreshGeneration
        let owned = await source.ownedProductIDs()
        // A newer refresh has started; let it decide.
        guard generation == refreshGeneration else { return }
        entitlement = owned.contains(Self.unlockProductID) ? .unlocked : .free
        launchHints?.set(entitlement == .unlocked, forKey: Self.lastKnownUnlockedKey)
        if entitlement == .unlocked, purchaseState == .awaitingApproval {
            purchaseState = .idle
        }
    }

    func purchase() async {
        guard purchaseState != .purchasing else { return }
        purchaseState = .purchasing
        do {
            switch try await source.purchase(productID: Self.unlockProductID) {
            case .purchased:
                await refresh()
                purchaseState = .idle
            case .pending:
                purchaseState = .awaitingApproval
            case .cancelled:
                purchaseState = .idle
            }
        } catch {
            purchaseState = .failed(error.localizedDescription)
        }
    }

    func restore() async {
        do {
            try await source.restore()
            if case .failed = purchaseState { purchaseState = .idle }
        } catch {
            purchaseState = .failed(error.localizedDescription)
        }
        await refresh()
    }

    /// Clears a waiting or failed message when the sheet closes. A declined Ask to Buy sends no transaction,
    /// so nothing else would clear it. An approval that arrives later still unlocks through the updates stream.
    func sheetDidClose() {
        switch purchaseState {
        case .awaitingApproval, .failed: purchaseState = .idle
        case .idle, .purchasing: break
        }
    }

    private func loadPrice() async {
        if let price = await source.displayPrice(productID: Self.unlockProductID) {
            displayPrice = price
        }
    }
}

enum EntitlementSourceError: LocalizedError {
    case productUnavailable
    case unverified

    var errorDescription: String? {
        switch self {
        case .productUnavailable: "The unlock isn't available right now. Try again later."
        case .unverified: "The App Store couldn't verify this purchase."
        }
    }
}

/// StoreKit 2 implementation of `EntitlementSource`.
@MainActor
final class StoreKitEntitlementSource: EntitlementSource {
    func ownedProductIDs() async -> Set<String> {
        var owned: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                owned.insert(transaction.productID)
            }
        }
        return owned
    }

    func transactionUpdates() -> AsyncStream<Void> {
        AsyncStream { continuation in
            let task = Task {
                for await result in Transaction.updates {
                    if case .verified(let transaction) = result {
                        await transaction.finish()
                    }
                    continuation.yield()
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func displayPrice(productID: String) async -> String? {
        try? await Product.products(for: [productID]).first?.displayPrice
    }

    func purchase(productID: String) async throws -> PurchaseOutcome {
        guard let product = try await Product.products(for: [productID]).first else {
            throw EntitlementSourceError.productUnavailable
        }
        switch try await product.purchase() {
        case .success(.verified(let transaction)):
            await transaction.finish()
            return .purchased
        case .success(.unverified):
            throw EntitlementSourceError.unverified
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    func restore() async throws {
        do {
            try await AppStore.sync()
        } catch StoreKitError.userCancelled {
            return
        }
    }
}
