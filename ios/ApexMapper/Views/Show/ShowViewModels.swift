import SwiftUI
import ApexCore

// Views-side value inputs for Scenes and Timeline.
// Carbon (ApexCore/ProjectStore) owns the real ShowScene/ShowClip types; the shell maps
// those into these values and wires the closures. Show views never touch the store directly.

/// View-side conveniences over Carbon's `ApexCore.ShowTime` (600 ticks per second).
extension ShowTime {
    static func seconds(_ ticks: Int64) -> Double { seconds(for: ticks) }
    static func ticks(_ seconds: Double) -> Int64 { ticks(for: seconds) }
    /// Display timecode; delegates to Carbon so every surface formats time identically.
    static func timecode(_ ticks: Int64) -> String { formatTimecode(ticks: ticks) }

    /// Short MM:SS timecode matching Lazy Lighting's Timeline transport readout.
    static func shortTimecode(_ ticks: Int64) -> String {
        let clamped = max(Int64(0), ticks)
        let totalSeconds = clamped / ticksPerSecond
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02lld:%02lld", minutes, seconds)
    }
}

struct SceneCardModel: Identifiable, Equatable {
    let id: String
    var name: String
    var colorIndex: Int
    var thumbnail: UIImage?
    /// Number of timeline clips that reference this scene.
    var useCount: Int
    var visualCount: Int = 1
    var shapeCount: Int = 1
    var slots: [VisualSlot] = []
}

struct TimelineClipModel: Identifiable, Equatable {
    let id: String
    var sceneID: String
    var startTicks: Int64       // position on the show timeline (contiguous, derived)
    var durationTicks: Int64
    var sourceStartTicks: Int64 // clip-local media offset
    var paramLanes: [ClipParamLane] = []
}

struct TransportState: Equatable {
    var playheadTicks: Int64 = 0
    var isPlaying = false
    var isLooping = false
}

/// Every Scenes/Timeline command, by ID. The shell binds these to the store; previews use fixtures.
struct ShowActions {
    var captureScene: () -> Void = {}
    var recallScene: (String) -> Void = { _ in }
    var renameScene: (String, String) -> Void = { _, _ in }
    var recolorScene: (String, Int) -> Void = { _, _ in }
    var duplicateScene: (String) -> Void = { _ in }
    /// Returns a user-facing reason when removal is refused (referenced or last scene).
    var removeScene: (String) -> String? = { _ in nil }
    var moveScene: (IndexSet, Int) -> Void = { _, _ in }

    var appendClip: (String) -> Void = { _ in }
    var moveClip: (String, Int) -> Void = { _, _ in }
    var trimClip: (String, Int64) -> Void = { _, _ in }
    var splitClip: (String, Int64) -> String? = { _, _ in nil }
    var duplicateClip: (String) -> Void = { _ in }
    var removeClip: (String) -> Void = { _ in }
    var makeUnique: (String) -> Void = { _ in }
    var openClipScene: (String) -> Void = { _ in }

    var addParamLane: (String, String, TimelineParamKind) -> Void = { _, _, _ in }
    var addEffectLane: (String, String, EffectCurveTarget) -> Void = { _, _, _ in }
    var updateParamLane: (String, ClipParamLane, Bool) -> Void = { _, _, _ in }
    var flattenParamLane: (String, String) -> Void = { _, _ in }
    /// Replaces a lane's keyframes with a curve traced from the song's loudness over the clip.
    var followSong: (String, String) -> Void = { _, _ in }
    var removeParamLane: (String, String) -> Void = { _, _ in }

    var importAudio: (URL) -> Void = { _ in }
    var removeAudio: () -> Void = {}

    var seek: (Int64) -> Void = { _ in }
    var play: () -> Void = {}
    var pause: () -> Void = {}
    var restart: () -> Void = {}
    var setLooping: (Bool) -> Void = { _ in }
    var undo: () -> Void = {}
    var redo: () -> Void = {}
    /// Called when a trim/move gesture begins so the store can pause and open one undo entry.
    var beginTimelineEdit: () -> Void = {}
    var endTimelineEdit: () -> Void = {}
    var openTimeline: () -> Void = {}
}

struct ShowViewState: Equatable {
    var scenes: [SceneCardModel]
    var activeSceneID: String?
    var clips: [TimelineClipModel]
    var transport: TransportState
    var audioTrack: ShowAudioTrack? = nil
    /// The audio track's file is on this device and readable, so "Follow song" can trace it.
    var canFollowSong = false
    var canUndo = false
    var canRedo = false
    var totalTicks: Int64 { clips.map { $0.startTicks + $0.durationTicks }.max() ?? 0 }
}

#if DEBUG
enum ShowFixtures {
    static let state = ShowViewState(
        scenes: [
            SceneCardModel(id: "scene-a", name: "Scene 1", colorIndex: 0, thumbnail: nil, useCount: 2, visualCount: 1, shapeCount: 3),
            SceneCardModel(id: "scene-b", name: "Scene 2", colorIndex: 1, thumbnail: nil, useCount: 1, visualCount: 2, shapeCount: 3),
        ],
        activeSceneID: "scene-a",
        clips: [
            TimelineClipModel(id: "c1", sceneID: "scene-a", startTicks: 0, durationTicks: 1800, sourceStartTicks: 0),
            TimelineClipModel(id: "c2", sceneID: "scene-b", startTicks: 1800, durationTicks: 1200, sourceStartTicks: 0),
            TimelineClipModel(id: "c3", sceneID: "scene-a", startTicks: 3000, durationTicks: 1800, sourceStartTicks: 0),
        ],
        transport: TransportState(playheadTicks: 900)
    )
}
#endif
