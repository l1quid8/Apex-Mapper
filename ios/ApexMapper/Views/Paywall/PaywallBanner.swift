import SwiftUI
import ApexCore

/// Small pill under the top bar for free installs: the watermark is on, or under a minute of free
/// projection is left. Never shown while the entitlement is `pending`, and never blocks the show.
struct PaywallBanner: View {
    @ObservedObject var store: ProjectStore
    /// The countdown changes every second, so it's read from the meter rather than the whole store.
    @ObservedObject private var meter: OutputMeter

    init(store: ProjectStore) {
        self.store = store
        self.meter = store.outputMeter
    }

    enum Kind: Equatable {
        case locked(until: Date)
        case overCap
        case lastMinute(remaining: TimeInterval)
    }

    /// What the banner shows for this state, or nil when it stays hidden.
    static func kind(entitlement: Entitlement, meterStatus: MeterStatus, isProjectOverCap: Bool, isOutputLive: Bool) -> Kind? {
        guard entitlement == .free else { return nil }
        switch meterStatus {
        case .locked(_, let until):
            return .locked(until: until)
        case .allowance(let remaining):
            if isProjectOverCap { return .overCap }
            if isOutputLive && remaining < 60 { return .lastMinute(remaining: remaining) }
            return nil
        }
    }

    /// "M:SS", rounding up so the banner never shows 0:00 while time is left.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private var kind: Kind? {
        Self.kind(
            entitlement: store.entitlement,
            meterStatus: meter.status,
            isProjectOverCap: store.isProjectOverCap,
            isOutputLive: store.isOutputLive
        )
    }

    var body: some View {
        if let kind {
            Button {
                store.paywallReason = reason(for: kind)
            } label: {
                Self.pill(kind)
                    .frame(minHeight: ApexTheme.minTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ApexPressStyle())
            .transition(.opacity)
        }
    }

    private func reason(for kind: Kind) -> PaywallReason {
        switch kind {
        case .locked: return .outputLocked
        case .overCap: return .overCapProject
        case .lastMinute: return .manual
        }
    }

    static func pill(_ kind: Kind) -> some View {
        HStack(spacing: 6) {
            Image(systemName: kind == .overCap || isLocked(kind) ? "seal.fill" : "timer")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            label(kind)
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, ApexTheme.Space.m)
        .frame(height: 30)
        .background(ApexTheme.Palette.panel.opacity(0.94), in: Capsule())
        .overlay(Capsule().stroke(ApexTheme.Palette.hairline, lineWidth: 1))
    }

    private static func isLocked(_ kind: Kind) -> Bool {
        if case .locked = kind { return true }
        return false
    }

    private static func label(_ kind: Kind) -> Text {
        let unlock = Text("Unlock").foregroundColor(ApexTheme.Palette.accentOnSurface).fontWeight(.semibold)
        switch kind {
        case .locked(let until):
            return Text("Watermark on until \(Text(until, style: .time)) · \(unlock)")
        case .overCap:
            return Text("Watermark on: more than \(FreeTier.shapeCap) shapes · \(unlock)")
        case .lastMinute(let remaining):
            return Text("\(Self.clock(remaining)) of free projection left")
        }
    }
}

#if DEBUG
@MainActor
private func previewBanner(_ configure: (ProjectStore) -> Void) -> some View {
    let store = ProjectStore()
    store.entitlement = .free
    configure(store)
    return ZStack(alignment: .top) {
        ApexTheme.Palette.base.ignoresSafeArea()
        PaywallBanner(store: store).padding(.top, 54)
    }
}

#Preview("Locked") {
    previewBanner { $0.outputMeter.debugSetUsed(FreeTier.outputAllowance) }
}
#Preview("Over cap") {
    previewBanner { store in
        while store.document.mapping.warpViews.count <= FreeTier.shapeCap {
            let extra = store.document.mapping.warpViews[0]
            store.document.mapping.warpViews.append(extra)
        }
    }
}
#Preview("Last minute") {
    PaywallBanner.pill(.lastMinute(remaining: 42))
        .padding()
        .background(ApexTheme.Palette.base)
}
#Preview("Pending shows nothing") {
    previewBanner { store in
        store.entitlement = .pending
        store.outputMeter.debugSetUsed(FreeTier.outputAllowance)
    }
}
#endif
