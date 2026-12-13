import SwiftUI

// Views-side value inputs for Scenes and Timeline.
// Carbon (ApexCore/ProjectStore) owns the real ShowScene/ShowClip types; the shell maps
// those into these values and wires the closures. Show views never touch the store directly.

/// 600 ticks per second, matching Carbon's Int64 show clock.
enum ShowTime {
    static let ticksPerSecond: Int64 = 600

    static func seconds(_ ticks: Int64) -> Double { Double(ticks) / Double(ticksPerSecond) }
    static func ticks(_ seconds: Double) -> Int64 { Int64((seconds * Double(ticksPerSecond)).rounded()) }

    /// "m:ss.ff" timecode with frames at 30 fps for display.
    static func timecode(_ ticks: Int64) -> String {
        let clamped = max(0, ticks)
        let totalSeconds = clamped / ticksPerSecond
        let frames = (clamped % ticksPerSecond) / 20
        return String(format: "%d:%02d.%02d", totalSeconds / 60, totalSeconds % 60, frames)
    }
}

struct SceneCardModel: Identifiable, Equatable {
    let id: String
    var name: String
    var colorIndex: Int
    var thumbnail: UIImage?
    /// Number of timeline clips that reference this scene.
    var useCount: Int
}

struct TimelineClipModel: Identifiable, Equatable {
    let id: String
    var sceneID: String
    var startTicks: Int64       // position on the show timeline (contiguous, derived)
    var durationTicks: Int64
    var sourceStartTicks: Int64 // clip-local media offset
}

struct TransportState: Equatable {
    var playheadTicks: Int64 = 0
    var isPlaying = false
    var isLooping = false
    var totalTicks: Int64 { 0 }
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

    var seek: (Int64) -> Void = { _ in }
    var play: () -> Void = {}
    var pause: () -> Void = {}
    var restart: () -> Void = {}
    var setLooping: (Bool) -> Void = { _ in }
    var undo: () -> Void = {}
    /// Called when a trim/move gesture begins so the store can pause and open one undo entry.
    var beginTimelineEdit: () -> Void = {}
    var endTimelineEdit: () -> Void = {}
}

struct ShowViewState: Equatable {
    var scenes: [SceneCardModel]
    var activeSceneID: String?
    var clips: [TimelineClipModel]
    var transport: TransportState
    var totalTicks: Int64 { clips.map { $0.startTicks + $0.durationTicks }.max() ?? 0 }
}

#if DEBUG
enum ShowFixtures {
    static let state = ShowViewState(
        scenes: [
            SceneCardModel(id: "scene-a", name: "Scene 1", colorIndex: 0, thumbnail: nil, useCount: 2),
            SceneCardModel(id: "scene-b", name: "Scene 2", colorIndex: 1, thumbnail: nil, useCount: 1),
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
