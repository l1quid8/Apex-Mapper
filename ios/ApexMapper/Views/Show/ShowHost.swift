import SwiftUI
import ApexCore
import ApexRender

// Binds Carbon's show store (ProjectStore+Show) to the store-free Scenes/Timeline views.
//
// Integration surface for the shell (RootEditorView), all store-backed and self-contained:
//   • `ShowSceneChipButton(store:)` – header chip; opens the Scenes sheet.
//   • `ShowHost(store:)`            – live preview stage + timeline + scenes sheet.
//   • `ShowTimelineHost(store:)`    – timeline only, for shells that already draw a preview.
//   • `store.renderedDocument`      – what every Metal surface (editor, Play, projector) should draw.

extension ProjectStore {
    /// The document a render surface should draw right now: the scene under the playhead while the
    /// timeline is previewing or playing, otherwise the live edit document.
    var renderedDocument: MappingDocument {
        isTimelinePreviewActive ? presentationDocument : document
    }
}

/// Pure mapping from store values to view models. Kept separate so it is testable without UI.
@MainActor
enum ShowBinding {
    static func state(for store: ProjectStore, thumbnails: [String: UIImage] = [:]) -> ShowViewState {
        let clips = store.clips
        var uses: [String: Int] = [:]
        for clip in clips { uses[clip.sceneID, default: 0] += 1 }

        let scenes = store.scenes.map { scene in
            SceneCardModel(
                id: scene.id,
                name: scene.name,
                colorIndex: ShowSceneColor.index(forHex: scene.color),
                thumbnail: thumbnails[scene.id],
                useCount: uses[scene.id] ?? 0
            )
        }
        let timeline = store.clipIntervals.map { interval in
            TimelineClipModel(
                id: interval.clip.id,
                sceneID: interval.clip.sceneID,
                startTicks: interval.startTicks,
                durationTicks: interval.clip.durationTicks,
                sourceStartTicks: interval.clip.sourceStartTicks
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
            canUndo: store.canUndoTimeline,
            canRedo: store.canRedoTimeline
        )
    }

    /// Every action routes to a real Carbon command by ID. `onOpenScene` lets the shell switch to the
    /// Play editor after a clip's scene is opened for editing.
    static func actions(for store: ProjectStore, onOpenScene: @escaping () -> Void = {}) -> ShowActions {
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
            appendClip: { sceneID in _ = store.appendClip(sceneID: sceneID) },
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
            // A trim/move gesture is one undo entry: Carbon coalesces snapshots inside an undo group.
            beginTimelineEdit: { store.beginTimelineEdit() },
            endTimelineEdit: { store.endTimelineEdit() }
        )
    }
}

/// Header chip showing the active scene; tapping opens the Scenes sheet.
struct ShowSceneChipButton: View {
    @ObservedObject var store: ProjectStore
    @State private var showScenes = false
    @State private var thumbnails = SceneThumbnailCache()

    var body: some View {
        let active = store.activeScene
        SceneChip(name: active?.name ?? "No Scene",
                  colorIndex: ShowSceneColor.index(forHex: active?.color ?? "")) {
            if store.isPlaying { store.pause() }
            showScenes = true
        }
        .sheet(isPresented: $showScenes) {
            ScenesSheetHost(store: store, thumbnails: thumbnails)
        }
    }
}

/// Scenes sheet bound to the store, with rendered scene thumbnails.
struct ScenesSheetHost: View {
    @ObservedObject var store: ProjectStore
    var thumbnails: SceneThumbnailCache
    @Environment(\.thumbnailProvider) private var provider
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        ScenesSheet(state: ShowBinding.state(for: store, thumbnails: thumbnails.images),
                    actions: ShowBinding.actions(for: store))
            .task(id: thumbnails.signature(for: store)) {
                await thumbnails.refresh(store: store, provider: provider, scale: displayScale)
            }
    }
}

/// Timeline bound to the store, with Carbon's operation errors surfaced.
struct ShowTimelineHost: View {
    @ObservedObject var store: ProjectStore
    var onOpenScene: () -> Void = {}

