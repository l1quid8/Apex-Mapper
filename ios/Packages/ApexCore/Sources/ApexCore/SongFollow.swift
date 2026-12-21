import Foundation

/// "Follow song": traces a parameter or effect curve from the song's loudness.
/// The result is ordinary keyframes, so it saves, edits, undoes and plays back exactly like a
/// hand-drawn curve and needs no audio analysis at playback time. Same steps and constants as
/// web `desk/timeline/songFollow.ts` and the peaks half of `desk/timeline/waveform.ts`.
public enum SongFollow {
    /// Seconds of audio averaged into each loudness reading.
    public static let window = 0.2
    /// Loudness readings per second of clip, before thinning.
    public static let rate = 12.0
    /// Largest value error a thinned-away reading may leave behind.
    public static let tolerance = 0.02
    /// Most keyframes one traced curve keeps; long clips thin harder.
    public static let maxKeys = 400

    /// Peaks per second of audio, capped so long tracks stay light.
    public static let peaksPerSecond = 160.0
    public static let maxPeaks = 32_768
    public static let minPeaks = 64

    /// Value range a traced curve spans: silence → `low`, the clip's loudest moment → `high`.
    public struct Range: Equatable, Sendable {
        public var low: Double
        public var high: Double
        public init(low: Double, high: Double) {
            self.low = low
            self.high = high
        }
    }

    /// One traced point: `time` is 0…1 across the clip, `value` the normalized lane value.
    public struct Point: Equatable, Sendable {
        public var time: Double
        public var value: Double
        public init(time: Double, value: Double) {
            self.time = time
            self.value = value
        }
    }

    // MARK: - Peaks

    /// How many peak bins to keep for a track of `durationSeconds`.
    public static func bins(forDuration durationSeconds: Double) -> Int {
        guard durationSeconds.isFinite, durationSeconds > 0 else { return minPeaks }
        let wanted = (durationSeconds * peaksPerSecond).rounded(.toNearestOrAwayFromZero)
        return Int(min(Double(maxPeaks), max(Double(minPeaks), wanted)))
    }

    /// The loudest absolute sample in each of `bins` equal slices of the track, across every
    /// channel, scaled so the loudest bin is 1 (a silent track stays all zeros).
    /// Non-finite samples count as silence.
    public static func peaks(channels: [[Float]], bins: Int) -> [Double] {
        let frames = channels.reduce(0) { max($0, $1.count) }
        var accumulator = PeakAccumulator(bins: bins, frames: frames)
        for channel in channels {
            channel.withUnsafeBufferPointer { accumulator.add($0, at: 0) }
        }
        return accumulator.peaks()
    }

    /// `peaks(channels:bins:)` fed a chunk at a time, so a long song can be read without holding
    /// every sample in memory. `frames` is the track's length; bins are the same slices
    /// `peaks(channels:bins:)` uses for that length, and chunks of any channel may come in any order.
    public struct PeakAccumulator: Sendable {
        public let bins: Int
        public let frames: Int
        private var raw: [Double]

        public init(bins: Int, frames: Int) {
            self.bins = max(0, bins)
            self.frames = max(0, frames)
            raw = [Double](repeating: 0, count: self.bins)
        }

        private func slice(_ bin: Int) -> (start: Int, end: Int) {
            let start = bin * frames / bins
            return (start, min(frames, max(start + 1, (bin + 1) * frames / bins)))
        }

