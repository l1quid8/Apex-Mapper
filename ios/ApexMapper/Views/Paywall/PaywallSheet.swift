import SwiftUI
import ApexCore

/// The one-time unlock sheet. Shown from `RootEditorView` while `store.paywallReason` is set,
/// and closes itself as soon as the unlock arrives. Rules: `docs/paywall.md`.
struct PaywallSheet: View {
    @ObservedObject var store: ProjectStore
    @ObservedObject var entitlements: EntitlementStore

    var body: some View {
        PaywallSheetContent(
            reason: store.paywallReason ?? .manual,
            shapeCount: store.document.mapping.warpViews.count,
            lockedUntil: lockedUntil,
            displayPrice: entitlements.displayPrice,
            purchaseState: entitlements.purchaseState,
            onUnlock: { Task { await entitlements.purchase() } },
            onRestore: { Task { await entitlements.restore() } },
            onNotNow: { store.paywallReason = nil }
        )
        .onAppear { closeIfUnlocked() }
        .onDisappear { entitlements.sheetDidClose() }
        .onChange(of: store.entitlement) { _, _ in closeIfUnlocked() }
        .onChange(of: entitlements.entitlement) { _, _ in closeIfUnlocked() }
    }

    private var lockedUntil: Date? {
        if case .locked(_, let until) = store.meterStatus { return until }
        return nil
    }

    private func closeIfUnlocked() {
        if store.entitlement == .unlocked || entitlements.entitlement == .unlocked {
            store.paywallReason = nil
        }
    }
}

/// The sheet's layout over plain values, so previews can show every reason and purchase state.
struct PaywallSheetContent: View {
    let reason: PaywallReason
    let shapeCount: Int
    let lockedUntil: Date?
    let displayPrice: String?
    let purchaseState: EntitlementStore.PurchaseState
    let onUnlock: () -> Void
    let onRestore: () -> Void
    let onNotNow: () -> Void

    static let bullets = [
        "Unlimited shapes in every project",
        "No watermark and no time limit",
        "One-time purchase, no subscription",
        "Shared with your family",
    ]

    private var isPurchasing: Bool { purchaseState == .purchasing }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ApexTheme.Space.xl) {
                VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
                    BrandMark(size: 44)
                    Text("Unlock Apex Mapper")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                    reasonText
                        .font(.system(size: 15))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
                    ForEach(Self.bullets, id: \.self) { line in
                        HStack(alignment: .firstTextBaseline, spacing: ApexTheme.Space.s + 2) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(ApexTheme.Palette.accentOnSurface)
                            Text(line)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(ApexTheme.Palette.textPrimary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .apexPanel()

                VStack(spacing: ApexTheme.Space.s) {
                    unlockButton
                    HStack(spacing: ApexTheme.Space.s) {
                        ApexButton("Restore Purchase", style: .quiet, isEnabled: !isPurchasing, action: onRestore)
                            .frame(maxWidth: .infinity)
                        ApexButton("Not Now", style: .quiet, action: onNotNow)
                            .frame(maxWidth: .infinity)
                    }
                    stateMessage
                }
            }
            .padding(ApexTheme.Space.xl)
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(ApexTheme.colorScheme)
    }

    @ViewBuilder
    private var reasonText: some View {
        let cap = FreeTier.shapeCap
        switch reason {
        case .shapeCap:
            Text("Free projects hold up to \(cap) shapes. Unlock to add as many as your wall needs.")
        case .overCapProject:
            Text("This project has \(shapeCount) shapes. Free projects with more than \(cap) shapes show the Apex Mapper mark on the projector.")
        case .outputLocked:
            let minutes = Int(FreeTier.outputAllowance / 60)
            if let lockedUntil {
                Text("Your \(minutes) free minutes of projection are used. The Apex Mapper mark stays on the projector until \(Text(lockedUntil, style: .time)).")
            } else {
                Text("Your \(minutes) free minutes of projection are used.")
            }
        case .manual:
            Text("One purchase, yours for good.")
        }
    }

    private var unlockButton: some View {
        Button(action: onUnlock) {
            ZStack {
                if isPurchasing {
                    ProgressView().tint(ApexTheme.Palette.onAction)
                } else {
                    Text(displayPrice.map { "Unlock for \($0)" } ?? "Unlock")
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(ApexTheme.Palette.onAction)
            .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(isPurchasing)
    }

    @ViewBuilder
    private var stateMessage: some View {
        switch purchaseState {
        case .awaitingApproval:
            Text("Waiting for approval. Apex Mapper unlocks as soon as it's approved.")
                .font(.system(size: 13))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, ApexTheme.Space.xs)
        case .failed(let message):
            Text(message)
                .font(.system(size: 13))
                .foregroundStyle(ApexTheme.Palette.destructive)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, ApexTheme.Space.xs)
        case .idle, .purchasing:
            EmptyView()
        }
    }
}

#if DEBUG
private func previewSheet(
    _ reason: PaywallReason,
    price: String? = "$9.99",
    state: EntitlementStore.PurchaseState = .idle
) -> some View {
    PaywallSheetContent(
        reason: reason,
        shapeCount: 7,
        lockedUntil: Date().addingTimeInterval(FreeTier.lockDuration),
        displayPrice: price,
        purchaseState: state,
        onUnlock: {}, onRestore: {}, onNotNow: {}
    )
}

#Preview("Shape cap") { previewSheet(.shapeCap) }
#Preview("Over-cap project") { previewSheet(.overCapProject) }
#Preview("Output locked") { previewSheet(.outputLocked) }
#Preview("Manual, no price") { previewSheet(.manual, price: nil) }
#Preview("Purchasing") { previewSheet(.manual, state: .purchasing) }
#Preview("Awaiting approval") { previewSheet(.shapeCap, state: .awaitingApproval) }
#Preview("Failed") { previewSheet(.outputLocked, state: .failed("The App Store couldn't complete the purchase.")) }
#Preview("Live sheet, stub store") { @MainActor in
    let store = ProjectStore()
    store.entitlement = .free
    store.paywallReason = .shapeCap
    return PaywallSheet(store: store, entitlements: EntitlementStore(source: StoreKitEntitlementSource()))
}
#endif
