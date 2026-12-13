import Foundation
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
    static let shared = ProjectStore(restoreRecovery: true)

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
    @Published private(set) var editingReturnTicks: Int64?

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
    }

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

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    init(
        document: MappingDocument = PresetLoader.makeBuiltIn(.starterCube),
        mediaStore: MediaAssetStore = .shared,
        recoveryStore: ProjectRecoveryStore = .shared,
        restoreRecovery: Bool = false
    ) {
        self.mediaStore = mediaStore
        self.recoveryStore = recoveryStore
        self.renderClock = SharedRenderClock()
        self.videoPool = MTLCreateSystemDefaultDevice().map {
            SlotVideoPlaybackPool(device: $0, mediaStore: mediaStore)
        }

        let initialDocument: MappingDocument
        var initialStatusMessage: String?

        if restoreRecovery {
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

        refreshPresentationAndMedia(forceVideoSeek: false)
        registerLifecycleObservers()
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
        var migrated = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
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

    func beginUndoGroup() {
        if undoGroupDepth == 0 {
            hasRecordedSnapshotInCurrentUndoGroup = false
            pendingGroupSnapshot = UndoSnapshot(
                document: Self.synchronizedSnapshot(document),
                selectedWarpID: selectedWarpID
            )
        }
        undoGroupDepth += 1
    }

    func endUndoGroup() {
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

    func pushUndoSnapshot() {
        if undoGroupDepth > 0 {
            if hasRecordedSnapshotInCurrentUndoGroup {
                return
            }
            hasRecordedSnapshotInCurrentUndoGroup = true
            let snapshot = pendingGroupSnapshot ?? UndoSnapshot(
                document: Self.synchronizedSnapshot(document),
                selectedWarpID: selectedWarpID
            )
            pendingGroupSnapshot = nil
            appendUndoSnapshot(snapshot)
            return
        }

        let snapshot = UndoSnapshot(
            document: Self.synchronizedSnapshot(document),
            selectedWarpID: selectedWarpID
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
        guard let previous = undoStack.popLast() else { return }
        if isPlaying {
            pause()
        }
        undoGroupDepth = 0
        hasRecordedSnapshotInCurrentUndoGroup = false
        pendingGroupSnapshot = nil

        let currentSnapshot = Self.synchronizedSnapshot(document)
        redoStack.append(UndoSnapshot(document: currentSnapshot, selectedWarpID: selectedWarpID))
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
        document = restored
        selectedWarpID = resolvedWarpID
        selectedCornerIndex = nil
        activeSnapTarget = nil

        clampTransportToTimeline()
        refreshPresentationAndMedia(forceVideoSeek: isTimelinePreviewActive)
        scheduleRecoverySave(immediate: true)
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        if isPlaying {
            pause()
        }
        undoGroupDepth = 0
        hasRecordedSnapshotInCurrentUndoGroup = false
        pendingGroupSnapshot = nil

        let currentSnapshot = Self.synchronizedSnapshot(document)
        undoStack.append(UndoSnapshot(document: currentSnapshot, selectedWarpID: selectedWarpID))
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
        document = restored
        selectedWarpID = resolvedWarpID
        selectedCornerIndex = nil
        activeSnapTarget = nil

        clampTransportToTimeline()
        refreshPresentationAndMedia(forceVideoSeek: isTimelinePreviewActive)
        scheduleRecoverySave(immediate: true)
    }

    // MARK: - Central Document Synchronization & Autosave

    internal func commitDocumentMutation(
        syncShowFromActiveBank: Bool = true,
        scheduleImmediateRecovery: Bool = false,
        forceVideoSeek: Bool = false
    ) {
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

        var updated = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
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
        presentationDocument = nextPresentation

        var allSlots = document.play.slots
        if let show = document.play.show {
            for scene in show.scenes {
                allSlots.append(contentsOf: scene.slots)
            }
        }
        missingMediaInputs = mediaStore.missingVideoInputs(in: allSlots)

        if isTimelinePreviewActive, let resolved = activeTimelinePosition {
            let effectivePlaying = isPlaying && !resolved.isHoldingLastFrame
            let clipChanged = (lastResolvedClipID != resolved.clip.id)
            let mediaOffsetChanged = (lastResolvedMediaSourceTicks != resolved.mediaSourceTicks)
            videoPool?.sync(slots: nextPresentation.play.slots, autoplay: effectivePlaying)
            videoPool?.setPlaying(effectivePlaying)
            if forceVideoSeek || clipChanged || mediaOffsetChanged {
                videoPool?.seekAll(toSeconds: resolved.mediaSourceSeconds, onlyIfDriftExceeds: 0.0)
            }
            lastResolvedClipID = resolved.clip.id
            lastResolvedMediaSourceTicks = resolved.mediaSourceTicks
            renderClock.syncTimeline(
                mediaSeconds: resolved.mediaSourceSeconds,
                isPlaying: effectivePlaying,
                remainingClipSeconds: resolved.remainingClipSeconds,
                hostTime: anchorHostTime
            )
            preloadUpcomingTimelineClip(after: resolved)
        } else {
            lastResolvedClipID = nil
            lastResolvedMediaSourceTicks = nil
            videoPool?.clearTimelineSeekTarget()
            videoPool?.clearPreloaded()
            videoPool?.sync(slots: nextPresentation.play.slots, autoplay: true)
            videoPool?.setPlaying(true)
            if renderClock.isTimelineMode {
                renderClock.setLiveMode(resetEpoch: false, hostTime: anchorHostTime)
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
            return
        }
        videoPool?.preload(
            slots: nextScene.slots,
            targetSeconds: ShowTime.seconds(for: upcomingClip.sourceStartTicks)
        )
    }

    internal func scheduleRecoverySave(immediate: Bool) {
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
        recoverySaveTask?.cancel()
        recoverySaveTask = nil

        let snapshot = Self.synchronizedSnapshot(document)
        try? recoveryStore.save(snapshot)
    }

    func clearRecoveryData() {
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

    func selectWarp(_ warpID: String?) {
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
    }

    func updateCorner(
        warpID: String,
        cornerIndex: Int,
        rawPoint: NormalizedPoint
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
            threshold: 0.025,
            enabled: isSnappingEnabled
        )

        var candidatePoints = document.mapping.warpViews[warpIdx].points
        candidatePoints[cornerIndex] = snapResult.point

        // Reject moves that invert/collapse the quad into a degenerate polygon
        guard HomographySolver.solve(quad: candidatePoints) != nil else {
            return
        }

        selectedCornerIndex = cornerIndex
        document.mapping.warpViews[warpIdx].points = candidatePoints
        activeSnapTarget = snapResult.target
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false)
    }

    /// Rigidly translates a quad inside `canvasRect` without distorting its shape.
    /// Each axis clamps independently: if a quad already spans wider/taller than `canvasRect` on one axis,
    /// that axis locks to `0` while the fitting axis continues to slide normally.
    func translateWarp(warpID: String, deltaX: Double, deltaY: Double, baselinePoints: [NormalizedPoint]) {
        guard let warpIdx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              baselinePoints.count == 4 else {
            return
        }

        let clamped = ProjectionGeometry.clampedTranslation(
            points: baselinePoints,
            deltaX: deltaX,
            deltaY: deltaY,
            to: document.mapping.canvasRect
        )

        document.mapping.warpViews[warpIdx].points = baselinePoints.map {
            NormalizedPoint(x: $0.x + clamped.deltaX, y: $0.y + clamped.deltaY)
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false)
    }

    func endInteractiveDrag() {
        activeSnapTarget = nil
        scheduleRecoverySave(immediate: true)
    }

    func addQuad() {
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
            document.play.slots[activeSlotIndex].selectedWarpIDs.append(newID)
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
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        let idx = activeSlotIndex
        if let existing = document.play.slots[idx].selectedWarpIDs.firstIndex(of: warpID) {
            document.play.slots[idx].selectedWarpIDs.remove(at: existing)
        } else {
            document.play.slots[idx].selectedWarpIDs.append(warpID)
        }
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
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
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handlePlaybackInterruption()
                self?.flushRecoverySave()
            }
        }
        lifecycleObservers.append(audioObserver)
        #endif

        #if canImport(UIKit)
        let resignObserver = center.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handlePlaybackInterruption()
                self?.flushRecoverySave()
            }
        }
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
        lifecycleObservers.append(resignObserver)
        lifecycleObservers.append(backgroundObserver)
        #endif
    }
}