        /// Folds in samples of one channel that start at frame `offset` of the track.
        public mutating func add(_ samples: UnsafeBufferPointer<Float>, at offset: Int) {
            guard bins > 0, frames > 0, offset >= 0, !samples.isEmpty else { return }
            let chunkEnd = min(frames, offset + samples.count)
            guard offset < chunkEnd else { return }
            // First bin whose slice ends after `offset` (slice ends never decrease).
            var lo = 0, hi = bins
            while lo < hi {
                let mid = (lo + hi) / 2
                if slice(mid).end > offset { hi = mid } else { lo = mid + 1 }
            }
            var bin = lo
            while bin < bins {
                let (start, end) = slice(bin)
                if start >= chunkEnd { break }
                let from = max(start, offset), to = min(end, chunkEnd)
                if from < to {
                    var peak = Float(0)
                    for i in from..<to {
                        let v = abs(samples[i - offset])
                        if v.isFinite, v > peak { peak = v }
                    }
                    if Double(peak) > raw[bin] { raw[bin] = Double(peak) }
                }
                bin += 1
            }
        }

        /// Peaks so far, scaled so the loudest bin is 1 (silence stays all zeros).
        public func peaks() -> [Double] {
            guard let loudest = raw.max(), loudest > 0 else { return raw }
            return raw.map { $0 / loudest }
        }
    }

    // MARK: - Loudness

    /// Average of the peak bins overlapping `window` seconds centred on `seconds`.
    /// Outside the track (before it or after it ends) the song is silent: 0.
    public static func loudness(
        peaks: [Double],
        trackSeconds: Double,
        at seconds: Double,
        window: Double = SongFollow.window
    ) -> Double {
        let n = peaks.count
        guard n > 0, trackSeconds > 0, trackSeconds.isFinite, seconds >= 0, seconds < trackSeconds else { return 0 }
        let bin = trackSeconds / Double(n)
        let half = (window.isNaN ? 0 : max(window, 0)) / 2
        let last = Double(n - 1)
        let from = clamp(((seconds - half) / bin).rounded(.down), 0, last)
        let to = clamp(((seconds + half) / bin).rounded(.up) - 1, from, last)
        var sum = 0.0
        for i in Int(from)...Int(to) {
            let p = peaks[i]
            sum += p.isFinite ? clamp(p) : 0
        }
        return sum / (to - from + 1)
    }

    /// Range for a lane: quiet sits at 0 (or at "stopped" for speed, whose middle is still) and
    /// loud reaches the curve's current highest value, so tracing again keeps the same range.
    /// A curve with nothing to scale reaches full. Pass `param: nil` for effect lanes.
    public static func range(values: [Double], param: TimelineParamKind?) -> Range {
        let low = param == .speed ? 0.5 : 0
        let top = values.filter(\.isFinite).max() ?? -.infinity
        return Range(low: low, high: top > low + 0.05 ? clamp(top) : 1)
    }

    /// Range for an existing lane: its keyframe values, and its parameter unless it drives an effect.
    public static func range(for lane: ClipParamLane) -> Range {
        range(values: lane.keyframes.map(\.value), param: lane.effect == nil ? lane.param : nil)
    }

    // MARK: - Thinning

    /// Drops points the straight line between their kept neighbours already follows to within
    /// `tolerance` (Ramer–Douglas–Peucker on value error). The first and last points are always kept.
    public static func thin(_ points: [Point], tolerance: Double) -> [Point] {
        guard points.count > 2 else { return points }
        var keep = [Bool](repeating: false, count: points.count)
        keep[0] = true
        keep[points.count - 1] = true
        var stack: [(Int, Int)] = [(0, points.count - 1)]
        while let (a, b) = stack.popLast() {
            let pa = points[a], pb = points[b]
            let rawSpan = pb.time - pa.time
            let span = (rawSpan == 0 || rawSpan.isNaN) ? 1 : rawSpan
            var worst = -1.0
            var at = -1
            for i in (a + 1)..<b {
                let p = points[i]
                let line = pa.value + (pb.value - pa.value) * (p.time - pa.time) / span
                let err = abs(p.value - line)
                if err > worst {
                    worst = err
                    at = i
                }
            }
            if at > 0, worst > tolerance {
                keep[at] = true
                stack.append((a, at))
                stack.append((at, b))
            }
        }
        return points.indices.filter { keep[$0] }.map { points[$0] }
    }

    // MARK: - Tracing

