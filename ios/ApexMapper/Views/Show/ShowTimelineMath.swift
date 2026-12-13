import SwiftUI

/// Pure, view-independent timeline geometry and validation helpers.
/// Everything here is deterministic so it can be unit tested without SwiftUI.
enum ShowTimelineMath {
    /// Shortest clip a trim may produce (0.1 s).
    static let minimumClipTicks: Int64 = ShowTime.ticksPerSecond / 10
    /// Step used by the trim accessibility actions (0.5 s).
    static let accessibilityTrimStepTicks: Int64 = ShowTime.ticksPerSecond / 2

    static let minPointsPerSecond: CGFloat = 12
    static let maxPointsPerSecond: CGFloat = 480
    static let defaultPointsPerSecond: CGFloat = 60

    // MARK: x <-> ticks

    /// Horizontal position of `ticks` in timeline content space.
    static func x(forTicks ticks: Int64, pointsPerSecond: CGFloat, leadingInset: CGFloat = 0) -> CGFloat {
        leadingInset + CGFloat(ShowTime.seconds(ticks)) * pointsPerSecond
    }

    /// Ticks under content-space `x`, clamped to `0...totalTicks`.
    static func ticks(forX x: CGFloat, pointsPerSecond: CGFloat, leadingInset: CGFloat = 0, totalTicks: Int64) -> Int64 {
        guard pointsPerSecond > 0 else { return 0 }
        let raw = ShowTime.ticks(Double((x - leadingInset) / pointsPerSecond))
        return clamp(raw, lower: 0, upper: max(0, totalTicks))
    }

    /// Converts a horizontal distance in points to a signed tick delta.
    static func tickDelta(forWidth width: CGFloat, pointsPerSecond: CGFloat) -> Int64 {
        guard pointsPerSecond > 0 else { return 0 }
        return ShowTime.ticks(Double(width / pointsPerSecond))
    }

    /// Width in points for a clip or span of `ticks`.
    static func width(forTicks ticks: Int64, pointsPerSecond: CGFloat) -> CGFloat {
        CGFloat(ShowTime.seconds(max(0, ticks))) * pointsPerSecond
    }

    static func clampedZoom(_ pointsPerSecond: CGFloat) -> CGFloat {
        min(max(pointsPerSecond, minPointsPerSecond), maxPointsPerSecond)
    }

    // MARK: Clip lookup

    /// Index of the clip whose half-open interval `[start, start + duration)` contains `ticks`.
    static func clipIndex(at ticks: Int64, in clips: [TimelineClipModel]) -> Int? {
        clips.firstIndex { ticks >= $0.startTicks && ticks < $0.startTicks + $0.durationTicks }
    }

    static func clip(at ticks: Int64, in clips: [TimelineClipModel]) -> TimelineClipModel? {
        clipIndex(at: ticks, in: clips).map { clips[$0] }
    }

    /// A split is valid only when the playhead is strictly inside the clip (never on a boundary).
    static func canSplit(_ clip: TimelineClipModel, at ticks: Int64) -> Bool {
        ticks > clip.startTicks && ticks < clip.startTicks + clip.durationTicks
    }

    /// Recomputes contiguous start times in order (clips are back to back from zero).
    static func restacked(_ clips: [TimelineClipModel]) -> [TimelineClipModel] {
        var cursor: Int64 = 0
        return clips.map { clip in
            var copy = clip
            copy.startTicks = cursor
            cursor += clip.durationTicks
            return copy
        }
    }

    // MARK: Gestures

    /// New duration after dragging a clip's trailing edge by `translation` points. Never below 0.1 s.
    static func trimmedDuration(original: Int64, translation: CGFloat, pointsPerSecond: CGFloat) -> Int64 {
        max(minimumClipTicks, original + tickDelta(forWidth: translation, pointsPerSecond: pointsPerSecond))
    }

    /// Final index (0..<count) a dragged clip should land at, based on its moved centre
    /// compared with the centres of the other clips.
    static func reorderTargetIndex(
        draggingIndex: Int,
        translation: CGFloat,
        clips: [TimelineClipModel],
        pointsPerSecond: CGFloat
    ) -> Int {
        guard clips.indices.contains(draggingIndex) else { return max(0, min(draggingIndex, clips.count - 1)) }
        let dragged = clips[draggingIndex]
        let centre = Double(dragged.startTicks) + Double(dragged.durationTicks) / 2
            + Double(tickDelta(forWidth: translation, pointsPerSecond: pointsPerSecond))
        var target = 0
        for (index, clip) in clips.enumerated() where index != draggingIndex {
            let otherCentre = Double(clip.startTicks) + Double(clip.durationTicks) / 2
            if otherCentre < centre { target += 1 }
        }
        return target
    }

    // MARK: Ruler

    /// Seconds between labelled ruler ticks so labels stay at least `minLabelSpacing` points apart.
    static func majorTickInterval(pointsPerSecond: CGFloat, minLabelSpacing: CGFloat = 56) -> Double {
        let candidates: [Double] = [0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300]
        for seconds in candidates where CGFloat(seconds) * pointsPerSecond >= minLabelSpacing {
            return seconds
        }
        return candidates.last!
    }

    /// Short ruler label: "0s", "1.5s", "1:05".
    static func rulerLabel(seconds: Double) -> String {
        if seconds >= 60 {
            let whole = Int(seconds.rounded())
            return String(format: "%d:%02d", whole / 60, whole % 60)
        }
        if seconds == seconds.rounded() { return "\(Int(seconds))s" }
        return String(format: "%.1fs", seconds)
    }

    /// Spoken duration, e.g. "2.5 seconds".
    static func spokenDuration(_ ticks: Int64) -> String {
        let seconds = ShowTime.seconds(ticks)
        let text = seconds == seconds.rounded() ? "\(Int(seconds))" : String(format: "%.1f", seconds)
        return seconds == 1 ? "1 second" : "\(text) seconds"
    }

    private static func clamp(_ value: Int64, lower: Int64, upper: Int64) -> Int64 {
        min(max(value, lower), upper)
    }
}

/// Human names for `ApexTheme.sceneColors`, used for VoiceOver and the colour menu.
enum ShowSceneColor {
    static let names = ["Violet", "Mint", "Orange", "Blue", "Pink", "Yellow", "Green", "Lilac"]

    static func wrapped(_ index: Int) -> Int {
        let count = ApexTheme.sceneColors.count
        return ((index % count) + count) % count
    }

    static func name(_ index: Int) -> String {
        let i = wrapped(index)
        return names.indices.contains(i) ? names[i] : "Colour \(i + 1)"
    }
}
