import SwiftUI
import ApexCore
import ApexRender

// Binds Carbon's show store (ProjectStore+Show & ProjectStore+StudioParity) to Scenes and Timeline views.

extension ProjectStore {
    /// The document a render surface should draw right now: the scene under the playhead while the
    /// timeline is previewing or playing, otherwise the live edit document.
    var renderedDocument: MappingDocument {
        isTimelinePreviewActive ? presentationDocument : document
    }
}

/// Pure mapping from store values to view models.
@MainActor
enum ShowBinding {
    static func state(for store: ProjectStore, thumbnails: [String: UIImage] = [:]) -> ShowViewState {
        let clips = store.clips
        var uses: [String: Int] = [:]
        for clip in clips { uses[clip.sceneID, default: 0] += 1 }
        let warps = store.document.mapping.warpViews

        let scenes = store.scenes.map { scene in
            let assignedCount: Int
            if let firstSlot = scene.slots.first {
                assignedCount = max(1, firstSlot.assignedIDs(in: warps).count)
            } else {
                assignedCount = warps.count
            }
            return SceneCardModel(
                id: scene.id,
                name: scene.name,
                colorIndex: ShowSceneColor.index(forHex: scene.color),
                thumbnail: thumbnails[scene.id],
                useCount: uses[scene.id] ?? 0,
                visualCount: scene.slots.count,
                shapeCount: assignedCount,
                slots: scene.slots
            )
        }
        let timeline = store.clipIntervals.map { interval in
            TimelineClipModel(
                id: interval.clip.id,
                sceneID: interval.clip.sceneID,
                startTicks: interval.startTicks,
                durationTicks: interval.clip.durationTicks,
                sourceStartTicks: interval.clip.sourceStartTicks,
                paramLanes: interval.clip.paramLanes
            )
        }
        return ShowViewState(
            scenes: scenes,
            activeSceneID: store.activeSceneID,
            clips: timeline,
            transport: TransportState(
                playheadTicks: store.playheadTicks,
                isPlaying: store.isPlaying,
                isLooping: store.isLooping
            ),
            audioTrack: store.document.play.show?.audioTrack,
            canFollowSong: store.canFollowSong,
            canUndo: store.canUndoTimeline,
            canRedo: store.canRedoTimeline
        )
    }

    static func actions(
        for store: ProjectStore,
        onOpenScene: @escaping () -> Void = {},
        onOpenTimeline: @escaping () -> Void = {}
    ) -> ShowActions {
        ShowActions(
            captureScene: { store.captureScene() },
            recallScene: { id in _ = store.recallScene(id: id) },
            renameScene: { id, name in _ = store.updateScene(id: id, name: name) },
            recolorScene: { id, index in _ = store.updateScene(id: id, color: ShowSceneColor.hex(forIndex: index)) },
            duplicateScene: { id in _ = store.duplicateScene(id: id) },
            removeScene: { id in
                switch store.removeScene(id: id) {
                case .success: return nil
                case .failure(let error): return error.localizedDescription
                }
            },
            moveScene: { offsets, destination in store.moveScenes(fromOffsets: offsets, toOffset: destination) },
            appendClip: { sceneID in
                if store.appendClip(sceneID: sceneID) != nil {
                    store.enterTimelinePreview()
                }
            },
            moveClip: { id, index in _ = store.moveClip(id: id, toIndex: index) },
            trimClip: { id, duration in _ = store.trimClip(id: id, durationTicks: duration) },
            splitClip: { _, ticks in
                switch store.splitClip(atTicks: ticks) {
                case .success: return nil
                case .failure(let error): return error.localizedDescription
                }
            },
            duplicateClip: { id in _ = store.duplicateClip(id: id) },
            removeClip: { id in _ = store.removeClip(id: id) },
            makeUnique: { id in _ = store.makeClipUnique(id: id) },
            openClipScene: { id in
                if store.openSceneForClip(id: id) != nil { onOpenScene() }
            },
            addParamLane: { clipID, slotID, param in
                store.addClipParamLane(clipID: clipID, slotID: slotID, param: param)
            },
            addEffectLane: { clipID, slotID, target in
                store.addClipEffectLane(clipID: clipID, slotID: slotID, target: target)
            },
            updateParamLane: { clipID, lane, recordUndo in
                store.updateClipParamLane(clipID: clipID, lane: lane, recordUndo: recordUndo)
            },
            flattenParamLane: { clipID, laneID in
                store.flattenClipParamLane(clipID: clipID, laneID: laneID)
            },
            followSong: { clipID, laneID in
                store.followSongClipParamLane(clipID: clipID, laneID: laneID)
            },
            removeParamLane: { clipID, laneID in
                store.removeClipParamLane(clipID: clipID, laneID: laneID)
            },
            importAudio: { url in store.importTimelineAudio(from: url) },
            removeAudio: { store.removeTimelineAudio() },
            seek: { ticks in store.seek(toTicks: ticks) },
            play: { store.play() },
            pause: { store.pause() },
            restart: { store.restartTimeline() },
            setLooping: { store.setLooping($0) },
            undo: { if store.canUndoTimeline { store.undo() } },
            redo: {
                guard store.canRedoTimeline else { return }
                store.redo()
                if !store.isTimelinePreviewActive { store.enterTimelinePreview() }
            },
            beginTimelineEdit: { store.beginTimelineEdit() },
            endTimelineEdit: { store.endTimelineEdit() },
            openTimeline: onOpenTimeline
        )
    }
}

