import Foundation
import Combine
import CoreGraphics
import Metal
import QuartzCore
#if canImport(AVFoundation)
import AVFoundation
#endif
#if canImport(UIKit)
import UIKit
#endif
import ApexCore
import ApexMedia
import ApexRender

/// Editor workspace mode matching `.mapping.json`'s `lastMode`.
enum EditorMode: String, CaseIterable, Identifiable {
    case mapping = "Mapping"
    case play = "Play"

    var id: String { rawValue }
}

/// Typed success payload for scene/slot-targeted async video import.
struct VideoImportSuccess: Equatable, Sendable {
    let input: VisualInput
    let sceneID: String
    let slotID: String
}

/// Typed failure reported by async video import.
enum VideoImportError: Error, Equatable, LocalizedError, Sendable {
    case copyFailed(String)
    case targetSlotMissing(sceneID: String, slotID: String, importedInput: VisualInput)

    var errorDescription: String? {
        switch self {
        case .copyFailed(let detail):
            return "Import failed: \(detail)"
        case .targetSlotMissing(_, _, let input):
            return "Imported \(input.name), but target slot was removed."
        }
    }
}

/// Shared application state synchronized between the Main editor scene and External Display output scene.
@MainActor
final class ProjectStore: ObservableObject {
    static let shared = ProjectStore(restoreRecovery: true, outputMeter: .keychain())

    @Published var document: MappingDocument
    @Published private(set) var presentationDocument: MappingDocument
    @Published var editorMode: EditorMode = .mapping
    @Published var selectedWarpID: String?
    @Published var selectedCornerIndex: Int?
    @Published var isSnappingEnabled: Bool = true
    @Published var activeSnapTarget: SnapTarget?
    @Published var isExternalDisplayConnected: Bool = false
    @Published var externalDisplayResolution: CGSize?
    /// Runtime-only calibration grid overlay (never persisted to `.mapping.json` or rewound by undo).
    @Published var showsTestPattern: Bool = false
    @Published var statusMessage: String?
    @Published var lastOperationError: String?
    @Published private(set) var lastMappingImportResult: Result<MappingImportSuccess, MappingImportError>?
    @Published private(set) var lastVideoImportResult: Result<VideoImportSuccess, VideoImportError>?
    @Published private(set) var playheadTicks: Int64 = 0
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var isLooping: Bool = false
    @Published private(set) var isTimelinePreviewActive: Bool = false
    @Published private(set) var missingMediaInputs: [VisualInput] = []
    @Published var missingMediaBannerDismissed: Bool = false
    @Published private(set) var editingReturnTicks: Int64?
    @Published var preferences: StudioPreferences = ProjectStore.loadSavedPreferences() {
        didSet {
            if isRemote {
                if !isApplyingRemoteSnapshot, preferences.showBorder != oldValue.showBorder {
                    sendRemoteCommand(["type": "showBorder", "on": preferences.showBorder])
                }
                return
            }
            ApexTheme.interfaceStyle = preferences.interfaceStyle
            ApexTheme.accentHex = preferences.accentHex
            ApexTheme.appearance = preferences.appearance
            ProjectStore.savePreferences(preferences)
        }
    }
    @Published var customAdjustPresets: [SlotAdjustPreset] = []

    // MARK: Paywall (ProjectStore+Paywall.swift, docs/paywall.md)
    /// Mirrors `EntitlementStore.shared.entitlement` in the app; tests set it directly.
    @Published var entitlement: Entitlement = .pending
    /// Non-nil while the paywall sheet should show.
    @Published var paywallReason: PaywallReason?
    /// True while any editor window is acting as output: mirrored, recorded or captured, shown on a screen
    /// other than the device's own, or running on a Mac. Fed per window by `setEditorWindow(_:isOutput:)`.
    @Published var isMainSceneCaptured: Bool = false
    internal var outputEditorWindows: Set<ObjectIdentifier> = []
    /// True while the app is in the background (output is not being drawn).
    @Published var isAppInBackground: Bool = false
    /// Mirrors `outputMeter.status`.
    @Published internal(set) var meterStatus: MeterStatus
    let outputMeter: OutputMeter
    internal var paywallCancellables: Set<AnyCancellable> = []

