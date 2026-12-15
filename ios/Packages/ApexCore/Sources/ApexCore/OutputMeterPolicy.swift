import Foundation

/// One reading of the device clocks. The meter compares readings, never a single clock on its own.
public struct ClockSample: Equatable, Sendable {
    /// Wall clock. The person can change it.
    public var wall: Date
    /// Seconds since boot, counting sleep (`CLOCK_MONOTONIC_RAW`). Can't be changed, resets on reboot.
    public var uptime: TimeInterval
    /// `kern.bootsessionuuid`, or "" when the system won't say. Tells one boot from the next.
    public var bootID: String

    public init(wall: Date, uptime: TimeInterval, bootID: String) {
        self.wall = wall
        self.uptime = uptime
        self.bootID = bootID
    }
}

/// Everything the meter remembers. Stored in the Keychain on iOS (it survives deleting the app)
/// and in `localStorage` on web.
public struct OutputMeterState: Codable, Equatable, Sendable {
    public struct Lock: Codable, Equatable, Sendable {
        /// Wall clock when the lock started. Only trusted across a reboot.
        public var startedWall: Date
        /// `uptime` the lock counts from in `bootID`'s boot. Negative after re-anchoring a lock that began
        /// in an earlier boot.
        public var startedUptime: TimeInterval
        public var bootID: String

        public init(startedWall: Date, startedUptime: TimeInterval, bootID: String) {
            self.startedWall = startedWall
            self.startedUptime = startedUptime
            self.bootID = bootID
        }

        public init(at sample: ClockSample) {
            self.init(startedWall: sample.wall, startedUptime: sample.uptime, bootID: sample.bootID)
        }
    }

    public static let currentVersion = 1

    public var version: Int
    /// Projected seconds used in the current allowance, `0...FreeTier.outputAllowance`.
    public var usedSeconds: TimeInterval
    /// Set while the watermark is on.
    public var lock: Lock?
    /// Latest wall clock ever seen. A clock far behind it has been wound back.
    public var highWaterWall: Date
    /// Uptime and boot when `highWaterWall` was last seen. Inside that boot the mark moves forward with uptime,
    /// so holding the wall clock behind doesn't hold the mark back. Nil in states written before this field.
    public var highWaterUptime: TimeInterval?
    public var highWaterBootID: String?
    /// Times a lock restarted because the clock had been wound back. Diagnostic only.
    public var tamperEvents: Int

    public init(
        version: Int = OutputMeterState.currentVersion,
        usedSeconds: TimeInterval,
        lock: Lock?,
        highWaterWall: Date,
        tamperEvents: Int,
        highWaterUptime: TimeInterval? = nil,
        highWaterBootID: String? = nil
    ) {
        self.highWaterUptime = highWaterUptime
        self.highWaterBootID = highWaterBootID
        self.version = version
        self.usedSeconds = usedSeconds
        self.lock = lock
        self.highWaterWall = highWaterWall
        self.tamperEvents = tamperEvents
    }

    public static func fresh(at sample: ClockSample) -> OutputMeterState {
        OutputMeterState(
            usedSeconds: 0,
            lock: nil,
            highWaterWall: sample.wall,
            tamperEvents: 0,
            highWaterUptime: sample.uptime,
            highWaterBootID: sample.bootID
        )
    }

    /// The stored form: JSON with dates as seconds since 1970, shared with web's `localStorage` copy.
    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    /// Reads the stored form. Returns nil for unreadable data or a version this build doesn't know.
    public static func decoded(from data: Data) -> OutputMeterState? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        guard let state = try? decoder.decode(OutputMeterState.self, from: data),
              state.version == currentVersion else {
            return nil
        }
        return state
    }
}

/// What the person sees: time left to project cleanly, or time left on the watermark.
public enum MeterStatus: Equatable, Sendable {
    case allowance(remaining: TimeInterval)
    /// `until` is a wall-clock estimate for display only.
    case locked(remaining: TimeInterval, until: Date)

    public var isLocked: Bool {
        if case .locked = self { return true }
        return false
    }
}

