import SwiftUI
import ApexCore

#if DEBUG
/// Preview-only stand-in for the store: mutates fixture state so Scenes/Timeline previews are interactive.
/// Never used in release builds; the shell binds real ProjectStore actions.
@Observable
final class ShowPreviewModel {
    var state: ShowViewState
    private var history: [ShowViewState] = []
    private var editDepth = 0
    private var nextID = 100
    private var timer: Timer?

    init(state: ShowViewState = ShowFixtures.state) {
        self.state = state
    }

    private func checkpoint() {
        if editDepth == 0 { history.append(state) }
    }

    private func newID(_ prefix: String) -> String {
        nextID += 1
        return "\(prefix)-\(nextID)"
    }

    private func refreshUseCounts() {
        state.clips = ShowTimelineMath.restacked(state.clips)
        for index in state.scenes.indices {
            let id = state.scenes[index].id
            state.scenes[index].useCount = state.clips.filter { $0.sceneID == id }.count
        }
        state.transport.playheadTicks = min(state.transport.playheadTicks, state.totalTicks)
    }

    private func setPlaying(_ playing: Bool) {
        state.transport.isPlaying = playing
        timer?.invalidate()
        timer = nil
        guard playing else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] _ in
            guard let self else { return }
            var next = self.state.transport.playheadTicks + ShowTime.ticksPerSecond / 30
            if next >= self.state.totalTicks {
                if self.state.transport.isLooping {
                    next = 0
                } else {
                    next = self.state.totalTicks
                    self.setPlaying(false)
                }
            }
            self.state.transport.playheadTicks = next
        }
    }

    var actions: ShowActions {
        ShowActions(
            captureScene: { [self] in
                checkpoint()
                let index = state.scenes.count
                state.scenes.append(SceneCardModel(id: newID("scene"), name: "Scene \(index + 1)",
                                                   colorIndex: index, thumbnail: nil, useCount: 0))
                state.activeSceneID = state.scenes.last?.id
            },
            recallScene: { [self] id in state.activeSceneID = id },
            renameScene: { [self] id, name in
                checkpoint()
                if let i = state.scenes.firstIndex(where: { $0.id == id }) { state.scenes[i].name = name }
            },
            recolorScene: { [self] id, color in
                checkpoint()
                if let i = state.scenes.firstIndex(where: { $0.id == id }) { state.scenes[i].colorIndex = color }
            },
            duplicateScene: { [self] id in
                guard let i = state.scenes.firstIndex(where: { $0.id == id }) else { return }
                checkpoint()
                var copy = state.scenes[i]
                copy = SceneCardModel(id: newID("scene"), name: copy.name + " Copy",
                                      colorIndex: copy.colorIndex, thumbnail: copy.thumbnail, useCount: 0)
                state.scenes.insert(copy, at: i + 1)
            },
            removeScene: { [self] id in
                if state.scenes.count <= 1 { return "The last scene can't be deleted." }
                if state.clips.contains(where: { $0.sceneID == id }) {
                    return "This scene is used on the timeline. Remove its clips first."
                }
                checkpoint()
                state.scenes.removeAll { $0.id == id }
                if state.activeSceneID == id { state.activeSceneID = state.scenes.first?.id }
                return nil
            },
            moveScene: { [self] from, to in
                checkpoint()
                state.scenes.move(fromOffsets: from, toOffset: to)
            },
            appendClip: { [self] sceneID in
                checkpoint()
                state.clips.append(TimelineClipModel(id: newID("clip"), sceneID: sceneID, startTicks: 0,
                                                     durationTicks: 3 * ShowTime.ticksPerSecond, sourceStartTicks: 0))
                refreshUseCounts()
            },
            moveClip: { [self] id, target in
                guard let i = state.clips.firstIndex(where: { $0.id == id }) else { return }
                checkpoint()
                let clip = state.clips.remove(at: i)
                state.clips.insert(clip, at: min(max(0, target), state.clips.count))
                refreshUseCounts()
            },
            trimClip: { [self] id, duration in
                guard let i = state.clips.firstIndex(where: { $0.id == id }) else { return }
                checkpoint()
                state.clips[i].durationTicks = max(ShowTimelineMath.minimumClipTicks, duration)
                refreshUseCounts()
            },
            splitClip: { [self] id, at in
                guard let i = state.clips.firstIndex(where: { $0.id == id }) else { return "Clip not found." }
                let clip = state.clips[i]
                guard ShowTimelineMath.canSplit(clip, at: at) else {
                    return "Move the playhead inside the clip to split it."
                }
                checkpoint()
                let left = at - clip.startTicks
                state.clips[i].durationTicks = left
                state.clips.insert(TimelineClipModel(id: newID("clip"), sceneID: clip.sceneID, startTicks: at,
                                                     durationTicks: clip.durationTicks - left,
                                                     sourceStartTicks: clip.sourceStartTicks + left), at: i + 1)
                refreshUseCounts()
                return nil
            },
            duplicateClip: { [self] id in
                guard let i = state.clips.firstIndex(where: { $0.id == id }) else { return }
                checkpoint()
                var copy = state.clips[i]
                copy = TimelineClipModel(id: newID("clip"), sceneID: copy.sceneID, startTicks: 0,
                                         durationTicks: copy.durationTicks, sourceStartTicks: copy.sourceStartTicks)
                state.clips.insert(copy, at: i + 1)
                refreshUseCounts()
            },
            removeClip: { [self] id in
                checkpoint()
                state.clips.removeAll { $0.id == id }
                refreshUseCounts()
            },
            makeUnique: { [self] id in
                guard let i = state.clips.firstIndex(where: { $0.id == id }),
                      let source = state.scenes.first(where: { $0.id == state.clips[i].sceneID }) else { return }
                checkpoint()
                let scene = SceneCardModel(id: newID("scene"), name: source.name + " (Unique)",
                                           colorIndex: source.colorIndex + 1, thumbnail: source.thumbnail, useCount: 0)
                state.scenes.append(scene)
                state.clips[i].sceneID = scene.id
                refreshUseCounts()
            },
            openClipScene: { [self] id in
                if let clip = state.clips.first(where: { $0.id == id }) { state.activeSceneID = clip.sceneID }
            },
            seek: { [self] ticks in state.transport.playheadTicks = min(max(0, ticks), state.totalTicks) },
            play: { [self] in
                if state.transport.playheadTicks >= state.totalTicks { state.transport.playheadTicks = 0 }
                setPlaying(true)
            },
            pause: { [self] in setPlaying(false) },
            restart: { [self] in state.transport.playheadTicks = 0 },
            setLooping: { [self] loop in state.transport.isLooping = loop },
            undo: { [self] in
                guard let previous = history.popLast() else { return }
                let transport = state.transport
                state = previous
                state.transport = transport
                state.transport.playheadTicks = min(transport.playheadTicks, state.totalTicks)
            },
            beginTimelineEdit: { [self] in
                setPlaying(false)
                checkpoint()
                editDepth += 1
            },
            endTimelineEdit: { [self] in editDepth = max(0, editDepth - 1) }
        )
    }
}
#endif