    // MARK: Remote Backing (ProjectStore+Remote.swift)
    internal let remoteSession: RemoteSession?
    @Published internal(set) var remoteMediaSources: [RemoteMediaSource] = []
    @Published internal(set) var remoteCanUndo: Bool = false
    @Published internal(set) var remoteCanRedo: Bool = false
    @Published internal(set) var remoteCanUndoTimeline: Bool = false
    @Published internal(set) var remoteCanRedoTimeline: Bool = false
    @Published internal(set) var remoteAspectRatio: Double? = nil
    internal var isApplyingRemoteSnapshot: Bool = false
    internal var remoteRevision: Int = 0
    internal var remoteCancellables: Set<AnyCancellable> = []
    internal var remoteGesture: RemoteGestureState? = nil
    internal var remotePendingFinalRevision: Int? = nil
    internal var remotePendingUndoIsTimeline: Bool = false
    internal var remoteLastTimelinePreviewActive: Bool = false
    internal var lastAppliedRemoteSnapshot: [String: Any]? = nil
    #if canImport(UIKit)
    @Published var mappingBackgroundImage: UIImage?
    #endif
    #if canImport(AVFoundation)
    internal var timelineAudioPlayer: AVAudioPlayer?
    internal var loadedAudioFileName: String?
    #endif

    let mediaStore: MediaAssetStore
    let videoPool: SlotVideoPlaybackPool?
    let renderClock: SharedRenderClock
    let recoveryStore: ProjectRecoveryStore

    var thumbnailRenderer: ThumbnailRenderer? {
        ThumbnailRenderer.shared
    }

    private struct UndoSnapshot {
        let document: MappingDocument
        let selectedWarpID: String?
        var isTimelineEdit = false
    }

    private var synchronizedVideos: [String: VisualInput]?
    private var synchronizedImages: [String: VisualInput]?
    private var lastVideoInputs: Set<VisualInput> = []

    /// Bumped whenever media files are deleted or replaced on disk. Thumbnails key their loads on it,
    /// so a tile showing a deleted file asks again instead of keeping its old image.
    @Published private(set) var mediaRevision = 0

    private var undoStack: [UndoSnapshot] = []
    private var redoStack: [UndoSnapshot] = []
    private let maxUndoDepth = 30
    private var undoGroupDepth: Int = 0
    private var hasRecordedSnapshotInCurrentUndoGroup: Bool = false
    private var pendingGroupSnapshot: UndoSnapshot?

    internal var isInsideUndoGroup: Bool { undoGroupDepth > 0 }

    nonisolated(unsafe) internal var playbackTimer: Timer?
    internal var lastClockHostTime: CFTimeInterval?
    internal var lastResolvedClipID: String?
    internal var lastResolvedMediaSourceTicks: Int64?

    nonisolated(unsafe) private var recoverySaveTask: Task<Void, Never>?
    private let recoveryDebounceNanoseconds: UInt64 = 250_000_000
    nonisolated(unsafe) private var lifecycleObservers: [NSObjectProtocol] = []

    private static let timestampFormatter = ISO8601DateFormatter()

    var canUndo: Bool { isRemote ? remoteCanUndo : !undoStack.isEmpty }
    var canRedo: Bool { isRemote ? remoteCanRedo : !redoStack.isEmpty }
    var canUndoTimeline: Bool { isRemote ? remoteCanUndoTimeline : undoStack.last?.isTimelineEdit == true }
    var canRedoTimeline: Bool { isRemote ? remoteCanRedoTimeline : redoStack.last?.isTimelineEdit == true }

    init(
        document: MappingDocument = PresetLoader.makeBuiltIn(.starterCube),
        mediaStore: MediaAssetStore = .shared,
        recoveryStore: ProjectRecoveryStore = .shared,
        restoreRecovery: Bool = false,
        outputMeter: OutputMeter? = nil,
        remoteSession: RemoteSession? = nil
    ) {
        self.remoteSession = remoteSession
        let meter = outputMeter ?? OutputMeter(persistence: InMemoryMeterPersistence(), clock: ManualClock())
        self.outputMeter = meter
        self.meterStatus = meter.status
        self.mediaStore = mediaStore
        self.recoveryStore = recoveryStore
        self.renderClock = SharedRenderClock()
        if remoteSession == nil {
            self.videoPool = MTLCreateSystemDefaultDevice().map {
                SlotVideoPlaybackPool(device: $0, mediaStore: mediaStore)
            }
        } else {
            self.videoPool = nil
        }

        let initialDocument: MappingDocument
        var initialStatusMessage: String?

        if restoreRecovery && remoteSession == nil {
            switch recoveryStore.loadLatest() {
            case .loaded(let recovered):
                initialDocument = Self.normalizedDocument(recovered)
            case .empty:
                initialDocument = Self.normalizedDocument(document)
            case .corrupted(let msg):
                initialDocument = Self.normalizedDocument(PresetLoader.makeBuiltIn(.starterCube))
                initialStatusMessage = "Recovered fresh project (previous autosave was corrupted: \(msg))"
            }
        } else {
            initialDocument = Self.normalizedDocument(document)
        }

        self.document = initialDocument
        self.presentationDocument = initialDocument
        self.selectedWarpID = initialDocument.mapping.warpViews.first?.warpID
        self.statusMessage = initialStatusMessage
        if let remoteSession {
            bindRemoteSession(remoteSession)
        } else {
            ApexTheme.interfaceStyle = self.preferences.interfaceStyle
            ApexTheme.accentHex = self.preferences.accentHex
            ApexTheme.appearance = self.preferences.appearance
            if restoreRecovery && self.preferences.interfaceStyle == .focus {
                let isCalibration = initialDocument.name == PresetLoader.BuiltInPreset.calibrationQuad.rawValue
                self.editorMode = isCalibration ? .mapping : .play
            }

            refreshPresentationAndMedia(forceVideoSeek: false)
            registerLifecycleObservers()
            bindPaywall()
        }
    }