/// The meter's rules as pure functions over (state, clock reading). Nothing here reads a clock or storage.
///
/// - Usage is counted by the caller from monotonic time, so changing the wall clock never adds or removes usage.
/// - A lock is timed by uptime inside one boot, so changing the wall clock without rebooting does nothing.
/// - Across a reboot only the wall clock is left. A wall clock behind the high-water mark restarts the lock;
///   one that moved forward is believed. That last case is the one hole an offline app can't close.
public enum OutputMeterPolicy {
    /// Brings a stored state up to date at `sample`: ends a finished lock, moves a lock into this boot,
    /// restarts a lock if the clock was wound back, starts a lock for a used-up allowance, and raises the
    /// high-water mark. Call it on launch, on returning to the foreground and before every charge.
    public static func reconcile(_ state: OutputMeterState, at sample: ClockSample) -> OutputMeterState {
        var next = sanitized(state)
        let floor = wallFloor(next, at: sample)
        let woundBack = sample.wall < floor.addingTimeInterval(-FreeTier.rollbackTolerance)

        if let lock = next.lock {
            if isSameBoot(lock, sample) {
                if max(0, sample.uptime - lock.startedUptime) >= FreeTier.lockDuration {
                    next.lock = nil
                    next.usedSeconds = 0
                }
            } else if woundBack {
                next.tamperEvents += 1
                next.lock = startLock(floor: floor, at: sample)
            } else {
                let elapsed = max(0, sample.wall.timeIntervalSince(lock.startedWall))
                if elapsed >= FreeTier.lockDuration {
                    next.lock = nil
                    next.usedSeconds = 0
                } else {
                    // Re-anchor to this boot so a clock change from here on makes no difference.
                    next.lock = OutputMeterState.Lock(
                        startedWall: lock.startedWall,
                        startedUptime: sample.uptime - elapsed,
                        bootID: sample.bootID
                    )
                }
            }
        } else if next.usedSeconds >= FreeTier.outputAllowance {
            // A pre-charged allowance from a session that was killed before it could start the lock.
            next.lock = startLock(floor: floor, at: sample)
        }

        next.highWaterWall = max(sample.wall, floor)
        next.highWaterUptime = sample.uptime
        next.highWaterBootID = sample.bootID
        return next
    }

    /// Adds `seconds` of projected content. Starts the lock the moment the allowance is used up.
    /// Does nothing while locked. Reconcile first.
    public static func charge(_ state: OutputMeterState, seconds: TimeInterval, at sample: ClockSample) -> OutputMeterState {
        var next = state
        guard next.lock == nil, seconds.isFinite, seconds > 0 else { return next }
        next.usedSeconds = min(FreeTier.outputAllowance, next.usedSeconds + seconds)
        if next.usedSeconds >= FreeTier.outputAllowance {
            next.lock = startLock(floor: wallFloor(next, at: sample), at: sample)
        }
        return next
    }

    /// A new lock. Its wall time is never before the wall floor, so a clock wound back when the lock starts,
    /// or held back for a while before it, can't count as time served after the next reboot.
    static func startLock(floor: Date, at sample: ClockSample) -> OutputMeterState.Lock {
        OutputMeterState.Lock(
            startedWall: max(sample.wall, floor),
            startedUptime: sample.uptime,
            bootID: sample.bootID
        )
    }

    /// The latest wall time the meter can vouch for: the high-water mark, carried forward by uptime when it
    /// was recorded in this boot. Across a reboot only the mark itself is known.
    static func wallFloor(_ state: OutputMeterState, at sample: ClockSample) -> Date {
        guard let anchorUptime = state.highWaterUptime, let anchorBoot = state.highWaterBootID else {
            return state.highWaterWall
        }
        let sameBoot = !anchorBoot.isEmpty && !sample.bootID.isEmpty
            ? anchorBoot == sample.bootID
            : sample.uptime >= anchorUptime
        guard sameBoot, sample.uptime >= anchorUptime else { return state.highWaterWall }
        return state.highWaterWall.addingTimeInterval(sample.uptime - anchorUptime)
    }

