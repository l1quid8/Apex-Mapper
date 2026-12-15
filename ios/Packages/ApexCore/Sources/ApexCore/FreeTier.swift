import Foundation

/// Free-tier limits. The unlock price lives in App Store Connect, so these are the only paywall numbers in code.
/// `docs/paywall.md` explains each rule and the bypass it closes.
public enum FreeTier {
    /// Shapes (`mapping.warpViews`, hidden ones included) a free project may hold.
    public static let shapeCap = 4
    /// Seconds of projected content a free device gets before the watermark lock starts.
    public static let outputAllowance: TimeInterval = 600
    /// Seconds the watermark stays on once the allowance is used up.
    public static let lockDuration: TimeInterval = 86_400
    /// A wall clock this far behind the highest one ever seen counts as being wound back.
    public static let rollbackTolerance: TimeInterval = 300
    /// Seconds of usage written ahead of time, so force-quitting can only lose free time, never gain it.
    public static let precharge: TimeInterval = 5
}

/// What the person has paid for. `pending` lasts from launch until StoreKit answers (at most a few seconds).
public enum Entitlement: String, Equatable, Hashable, Sendable {
    case pending
    case free
    case unlocked
}

/// Why the paywall sheet is showing.
public enum PaywallReason: String, Identifiable, Equatable, Hashable, Sendable {
    /// Tried to add a shape past the free cap.
    case shapeCap
    /// Opened or imported a project that already has more shapes than the free cap.
    case overCapProject
    /// The free projection allowance ran out, so the watermark is on.
    case outputLocked
    /// Opened from Settings.
    case manual

    public var id: String { rawValue }
}

/// The single shape-count rule every create path asks.
public enum ShapeGate {
    /// True when adding `adding` shapes to a project holding `existing` keeps it within the free cap,
    /// or when the person has unlocked. `pending` is treated as free.
    public static func allows(adding: Int, existing: Int, entitlement: Entitlement) -> Bool {
        if entitlement == .unlocked { return true }
        guard adding > 0 else { return true }
        return existing + adding <= FreeTier.shapeCap
    }

    /// True when a free project holds more shapes than the cap. Such a project still opens, edits and plays,
    /// but its projector output carries the watermark from the first frame.
    public static func isOverCap(shapeCount: Int, entitlement: Entitlement) -> Bool {
        entitlement == .free && shapeCount > FreeTier.shapeCap
    }
}