    deinit {
        playbackTimer?.invalidate()
        recoverySaveTask?.cancel()
        for observer in lifecycleObservers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    // MARK: - Internal State Mutators for Extensions

    internal func setPlayheadTicks(_ ticks: Int64) {
        playheadTicks = ticks
    }

    internal func setIsPlaying(_ playing: Bool) {
        isPlaying = playing
    }

    internal func setIsLooping(_ looping: Bool) {
        isLooping = looping
    }

    internal func setIsTimelinePreviewActive(_ active: Bool) {
        isTimelinePreviewActive = active
    }

    internal func setEditingReturnTicks(_ ticks: Int64?) {
        editingReturnTicks = ticks
    }

    internal func setPresentationDocument(_ doc: MappingDocument) {
        presentationDocument = doc
    }

    internal func setMissingMediaInputs(_ inputs: [VisualInput]) {
        missingMediaInputs = inputs
    }

    internal func setLastMappingImportResult(_ result: Result<MappingImportSuccess, MappingImportError>?) {
        lastMappingImportResult = result
    }

    internal func setLastVideoImportResult(_ result: Result<VideoImportSuccess, VideoImportError>?) {
        lastVideoImportResult = result
    }

    internal static func normalizedDocument(_ document: MappingDocument) -> MappingDocument {
        var migrated = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
        ShowTimelineEngine.synchronizeActiveBankFromShow(&migrated.play)
        return migrated
    }

    internal static func synchronizedSnapshot(_ document: MappingDocument) -> MappingDocument {
        var migrated = document
        ShowTimelineEngine.synchronizeShowFromActiveBank(&migrated.play)
        return migrated
    }

    // MARK: - Selection & Active Slot Accessors

    var selectedWarp: WarpView? {
        guard let selectedWarpID else { return nil }
        return document.warpView(id: selectedWarpID)
    }

    var activeSlotIndex: Int {
        guard !document.play.slots.isEmpty else { return 0 }
        return min(max(document.play.activeSlotIndex, 0), document.play.slots.count - 1)
    }

    var activeSlot: VisualSlot? {
        guard !document.play.slots.isEmpty else { return nil }
        return document.play.slots[activeSlotIndex]
    }

    // MARK: - Undo / Redo & Single-Gesture Grouping

    internal func resetUndoGroupDepthForRemote() {
        undoGroupDepth = 0
        hasRecordedSnapshotInCurrentUndoGroup = false
        pendingGroupSnapshot = nil
    }

    func beginUndoGroup(timeline: Bool = false) {
        if isRemote {
            guard canEditRemote else { return }
            if undoGroupDepth == 0 {
                startRemoteGesture(implicit: false, timeline: timeline)
            } else if timeline {
                remoteGesture?.timeline = true
            }
            undoGroupDepth += 1
            return
        }
        if undoGroupDepth == 0 {
            hasRecordedSnapshotInCurrentUndoGroup = false
            pendingGroupSnapshot = UndoSnapshot(
                document: Self.synchronizedSnapshot(document),
                selectedWarpID: selectedWarpID,
                isTimelineEdit: timeline
            )
        }
        undoGroupDepth += 1
    }

    func endUndoGroup() {
        if isRemote {
            guard undoGroupDepth > 0 else { return }
            undoGroupDepth -= 1
            if undoGroupDepth == 0 {
                finishRemoteGesture()
            }
            return
        }
        guard undoGroupDepth > 0 else { return }
        undoGroupDepth -= 1
        if undoGroupDepth == 0 {
            let hadRecordedEdit = hasRecordedSnapshotInCurrentUndoGroup
            hasRecordedSnapshotInCurrentUndoGroup = false
            pendingGroupSnapshot = nil
            if hadRecordedEdit {
                scheduleRecoverySave(immediate: true)
            }
        }
    }

    func pushUndoSnapshot(timeline: Bool = false) {
        if isRemote {
            if timeline {
                remotePendingUndoIsTimeline = true
                remoteGesture?.timeline = true
            }
            return
        }
        if undoGroupDepth > 0 {
            if hasRecordedSnapshotInCurrentUndoGroup {
                return
            }
            hasRecordedSnapshotInCurrentUndoGroup = true
            var snapshot = pendingGroupSnapshot ?? UndoSnapshot(
                document: Self.synchronizedSnapshot(document),
                selectedWarpID: selectedWarpID
            )
            snapshot.isTimelineEdit = snapshot.isTimelineEdit || timeline
            pendingGroupSnapshot = nil
            appendUndoSnapshot(snapshot)
            return
        }

        let snapshot = UndoSnapshot(
            document: Self.synchronizedSnapshot(document),
            selectedWarpID: selectedWarpID,
            isTimelineEdit: timeline
        )
        appendUndoSnapshot(snapshot)
    }

    private func appendUndoSnapshot(_ snapshot: UndoSnapshot) {
        undoStack.append(snapshot)
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }
        redoStack.removeAll()
    }

