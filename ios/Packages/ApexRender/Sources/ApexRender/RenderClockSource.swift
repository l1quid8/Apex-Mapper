import Foundation
import QuartzCore

/// Thread-safe shared render clock synchronizing procedural shaders and FX time across
/// both the phone editor preview and the external display projector renderer.
public final class SharedRenderClock: @unchecked Sendable {
    private let lock = NSLock()
    private var _isTimelineMode: Bool = false
    private var _isPlaying: Bool = true
    private var _epochHostTime: CFTimeInterval
    private var _baseMediaSeconds: Double = 0
    private var _anchorHostTime: CFTimeInterval
    private var _remainingClipSeconds: Double? = nil

    public init(epochHostTime: CFTimeInterval = CACurrentMediaTime()) {
        let safeEpoch = epochHostTime.isFinite ? epochHostTime : 0
        self._epochHostTime = safeEpoch
        self._anchorHostTime = safeEpoch
    }

    public var isTimelineMode: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _isTimelineMode
    }

    public var isPlaying: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _isPlaying
    }

    public var anchorHostTime: CFTimeInterval {
        lock.lock()
        defer { lock.unlock() }
        return _anchorHostTime
    }

    /// Switches back to continuous live free-running time (shared epoch across all screens).
    public func setLiveMode(resetEpoch: Bool = false, hostTime: CFTimeInterval = CACurrentMediaTime()) {
        lock.lock()
        defer { lock.unlock() }
        _isTimelineMode = false
        _isPlaying = true
        _remainingClipSeconds = nil
        if resetEpoch {
            let safeHost = hostTime.isFinite ? hostTime : 0
            _epochHostTime = safeHost
            _anchorHostTime = safeHost
        }
    }

    /// Locks procedural/FX time to a timeline clip's local media offset.
    /// When `isPlaying == false`, `elapsedSeconds(at:)` freezes deterministically at `mediaSeconds`.
    /// When `isPlaying == true`, smoothly advances from `mediaSeconds` using `hostTime - anchorHostTime`,
    /// clamped by `remainingClipSeconds` if supplied.
    public func syncTimeline(
        mediaSeconds: Double,
        isPlaying: Bool,
        remainingClipSeconds: Double? = nil,
        hostTime: CFTimeInterval = CACurrentMediaTime()
    ) {
        lock.lock()
        defer { lock.unlock() }
        _isTimelineMode = true
        _isPlaying = isPlaying
        _baseMediaSeconds = (mediaSeconds.isFinite && mediaSeconds > 0) ? mediaSeconds : 0
        _anchorHostTime = hostTime.isFinite ? hostTime : 0
        if let remaining = remainingClipSeconds {
            if remaining.isFinite {
                _remainingClipSeconds = max(0, remaining)
            } else {
                _remainingClipSeconds = remaining == .infinity ? nil : 0
            }
        } else {
            _remainingClipSeconds = nil
        }
    }

    /// High-precision deterministic media/shader time in seconds at `hostTime`.
    public func mediaSeconds(at hostTime: CFTimeInterval = CACurrentMediaTime()) -> Double {
        lock.lock()
        defer { lock.unlock() }

        if !_isTimelineMode {
            guard hostTime.isFinite else { return 0 }
            let delta = hostTime - _epochHostTime
            guard delta.isFinite else { return 0 }
            return max(0.0, delta)
        }

        let base = max(0.0, _baseMediaSeconds)
        guard _isPlaying else {
            return base
        }

        let rawDelta: Double = hostTime.isFinite ? (hostTime - _anchorHostTime) : 0
        var delta = rawDelta.isFinite ? max(0.0, rawDelta) : 0.0
        if let remaining = _remainingClipSeconds {
            delta = min(delta, remaining)
        }
        let total = base + delta
        guard total.isFinite else { return 0 }
        return max(0.0, total)
    }

    /// Deterministic shader/FX time in seconds at `hostTime`.
    public func elapsedSeconds(at hostTime: CFTimeInterval = CACurrentMediaTime()) -> Float {
        Float(mediaSeconds(at: hostTime))
    }
}