    /// The status at `sample`, after reconciling.
    public static func status(_ state: OutputMeterState, at sample: ClockSample) -> MeterStatus {
        let current = reconcile(state, at: sample)
        guard let lock = current.lock else {
            return .allowance(remaining: max(0, FreeTier.outputAllowance - current.usedSeconds))
        }
        let elapsed = max(0, sample.uptime - lock.startedUptime)
        let remaining = max(0, FreeTier.lockDuration - elapsed)
        return .locked(remaining: remaining, until: sample.wall.addingTimeInterval(remaining))
    }

    static func isSameBoot(_ lock: OutputMeterState.Lock, _ sample: ClockSample) -> Bool {
        if !lock.bootID.isEmpty, !sample.bootID.isEmpty {
            return lock.bootID == sample.bootID
        }
        // Without boot IDs, uptime going backwards is the only sign of a reboot.
        return sample.uptime >= lock.startedUptime
    }

    /// Repairs values no correct build writes. Fails closed: an unreadable usage counts as used up.
    static func sanitized(_ state: OutputMeterState) -> OutputMeterState {
        var next = state
        if !next.usedSeconds.isFinite {
            next.usedSeconds = FreeTier.outputAllowance
        }
        next.usedSeconds = min(max(next.usedSeconds, 0), FreeTier.outputAllowance)
        next.tamperEvents = max(next.tamperEvents, 0)
        return next
    }
}

/// What a read of the stored meter found.
public enum MeterLoadResult: Equatable, Sendable {
    case found(OutputMeterState)
    /// Nothing stored yet: a first launch.
    case empty
    /// Storage couldn't be read right now (for example before the first unlock after a reboot). The meter
    /// must not overwrite what's there until a later read succeeds.
    case unavailable
}

/// Where the meter keeps its state. iOS uses the Keychain; tests use `InMemoryMeterPersistence`.
public protocol OutputMeterPersistence: AnyObject {
    func load() -> OutputMeterState?
    func save(_ state: OutputMeterState)
    /// Tells "nothing stored" apart from "couldn't read". Defaults to `load()`, which can't fail.
    func loadResult() -> MeterLoadResult
}

extension OutputMeterPersistence {
    public func loadResult() -> MeterLoadResult {
        load().map(MeterLoadResult.found) ?? .empty
    }
}

/// Where the meter reads the time. iOS uses the system clocks; tests use `ManualClock`.
public protocol ClockSource: AnyObject {
    func now() -> ClockSample
}

public final class InMemoryMeterPersistence: OutputMeterPersistence {
    public var stored: OutputMeterState?
    public private(set) var saveCount = 0
    /// Tests set this to make reads fail, as the Keychain does before the first unlock.
    public var isUnavailable = false

    public func loadResult() -> MeterLoadResult {
        if isUnavailable { return .unavailable }
        return stored.map(MeterLoadResult.found) ?? .empty
    }

    public init(stored: OutputMeterState? = nil) {
        self.stored = stored
    }

    public func load() -> OutputMeterState? { stored }

    public func save(_ state: OutputMeterState) {
        stored = state
        saveCount += 1
    }
}

/// A clock tests move by hand.
public final class ManualClock: ClockSource {
    public var sample: ClockSample

    public init(sample: ClockSample = ClockSample(wall: Date(timeIntervalSince1970: 1_800_000_000), uptime: 1_000, bootID: "boot-a")) {
        self.sample = sample
    }

    public func now() -> ClockSample { sample }

    /// Real time passes: both clocks move.
    public func advance(by seconds: TimeInterval) {
        sample.wall.addTimeInterval(seconds)
        sample.uptime += seconds
    }

    /// The person changes the wall clock. Uptime doesn't move.
    public func setWall(by delta: TimeInterval) {
        sample.wall.addTimeInterval(delta)
    }

    /// The device restarts after `offFor` seconds (real time) with a fresh boot ID.
    public func reboot(bootID: String, offFor: TimeInterval = 60, uptimeAfterBoot: TimeInterval = 30) {
        sample.wall.addTimeInterval(offFor + uptimeAfterBoot)
        sample.uptime = uptimeAfterBoot
        sample.bootID = bootID
    }
}
