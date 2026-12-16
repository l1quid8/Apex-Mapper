import SwiftUI
import ApexCore

/// Identifies one horizontal parameter or effect automation track shared across clips.
struct AutomationTrackKey: Hashable {
    enum Target: Hashable {
        case param(TimelineParamKind)
        case effect(EffectCurveTarget)
    }

    let target: Target
    /// Disambiguates multiple lanes targeting the same param or effect on different slots of one clip.
    let occurrence: Int
}

struct AutomationRowEntry: Identifiable, Equatable {
    let clip: TimelineClipModel
    let lane: ClipParamLane
    var id: String { "\(clip.id)::\(lane.id)" }
}

struct AutomationTrackRow: Identifiable, Equatable {
    let key: AutomationTrackKey
    let entries: [AutomationRowEntry]
    var id: AutomationTrackKey { key }
}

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

    /// Exact width in points for a clip's automation curve tile. Never inflates short clips past
    /// their duration so split clips meet cleanly at the playhead without overhanging.
    static func automationTileWidth(forTicks ticks: Int64, pointsPerSecond: CGFloat) -> CGFloat {
        max(1, width(forTicks: ticks, pointsPerSecond: pointsPerSecond))
    }

    /// Groups clip automation lanes into shared horizontal rows in first-seen order so splitting a
    /// clip cuts each curve in place across the playhead instead of duplicating rows vertically.
    static func automationRows(for clips: [TimelineClipModel]) -> [AutomationTrackRow] {
        var order: [AutomationTrackKey] = []
        var buckets: [AutomationTrackKey: [AutomationRowEntry]] = [:]

        for clip in clips {
            var seenInClip: [AutomationTrackKey.Target: Int] = [:]
            for lane in clip.paramLanes {
                let target: AutomationTrackKey.Target = lane.effect.map(AutomationTrackKey.Target.effect) ?? .param(lane.param)
                let occurrence = seenInClip[target, default: 0]
                seenInClip[target] = occurrence + 1
                let key = AutomationTrackKey(target: target, occurrence: occurrence)
                if buckets[key] == nil {
                    order.append(key)
                    buckets[key] = []
                }
                buckets[key]?.append(AutomationRowEntry(clip: clip, lane: lane))
            }
        }

        return order.compactMap { key in
            guard let entries = buckets[key], !entries.isEmpty else { return nil }
            return AutomationTrackRow(key: key, entries: entries)
        }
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
        guard ticks >= clip.startTicks, clip.durationTicks >= minimumClipTicks * 2 else { return false }
        let offset = ticks - clip.startTicks
        return offset >= minimumClipTicks && offset <= clip.durationTicks - minimumClipTicks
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
        let delta = tickDelta(forWidth: translation, pointsPerSecond: pointsPerSecond)
        let (result, overflow) = original.addingReportingOverflow(delta)
        return overflow ? original : max(minimumClipTicks, result)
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
        return ceil(majorForLongShow(pointsPerSecond, minLabelSpacing))
    }

    private static func majorForLongShow(_ scale: CGFloat, _ spacing: CGFloat) -> Double {
        Double(spacing / max(scale, .leastNormalMagnitude))
    }

    /// Short ruler label: "0s", "1.5s", "1:05".
    static func rulerLabel(seconds: Double) -> String {
        if seconds >= 60 {
            let whole = Int(seconds.rounded())
            return String(format: "%lld:%02lld", whole / 60, whole % 60)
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

/// Scene colours are Carbon's persisted swatches (`ShowScenePalette.swatchHexes`), so the colour a
/// user picks is exactly what is saved in `.mapping.json` and what every surface draws.
enum ShowSceneColor {
    private static let classicNames = ["Violet", "Mint", "Sky", "Amber", "Rose", "Lilac", "Teal", "Coral"]
    private static let classicColors: [Color] = ShowScenePalette.swatchHexes.map(color(hex:))

    /// Focus draws the two purple swatches as cyan and slate. Only the drawing changes: the hex saved
    /// in `.mapping.json` stays the Carbon swatch, so Classic and other readers see the same file.
    private static let focusOverrides: [String: (name: String, hex: String)] = [
        "#8B5CF6": ("Cyan", "#0891B2"),
        "#A78BFA": ("Slate", "#64748B"),
    ]
    private static let focusNames: [String] = zip(ShowScenePalette.swatchHexes, classicNames).map { hex, name in
        focusOverrides[hex.uppercased()]?.name ?? name
    }
    private static let focusColors: [Color] = ShowScenePalette.swatchHexes.map { hex in
        color(hex: focusOverrides[hex.uppercased()]?.hex ?? hex)
    }

    static var names: [String] { ApexTheme.interfaceStyle == .focus ? focusNames : classicNames }
    static var colors: [Color] { ApexTheme.interfaceStyle == .focus ? focusColors : classicColors }

    static var count: Int { max(1, ShowScenePalette.swatchHexes.count) }

    static func wrapped(_ index: Int) -> Int {
        ((index % count) + count) % count
    }

    static func color(_ index: Int) -> Color {
        colors.isEmpty ? ApexTheme.Palette.action : colors[wrapped(index)]
    }

    static func name(_ index: Int) -> String {
        let i = wrapped(index)
        return names.indices.contains(i) ? names[i] : "Colour \(i + 1)"
    }

    /// Palette index for a stored hex; unknown or custom hexes fall back to the first swatch.
    static func index(forHex hex: String) -> Int {
        let key = hex.uppercased()
        return ShowScenePalette.swatchHexes.firstIndex { $0.uppercased() == key } ?? 0
    }

    static func hex(forIndex index: Int) -> String {
        ShowScenePalette.colorHex(forIndex: index)
    }

    private static func color(hex: String) -> Color {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return .gray }
        return Color(red: Double((value >> 16) & 0xFF) / 255,
                     green: Double((value >> 8) & 0xFF) / 255,
                     blue: Double(value & 0xFF) / 255)
    }
}