/// Header pill showing the active scene; tapping opens the Scenes sheet (with direct Timeline launch).
struct ShowSceneChipButton: View {
    @ObservedObject var store: ProjectStore
    var onOpenTimeline: () -> Void = {}

    @State private var showScenes = false
    @State private var thumbnails = SceneThumbnailCache()

    var body: some View {
        let active = store.activeScene
        SceneChip(
            name: active?.name ?? "Scene 1",
            colorIndex: ShowSceneColor.index(forHex: active?.color ?? "")
        ) {
            if store.isPlaying { store.pause() }
            showScenes = true
        }
        .sheet(isPresented: $showScenes) {
            ScenesSheetHost(store: store, thumbnails: thumbnails, onOpenTimeline: onOpenTimeline)
        }
    }
}

/// Scenes sheet bound to the store, with rendered scene thumbnails.
struct ScenesSheetHost: View {
    @ObservedObject var store: ProjectStore
    var thumbnails: SceneThumbnailCache
    var onOpenTimeline: () -> Void = {}
    @Environment(\.thumbnailProvider) private var provider
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        ScenesSheet(
            state: ShowBinding.state(for: store, thumbnails: thumbnails.images),
            actions: ShowBinding.actions(for: store, onOpenTimeline: onOpenTimeline)
        )
        .task(id: thumbnails.signature(for: store)) {
            await thumbnails.refresh(store: store, provider: provider, scale: displayScale)
        }
    }
}

/// Timeline bound to the store.
struct ShowTimelineHost: View {
    @ObservedObject var store: ProjectStore
    var thumbnails: SceneThumbnailCache
    var onOpenScene: () -> Void = {}

    var body: some View {
        ShowTimelineView(
            state: ShowBinding.state(for: store, thumbnails: thumbnails.images),
            actions: ShowBinding.actions(for: store, onOpenScene: onOpenScene)
        )
    }
}

/// Full Timeline Studio surface matching Lazy Lighting's Timeline:
/// Live Metal preview stage + resize grabber on top, multi-track scene/visual/automation timeline below.
struct ShowHost: View {
    @ObservedObject var store: ProjectStore
    var onOpenScene: () -> Void = {}

    @State private var thumbnails = SceneThumbnailCache()
    @State private var previewHeight: CGFloat?
    @State private var gripBaseline: CGFloat?
    @Environment(\.thumbnailProvider) private var provider
    @Environment(\.displayScale) private var displayScale