    func undo() {
        if isRemote {
            guard canEditRemote, canUndo else { return }
            cancelLocalRemoteGesture()
            sendRemoteCommand(["type": "undo"])
            return
        }
        guard let previous = undoStack.popLast() else { return }
        if isPlaying {
            pause()
        }
        undoGroupDepth = 0
        hasRecordedSnapshotInCurrentUndoGroup = false
        pendingGroupSnapshot = nil

        let currentSnapshot = Self.synchronizedSnapshot(document)
        redoStack.append(UndoSnapshot(document: currentSnapshot, selectedWarpID: selectedWarpID,
                                      isTimelineEdit: previous.isTimelineEdit))
        if redoStack.count > maxUndoDepth {
            redoStack.removeFirst(redoStack.count - maxUndoDepth)
        }

        var restored = Self.normalizedDocument(previous.document)
        let resolvedWarpID: String?
        if let prevWarp = previous.selectedWarpID, restored.warpView(id: prevWarp) != nil {
            resolvedWarpID = prevWarp
        } else {
            resolvedWarpID = restored.mapping.warpViews.first?.warpID
        }
        for idx in restored.mapping.warpViews.indices {
            restored.mapping.warpViews[idx].isSelected = (restored.mapping.warpViews[idx].warpID == resolvedWarpID)
        }
        let previousCorner = selectedCornerIndex
        let keptSameWarp = (resolvedWarpID != nil && resolvedWarpID == selectedWarpID)
        document = restored
        selectedWarpID = resolvedWarpID
        if keptSameWarp,
           let corner = previousCorner,
           let warpID = resolvedWarpID,
           let warp = restored.warpView(id: warpID),
           warp.points.indices.contains(corner) {
            selectedCornerIndex = corner
        } else {
            selectedCornerIndex = nil
        }
        activeSnapTarget = nil

        clampTransportToTimeline()
        refreshPresentationAndMedia(forceVideoSeek: isTimelinePreviewActive)
        scheduleRecoverySave(immediate: true)
    }

    func redo() {
        if isRemote {
            guard canEditRemote, canRedo else { return }
            cancelLocalRemoteGesture()
            sendRemoteCommand(["type": "redo"])
            return
        }
        guard let next = redoStack.popLast() else { return }
        if isPlaying {
            pause()
        }
        undoGroupDepth = 0
        hasRecordedSnapshotInCurrentUndoGroup = false
        pendingGroupSnapshot = nil

        let currentSnapshot = Self.synchronizedSnapshot(document)
        undoStack.append(UndoSnapshot(document: currentSnapshot, selectedWarpID: selectedWarpID,
                                      isTimelineEdit: next.isTimelineEdit))
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }

        var restored = Self.normalizedDocument(next.document)
        let resolvedWarpID: String?
        if let nextWarp = next.selectedWarpID, restored.warpView(id: nextWarp) != nil {
            resolvedWarpID = nextWarp
        } else {
            resolvedWarpID = restored.mapping.warpViews.first?.warpID
        }
        for idx in restored.mapping.warpViews.indices {
            restored.mapping.warpViews[idx].isSelected = (restored.mapping.warpViews[idx].warpID == resolvedWarpID)
        }
        let previousCorner = selectedCornerIndex
        let keptSameWarp = (resolvedWarpID != nil && resolvedWarpID == selectedWarpID)
        document = restored
        selectedWarpID = resolvedWarpID
        if keptSameWarp,
           let corner = previousCorner,
           let warpID = resolvedWarpID,
           let warp = restored.warpView(id: warpID),
           warp.points.indices.contains(corner) {
            selectedCornerIndex = corner
        } else {
            selectedCornerIndex = nil
        }
        activeSnapTarget = nil

        clampTransportToTimeline()
        refreshPresentationAndMedia(forceVideoSeek: isTimelinePreviewActive)
        scheduleRecoverySave(immediate: true)
    }

    // MARK: - Central Document Synchronization & Autosave

    internal func commitDocumentMutation(
        syncShowFromActiveBank: Bool = true,
        scheduleImmediateRecovery: Bool = false,
        forceVideoSeek: Bool = false,
        remoteWarpID: String? = nil
    ) {
        if isRemote {
            guard !isApplyingRemoteSnapshot else { return }
            guard canEditRemote else {
                restoreFromLastRemoteSnapshot()
                return
            }
            if syncShowFromActiveBank {
                if isPlaying {
                    setIsPlaying(false)
                }
                if isTimelinePreviewActive {
                    setIsTimelinePreviewActive(false)
                }
            }
            var updated = document
            if syncShowFromActiveBank {
                ShowTimelineEngine.synchronizeShowFromActiveBank(&updated.play)
            } else {
                ShowTimelineEngine.synchronizeActiveBankFromShow(&updated.play)
            }
            document = updated
            clampTransportToTimeline()
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteMutation(
                syncShowFromActiveBank: syncShowFromActiveBank,
                scheduleImmediateRecovery: scheduleImmediateRecovery,
                warpID: remoteWarpID
            )
            return
        }
        if undoGroupDepth > 0 && !hasRecordedSnapshotInCurrentUndoGroup,
           let snapshot = pendingGroupSnapshot {
            hasRecordedSnapshotInCurrentUndoGroup = true
            pendingGroupSnapshot = nil
            appendUndoSnapshot(snapshot)
        }

        if syncShowFromActiveBank {
            if isPlaying {
                pause()
            }
            if isTimelinePreviewActive {
                setIsTimelinePreviewActive(false)
            }
        }

        // During an edit the bank is newer. Migration would replace it with stale scene data.
        var updated = document
        if syncShowFromActiveBank {
            ShowTimelineEngine.synchronizeShowFromActiveBank(&updated.play)
        } else {
            ShowTimelineEngine.synchronizeActiveBankFromShow(&updated.play)
        }
        let immediateRecovery = scheduleImmediateRecovery && undoGroupDepth == 0
        if immediateRecovery {
            updated.updatedAt = Self.timestampFormatter.string(from: Date())
        }
        document = updated

        clampTransportToTimeline()
        refreshPresentationAndMedia(forceVideoSeek: forceVideoSeek)
        scheduleRecoverySave(immediate: immediateRecovery)
    }

    internal func refreshPresentationAndMedia(
        forceVideoSeek: Bool,
        anchorHostTime: CFTimeInterval = CACurrentMediaTime()
    ) {
        let nextPresentation = ShowTimelineEngine.presentationDocument(
            from: document,
            at: playheadTicks,
            useTimeline: isTimelinePreviewActive
        )
        let previousScenes = presentationDocument.play.show?.scenes
        let previousClips = presentationDocument.play.show?.clips
        presentationDocument = nextPresentation
        if isRemote { return }

        // File checks are needed only when the set of referenced videos changes.
        // Scrubbing or dragging a handle should never probe every file in the show.
        let videoSlots = nextPresentation.play.slots.filter { $0.input.kind == .video }
        let references = videoSlots.reduce(into: [String: VisualInput]()) { $0[$1.slotID] = $1.input }
        var videosChanged = synchronizedVideos != references
        if videosChanged || scenes != previousScenes {
            let allSlots = scenes.flatMap(\.slots).filter { $0.input.kind == .video || $0.input.kind == .image }
            let inputs = Set(allSlots.map(\.input))
            if inputs != lastVideoInputs {
                lastVideoInputs = inputs
                let missing = mediaStore.missingVideoInputs(in: allSlots)
                videosChanged = videosChanged || missing != missingMediaInputs
                if missing != missingMediaInputs {
                    missingMediaBannerDismissed = false
                }
                missingMediaInputs = missing
            }
        }
        synchronizedVideos = references

        let imageSlots = nextPresentation.play.slots.filter { $0.input.kind == .image }
        let imageReferences = imageSlots.reduce(into: [String: VisualInput]()) { $0[$1.slotID] = $1.input }
        if synchronizedImages != imageReferences {
            synchronizedImages = imageReferences
            videoPool?.syncImages(slots: imageSlots)
        }

        if isTimelinePreviewActive, let resolved = activeTimelinePosition {
            let effectivePlaying = isPlaying && !resolved.isHoldingLastFrame
            let clipChanged = lastResolvedClipID != resolved.clip.id
            let seekRequired = forceVideoSeek || clipChanged || videosChanged ||
                lastResolvedMediaSourceTicks != resolved.mediaSourceTicks
            // A geometry/selection edit only changes the document sent to the renderers.
            if videosChanged {
                videoPool?.clearTimelineSeekTarget()
                videoPool?.sync(slots: videoSlots, autoplay: effectivePlaying)
            } else if videoPool?.isPlaying != effectivePlaying {
                videoPool?.setPlaying(effectivePlaying)
            }
            if seekRequired {
                videoPool?.seekAll(toSeconds: resolved.mediaSourceSeconds)
                renderClock.syncTimeline(
                    mediaSeconds: resolved.mediaSourceSeconds,
                    isPlaying: effectivePlaying,
                    remainingClipSeconds: resolved.remainingClipSeconds,
                    hostTime: anchorHostTime
                )
            }
            lastResolvedClipID = resolved.clip.id
            lastResolvedMediaSourceTicks = resolved.mediaSourceTicks
            if clipChanged || videosChanged || scenes != previousScenes || clips != previousClips {
                preloadUpcomingTimelineClip(after: resolved)
            }
        } else {
            lastResolvedClipID = nil
            lastResolvedMediaSourceTicks = nil
            if renderClock.isTimelineMode || videosChanged {
                videoPool?.clearTimelineSeekTarget()
                videoPool?.clearPreloaded()
                if videosChanged {
                    videoPool?.sync(slots: videoSlots, autoplay: true)
                } else {
                    videoPool?.setPlaying(true)
                }
                if renderClock.isTimelineMode {
                    renderClock.setLiveMode(resetEpoch: false, hostTime: anchorHostTime)
                }
            }
        }
    }

    internal func preloadUpcomingTimelineClip(after resolved: ResolvedTimelinePosition) {
        guard let show = document.play.show, !show.clips.isEmpty else {
            videoPool?.clearPreloaded()
            return
        }
        let nextIndex = resolved.clipIndex + 1
        let upcomingClip: ShowClip?
        if show.clips.indices.contains(nextIndex) {
            upcomingClip = show.clips[nextIndex]
        } else if isLooping, show.clips.count > 1, let first = show.clips.first {
            upcomingClip = first
        } else {
            upcomingClip = nil
        }
        guard let upcomingClip,
              let nextScene = show.scene(id: upcomingClip.sceneID) else {
            videoPool?.clearPreloaded()
            return
        }
        videoPool?.preload(
            slots: nextScene.slots,
            targetSeconds: ShowTime.seconds(for: upcomingClip.sourceStartTicks)
        )
    }

    internal func scheduleRecoverySave(immediate: Bool) {
        guard !isRemote else { return }
        recoverySaveTask?.cancel()
        recoverySaveTask = nil

        if immediate {
            flushRecoverySave()
            return
        }

        let delay = recoveryDebounceNanoseconds
        recoverySaveTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: delay)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.flushRecoverySave()
        }
    }

    func flushRecoverySave() {
        guard !isRemote else { return }
        recoverySaveTask?.cancel()
        recoverySaveTask = nil

        let snapshot = Self.synchronizedSnapshot(document)
        try? recoveryStore.save(snapshot)
    }

    func clearRecoveryData() {
        guard !isRemote else { return }
        recoverySaveTask?.cancel()
        recoverySaveTask = nil
        try? recoveryStore.clear()
    }

    // MARK: - Presets & Mapping Controls

    func loadBuiltInPreset(_ preset: PresetLoader.BuiltInPreset) {
        pause()
        pushUndoSnapshot()
        let next = Self.normalizedDocument(PresetLoader.makeBuiltIn(preset))
        document = next
        selectedWarpID = next.mapping.warpViews.first?.warpID
        selectedCornerIndex = nil
        activeSnapTarget = nil
        resetTransportToStart(exitTimelinePreview: true)
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func setInterfaceStyle(_ style: InterfaceStyle) {
        guard preferences.interfaceStyle != style else { return }
        if style == .classic, isTimelinePreviewActive {
            exitTimelinePreview()
        }
        preferences.interfaceStyle = style
    }

    func selectWarp(_ warpID: String?) {
        if isRemote && !isApplyingRemoteSnapshot && !canEditRemote { return }
        if selectedWarpID != warpID {
            selectedCornerIndex = nil
        }
        selectedWarpID = warpID
        var changed = false
        for idx in document.mapping.warpViews.indices {
            let shouldSelect = (document.mapping.warpViews[idx].warpID == warpID)
            if document.mapping.warpViews[idx].isSelected != shouldSelect {
                document.mapping.warpViews[idx].isSelected = shouldSelect
                changed = true
            }
        }
        if changed {
            refreshPresentationAndMedia(forceVideoSeek: false)
        }
        if isRemote, !isApplyingRemoteSnapshot, let warpID {
            sendRemoteCommand(["type": "surface", "surface": warpID])
        }
    }

    func updateCorner(
        warpID: String,
        cornerIndex: Int,
        rawPoint: NormalizedPoint,
        threshold: Double = 0.025,
        clampToCanvas: Bool = true
    ) {
        guard let warpIdx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[warpIdx].points.indices.contains(cornerIndex) else {
            return
        }

        let snapResult = CornerSnapper.snap(
            candidate: rawPoint,
            editingWarpID: warpID,
            editingCornerIndex: cornerIndex,
            warpViews: document.mapping.warpViews,
            canvasRect: document.mapping.canvasRect,
            threshold: threshold,
            enabled: isSnappingEnabled,
            clampToCanvas: clampToCanvas,
            workspaceBounds: QuadTransformMath.workspaceBounds
        )

        var candidateWarp = document.mapping.warpViews[warpIdx]
        candidateWarp.points[cornerIndex] = snapResult.point

        // Reject moves that collapse/invert a flat quad, while allowing curved Coons-patch shapes full freedom
        let valid: Bool
        if candidateWarp.shapeGeometry.hasCustomContour {
            valid = QuadTransformMath.isValidWarp(candidateWarp, in: clampToCanvas ? document.mapping.canvasRect : QuadTransformMath.workspaceBounds)
        } else {
            valid = HomographySolver.solve(quad: candidateWarp.points) != nil
        }
        guard valid else {
            return
        }

        selectedCornerIndex = cornerIndex
        document.mapping.warpViews[warpIdx] = candidateWarp
        activeSnapTarget = snapResult.target
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false, remoteWarpID: warpID)
    }

    /// Rigidly translates a warp inside `bounds` (defaults to `canvasRect`) without distorting its shape,
    /// carrying along any added edge points and Bezier handles when `baselineWarp` is provided.
    func translateWarp(
        warpID: String,
        deltaX: Double,
        deltaY: Double,
        baselinePoints: [NormalizedPoint],
        bounds: NormalizedRect? = nil,
        baselineWarp: WarpView? = nil
    ) {
        guard let warpIdx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              baselinePoints.count == 4 else {
            return
        }

        let targetBounds = bounds ?? document.mapping.canvasRect
        let allPoints = baselineWarp.map { WarpMeshBuilder.allControlPoints(of: $0) } ?? baselinePoints
        let clamped = ProjectionGeometry.clampedTranslation(
            points: allPoints,
            deltaX: deltaX,
            deltaY: deltaY,
            to: targetBounds
        )

        if let baseWarp = baselineWarp {
            document.mapping.warpViews[warpIdx] = WarpMeshBuilder.transformedWarp(baseWarp) {
                NormalizedPoint(x: $0.x + clamped.deltaX, y: $0.y + clamped.deltaY)
            }
        } else {
            document.mapping.warpViews[warpIdx].points = baselinePoints.map {
                NormalizedPoint(x: $0.x + clamped.deltaX, y: $0.y + clamped.deltaY)
            }
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false, remoteWarpID: warpID)
    }

    func endInteractiveDrag() {
        activeSnapTarget = nil
        if isRemote {
            if remoteGesture?.implicit == true {
                finishRemoteGesture()
            }
            return
        }
        scheduleRecoverySave(immediate: true)
    }

    func addQuad() {
        guard requestShapeCapacity(1) else { return }
        pushUndoSnapshot()
        let offset = Double(document.mapping.warpViews.count % 4) * 0.04
        let newID = UUID().uuidString
        let quad = WarpView(
            warpID: newID,
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.25 + offset, y: 0.25 + offset),
                NormalizedPoint(x: 0.65 + offset, y: 0.25 + offset),
                NormalizedPoint(x: 0.65 + offset, y: 0.65 + offset),
                NormalizedPoint(x: 0.25 + offset, y: 0.65 + offset)
            ],
            isVisible: true,
            isSelected: true
        )
        document.mapping.warpViews.append(quad)
        if !document.play.slots.isEmpty {
            if let slot = activeSlot, !slot.usesAllShapes {
                document.play.slots[activeSlotIndex].assignShapes(slot.selectedWarpIDs + [newID])
            }
        }
        selectWarp(newID)
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func duplicateSelectedQuad() {
        guard let selectedWarpID else { return }
        duplicateWarp(id: selectedWarpID)
    }

    func toggleVisibilityForSelectedQuad() {
        guard let selectedWarpID else { return }
        toggleWarpVisibility(id: selectedWarpID)
    }

    func deleteSelectedQuad() {
        guard let selectedWarpID else { return }
        deleteWarp(id: selectedWarpID)
    }

    func setActiveShader(_ shader: StarterShaderID) {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        document.play.slots[activeSlotIndex].input = VisualInput(kind: .shader, name: shader.rawValue)
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func setActiveSlotOpacity(_ opacity: Double) {
        guard !document.play.slots.isEmpty, opacity.isFinite else { return }
        let clamped = min(max(opacity, 0.0), 1.0)
        guard abs(document.play.slots[activeSlotIndex].opacity - clamped) > 1e-6 else { return }
        document.play.slots[activeSlotIndex].opacity = clamped
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: false)
    }

    func toggleActiveSlotBorderGlow() {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        document.play.slots[activeSlotIndex].borderGlowEnabled.toggle()
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func toggleWarpAssignmentInActiveSlot(_ warpID: String) {
        guard let slot = activeSlot else { return }
        var ids = slot.assignedIDs(in: document.mapping.warpViews)
        if !ids.insert(warpID).inserted { ids.remove(warpID) }
        setAssignedShapes(ids)
    }

    func setExternalDisplayConnected(_ connected: Bool, resolution: CGSize?) {
        isExternalDisplayConnected = connected
        externalDisplayResolution = resolution
    }

    // MARK: - Lifecycle & Interruption Observers

    private func registerLifecycleObservers() {
        let center = NotificationCenter.default

        #if canImport(AVFoundation)
        let audioObserver = center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let kind = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  kind == AVAudioSession.InterruptionType.began.rawValue else { return }
            Task { @MainActor [weak self] in
                self?.handlePlaybackInterruption()
                self?.flushRecoverySave()
            }
        }
        lifecycleObservers.append(audioObserver)
        #endif

        #if canImport(UIKit)
        let backgroundObserver = center.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handlePlaybackInterruption()
                self?.videoPool?.clearPreloaded()
                self?.flushRecoverySave()
            }
        }
        lifecycleObservers.append(backgroundObserver)

        let foregroundObserver = center.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleForegroundResume()
            }
        }
        lifecycleObservers.append(foregroundObserver)

        let activeObserver = center.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleForegroundResume()
            }
        }
        lifecycleObservers.append(activeObserver)
        #endif
    }

    private static let preferencesKey = "com.apexmapper.studioPreferences.v1"

    private static func loadSavedPreferences() -> StudioPreferences {
        guard let data = UserDefaults.standard.data(forKey: preferencesKey),
              let decoded = try? JSONDecoder().decode(StudioPreferences.self, from: data) else {
            return StudioPreferences()
        }
        return decoded
    }

    private static func savePreferences(_ prefs: StudioPreferences) {
        if let data = try? JSONEncoder().encode(prefs) {
            UserDefaults.standard.set(data, forKey: preferencesKey)
        }
    }

    /// Re-checks every video and image file after media was deleted or replaced on disk, so the
    /// missing-media banner and the renderers pick up the change.
    func mediaFilesDidChange() {
        mediaRevision &+= 1
        lastVideoInputs = []
        synchronizedVideos = nil
        synchronizedImages = nil
        refreshPresentationAndMedia(forceVideoSeek: false)
    }

    /// Resumes live-mode video slots when returning to the foreground without restarting a paused timeline.
    func handleForegroundResume() {
        if !isTimelinePreviewActive {
            let videoSlots = presentationDocument.play.slots.filter { $0.input.kind == .video }
            if !videoSlots.isEmpty {
                videoPool?.sync(slots: videoSlots, autoplay: true)
            }
        }
    }
}