    var body: some View {
        ShowTimelineView(state: ShowBinding.state(for: store),
                         actions: ShowBinding.actions(for: store, onOpenScene: onOpenScene))
    }
}

/// Full Show surface: live preview of exactly what the projector shows, the Scenes chip, a
/// "Back to Timeline" affordance while editing a clip's scene, and the editable timeline.
struct ShowHost: View {
    @ObservedObject var store: ProjectStore
    /// Called after "Open Scene" so the shell can switch to the Play editor for that scene.
    var onOpenScene: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                if geo.size.width > geo.size.height {
                    HStack(spacing: 0) {
                        ShowPreviewStage(store: store).padding(8)
                        ScrollView {
                            header
                            ShowTimelineHost(store: store, onOpenScene: onOpenScene)
                        }
                        .frame(width: max(340, geo.size.width * 0.55))
                    }
                } else {
                    VStack(spacing: 12) {
                        header
                        ShowPreviewStage(store: store).padding(.horizontal, 12)
                        if geo.size.height > 605 {
                            sceneTray
                        }
                        Spacer(minLength: 0)
                        ShowTimelineHost(store: store, onOpenScene: onOpenScene)
                    }
                }
            }
        }
        .background(ApexTheme.Palette.base)
        .alert("Show", isPresented: errorBinding) {
            Button("OK", role: .cancel) { store.lastOperationError = nil }
        } message: {
            Text(store.lastOperationError ?? "")
        }
    }

    private var sceneTray: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Add a scene to the timeline")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(store.scenes, id: \.id) { scene in
                        Button {
                            if store.appendClip(sceneID: scene.id) != nil { store.enterTimelinePreview() }
                        } label: {
                            VStack(spacing: 6) {
                                ThumbnailView(subject: .render(.scene(scene, mapping: store.document.mapping)),
                                              renderSize: CGSize(width: 128, height: 72))
                                    .frame(width: 116, height: 65)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                HStack(spacing: 4) {
                                    Circle().fill(ShowSceneColor.color(ShowSceneColor.index(forHex: scene.color)))
                                        .frame(width: 8, height: 8)
                                    Text(scene.name).font(.caption).lineLimit(1)
                                    Spacer(minLength: 2)
                                    Image(systemName: "plus").font(.caption.bold())
                                }
                                .frame(width: 116)
                            }
                            .padding(6)
                            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(ApexPressStyle())
                        .accessibilityLabel("Append \(scene.name)")
                    }
                }
                .padding(.horizontal, 12)
            }
        }
        .frame(height: 132)
    }

    private var header: some View {
        HStack(spacing: ApexTheme.Space.s) {
            ShowSceneChipButton(store: store)
            Spacer(minLength: ApexTheme.Space.xs)
            ApexButton("Add clip", systemImage: "plus", style: .quiet) {
                if store.appendClip(sceneID: store.activeSceneID) != nil {
                    store.enterTimelinePreview()
                }
            }
            .accessibilityHint("Adds the selected scene to the end of the timeline")
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.vertical, ApexTheme.Space.xs)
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
            ApexMetalView(
                document: store.renderedDocument,
                selectedWarpID: nil,
                mode: .externalOutput,
                videoPool: store.videoPool,
                showsTestPattern: store.showsTestPattern,
                renderClock: store.renderClock,
                // While previewing, Carbon's clock owns the video pool (seeks + play state per clip).
                syncVideoPool: false
            )
        }
        .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
        .overlay(alignment: .bottomLeading) {
            Text(store.formattedPlayheadTimecode + "   " + (store.activeTimelinePosition?.scene.name ?? ""))
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
                .padding(ApexTheme.Space.s)
                .opacity(store.isTimelinePreviewActive ? 1 : 0)
        }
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
            let image = await provider.thumbnail(for: .document(doc),
                                                 pointSize: CGSize(width: 160, height: 90), scale: scale)
            if Task.isCancelled { return }
            images[scene.id] = image
            renderedKeys[scene.id] = key
        }
    }
}