    private static let minPreview: CGFloat = 130

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > geo.size.height {
                HStack(spacing: 0) {
                    ShowPreviewStage(store: store).padding(8)
                    ShowTimelineHost(store: store, thumbnails: thumbnails, onOpenScene: onOpenScene)
                        .frame(width: max(360, geo.size.width * 0.56))
                }
            } else {
                let maxH = max(Self.minPreview, min(geo.size.height * 0.44, geo.size.height - 320))
                let ideal = min((geo.size.width - 24) * 9 / 16, geo.size.height * 0.30)
                let height = min(max(previewHeight ?? ideal, Self.minPreview), maxH)

                VStack(spacing: 0) {
                    ShowPreviewStage(store: store)
                        .frame(height: height)
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                    previewGrip(currentHeight: height, maxHeight: maxH)
                    ShowTimelineHost(store: store, thumbnails: thumbnails, onOpenScene: onOpenScene)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .background(ApexTheme.Palette.base)
        .task(id: thumbnails.signature(for: store)) {
            await thumbnails.refresh(store: store, provider: provider, scale: displayScale)
        }
        .alert("Show", isPresented: errorBinding) {
            Button("OK", role: .cancel) { store.lastOperationError = nil }
        } message: {
            Text(store.lastOperationError ?? "")
        }
    }

    private func previewGrip(currentHeight: CGFloat, maxHeight: CGFloat) -> some View {
        Capsule()
            .fill(ApexTheme.Palette.textTertiary)
            .frame(width: 40, height: 5)
            .frame(maxWidth: .infinity)
            .frame(height: 22)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        let base = gripBaseline ?? currentHeight
                        if gripBaseline == nil { gripBaseline = currentHeight }
                        previewHeight = min(max(base + value.translation.height, Self.minPreview), maxHeight)
                    }
                    .onEnded { _ in gripBaseline = nil }
            )
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { store.lastOperationError != nil },
                set: { if !$0 { store.lastOperationError = nil } })
    }
}

/// Metal preview that draws the same document and clock as the projector.
struct ShowPreviewStage: View {
    @ObservedObject var store: ProjectStore

    var body: some View {
        ZStack {
            ApexTheme.Palette.stage
            Group {
                if let remoteSession = store.remoteSession {
                    RemoteStagePreviewView(remote: remoteSession, store: store)
                } else {
                    ApexMetalView(
                        document: store.renderedDocument,
                        selectedWarpID: nil,
                        mode: .externalOutput,
                        videoPool: store.videoPool,
                        showsTestPattern: store.showsTestPattern,
                        renderClock: store.renderClock,
                        syncVideoPool: false,
                        watermark: store.previewWatermark
                    )
                }
            }
            .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ApexTheme.Palette.stage)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(store.isTimelinePreviewActive ? "Timeline preview" : "Live scene preview")
    }
}

/// Renders one still per scene through the shared thumbnail provider; re-renders when a scene changes.
@MainActor
@Observable
final class SceneThumbnailCache {
    private(set) var images: [String: UIImage] = [:]
    private var renderedKeys: [String: Int] = [:]

    func signature(for store: ProjectStore) -> Int {
        var hasher = Hasher()
        hasher.combine(store.document.mapping)
        for scene in store.scenes { hasher.combine(scene) }
        return hasher.finalize()
    }

    func refresh(store: ProjectStore, provider: any ThumbnailProviding, scale: CGFloat) async {
        let base = store.document
        let live = Set(store.scenes.map(\.id))
        images = images.filter { live.contains($0.key) }
        for scene in store.scenes {
            let key = scene.hashValue ^ base.mapping.hashValue
            if renderedKeys[scene.id] == key, images[scene.id] != nil { continue }
            var doc = base
            doc.play.slots = scene.slots
            doc.play.activeSlotIndex = scene.clampedActiveSlotIndex
            let image = await provider.thumbnail(
                for: .document(doc),
                pointSize: CGSize(width: 160, height: 90),
                scale: scale
            )
            if Task.isCancelled { return }
            images[scene.id] = image
            renderedKeys[scene.id] = key
        }
    }
}