    /// Loudness readings across a clip, `rate` per second, ends included.
    private static func readings(peaks: [Double], trackSeconds: Double, clipStart: Double, clipSeconds: Double) -> [Double] {
        let count = max(2, Int((clipSeconds * rate).rounded(.up)) + 1)
        return (0..<count).map { j in
            loudness(peaks: peaks, trackSeconds: trackSeconds, at: clipStart + clipSeconds * Double(j) / Double(count - 1))
        }
    }

    private static func canRead(peaks: [Double], trackSeconds: Double, clipSeconds: Double) -> Bool {
        !peaks.isEmpty && trackSeconds > 0 && trackSeconds.isFinite && clipSeconds > 0 && clipSeconds.isFinite
    }

    /// The loudest reading over a clip; 0 for silence or nothing to read.
    public static func clipLoudness(peaks: [Double], trackSeconds: Double, clipStart: Double, clipSeconds: Double) -> Double {
        guard canRead(peaks: peaks, trackSeconds: trackSeconds, clipSeconds: clipSeconds) else { return 0 }
        return readings(peaks: peaks, trackSeconds: trackSeconds, clipStart: clipStart, clipSeconds: clipSeconds)
            .reduce(0) { $1 > $0 ? $1 : $0 }
    }

    /// Points (time 0…1 across the clip) tracing the song's loudness over the clip that starts
    /// `clipStart` seconds into the show and lasts `clipSeconds`. Loudness is scaled so `loudest`
    /// maps to `high`; by default that is the clip's own loudest moment, so a quiet section still
    /// moves the full range. Returns [] when there is nothing to trace.
    public static func trace(
        peaks: [Double],
        trackSeconds: Double,
        clipStart: Double,
        clipSeconds: Double,
        range: Range,
        loudest: Double? = nil
    ) -> [Point] {
        guard canRead(peaks: peaks, trackSeconds: trackSeconds, clipSeconds: clipSeconds) else { return [] }
        let levels = readings(peaks: peaks, trackSeconds: trackSeconds, clipStart: clipStart, clipSeconds: clipSeconds)
        let top = loudest ?? levels.reduce(0) { $1 > $0 ? $1 : $0 }
        let low = clamp(range.low)
        let high = clamp(range.high)
        let last = Double(levels.count - 1)
        let points = levels.enumerated().map { j, level in
            Point(
                time: Double(j) / last,
                value: round4(low + (high - low) * (top > 1e-6 ? clamp(level / top) : 0))
            )
        }
        var tol = tolerance
        var kept = thin(points, tolerance: tol)
        while kept.count > maxKeys {
            tol *= 1.5
            kept = thin(points, tolerance: tol)
        }
        return kept
    }

    /// Keyframes for `lane` on a clip starting at `clipStartTicks` and lasting `clipDurationTicks`
    /// (show time: the song plays from tick 0). Each keyframe gets a fresh id and no bend.
    /// Empty when there is nothing to trace.
    public static func keyframes(
        for lane: ClipParamLane,
        peaks: [Double],
        trackSeconds: Double,
        clipStartTicks: Int64,
        clipDurationTicks: Int64,
        loudest: Double? = nil
    ) -> [ParamKeyframe] {
        trace(
            peaks: peaks,
            trackSeconds: trackSeconds,
            clipStart: ShowTime.seconds(for: clipStartTicks),
            clipSeconds: ShowTime.seconds(for: clipDurationTicks),
            range: range(for: lane),
            loudest: loudest
        ).map { ParamKeyframe(time: $0.time, value: $0.value) }
    }

    // MARK: - Helpers

    private static func clamp(_ v: Double, _ lo: Double = 0, _ hi: Double = 1) -> Double {
        min(hi, max(lo, v))
    }

    /// `Math.round(v * 10000) / 10000` for the non-negative values traced here.
    private static func round4(_ v: Double) -> Double {
        (v * 10_000).rounded(.toNearestOrAwayFromZero) / 10_000
    }
}
