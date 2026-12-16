import Foundation

/// Per-segment bend for automation curves, shared with the web app.
/// A bend in `[-1, 1]` makes the segment reach `0.5 + midRange * bend` of its rise at half-time.
public enum CurveBend {
    /// How far a full bend moves the half-time value away from the straight line's 0.5.
    public static let midRange = 0.45

    /// Non-finite bends and bends under 1e-6 become 0, as on web, so both write the same files;
    /// others are clamped to `-1...1`.
    public static func clamped(_ bend: Double) -> Double {
        guard bend.isFinite, abs(bend) >= 1e-6 else { return 0 }
        return min(max(bend, -1), 1)
    }

    /// Fraction of the segment's rise covered at segment fraction `f` (clamped to `0...1`).
    /// Positive bends rise early, negative bends late; 0 returns `f`.
    public static func shape(_ f: Double, bend: Double) -> Double {
        let x = f.isFinite ? min(max(f, 0), 1) : 0
        let c = clamped(bend)
        guard abs(c) >= 1e-6 else { return x }
        let p = log2(1 / (0.5 - midRange * abs(c)))
        return c > 0 ? 1 - pow(1 - x, p) : pow(x, p)
    }

    /// Bend whose half-time value is the fraction `m` of the segment's rise.
    public static func bend(forMidFraction m: Double) -> Double {
        guard m.isFinite else { return 0 }
        return clamped((m - 0.5) / midRange)
    }

    /// Bend that makes a segment from value `a` to `b` pass through `mid` at half-time. 0 for flat segments.
    public static func bend(from a: Double, to b: Double, through mid: Double) -> Double {
        let rise = b - a
        guard rise.isFinite, abs(rise) >= 1e-6 else { return 0 }
        return bend(forMidFraction: (mid - a) / rise)
    }
}

public extension ClipParamLane {
    /// Sets the bend of the segment starting at `keyframeID` (no-op for the last keyframe or unknown id).
    mutating func setBend(_ bend: Double, forSegmentStartingAt keyframeID: String) {
        let sorted = keyframes.sorted { $0.time < $1.time }
        guard let pos = sorted.firstIndex(where: { $0.id == keyframeID }),
              pos < sorted.count - 1,
              let idx = keyframes.firstIndex(where: { $0.id == keyframeID }) else { return }
        keyframes[idx].bend = CurveBend.clamped(bend)
    }

    /// Inserts a keyframe at `time` on the curve. With `value == nil` the point lands on the curve and both halves are refit;
    /// with an explicit value the point goes there and the neighbouring bends are kept as they are (previous keyframe keeps its bend, new keyframe gets 0). Returns the new keyframe's id.
    @discardableResult
    mutating func insertKeyframe(time: Double, value: Double?) -> String {
        let t = SlotAdjustParams.clamp(time, 0.0...1.0)
        var sorted = keyframes.sorted { $0.time < $1.time }
        let idx = sorted.firstIndex(where: { $0.time > t }) ?? sorted.count
        var point = ParamKeyframe(time: t, value: value ?? evaluate(at: t))

        if value == nil, idx > 0, idx < sorted.count, sorted[idx - 1].bend != 0 {
            let a = sorted[idx - 1]
            let b = sorted[idx]
            let leftMid = evaluate(at: (a.time + t) / 2)
            let rightMid = evaluate(at: (t + b.time) / 2)
            sorted[idx - 1].bend = CurveBend.bend(from: a.value, to: point.value, through: leftMid)
            point.bend = CurveBend.bend(from: point.value, to: b.value, through: rightMid)
        }
        sorted.insert(point, at: idx)
        keyframes = sorted
        return point.id
    }

    /// `count` points (>= 2) sampling the curve between sorted keyframes `index` and `index+1`, as (time, value), inclusive of both ends. Empty if out of range.
    func sampledSegment(at index: Int, count: Int) -> [(time: Double, value: Double)] {
        let sorted = keyframes.sorted { $0.time < $1.time }
        guard index >= 0, index + 1 < sorted.count else { return [] }
        let a = sorted[index]
        let b = sorted[index + 1]
        let n = max(count, 2)
        return (0..<n).map { k in
            let f = Double(k) / Double(n - 1)
            return (
                time: a.time + (b.time - a.time) * f,
                value: a.value + (b.value - a.value) * CurveBend.shape(f, bend: a.bend)
            )
        }
    }

    /// Cuts the lane at clip fraction `ratio` (exclusive `0...1`) into lanes for the left and right clips,
    /// mirroring web `split`: each side gets a boundary point on the curve and bent segments are refit.
    /// The right lane and its keyframes get new ids. Returns nil when `ratio` is not strictly inside the clip.
    func splitting(at ratio: Double) -> (left: ClipParamLane, right: ClipParamLane)? {
        guard ratio.isFinite, ratio > 1e-6, ratio < 1 - 1e-6 else { return nil }
        var cut = self
        let boundaryID = cut.insertKeyframe(time: ratio, value: nil)
        let sorted = cut.keyframes
        guard let boundary = sorted.first(where: { $0.id == boundaryID }) else { return nil }

        var left = self
        left.keyframes = sorted.filter { $0.time < ratio }.map { k in
            var k = k
            k.time = k.time / ratio
            return k
        } + [ParamKeyframe(time: 1, value: boundary.value)]

        var right = self
        right.id = UUID().uuidString
        var start = ParamKeyframe(time: 0, value: boundary.value)
        start.bend = boundary.bend
        right.keyframes = [start] + sorted.filter { $0.time > ratio }.map { k in
            var k = k
            k.id = UUID().uuidString
            k.time = (k.time - ratio) / (1 - ratio)
            return k
        }
        return (left, right)
    }
}
