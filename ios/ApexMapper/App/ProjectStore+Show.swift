import Foundation
import QuartzCore
import SwiftUI
import ApexCore
import ApexMedia
import ApexRender

/// Studio Carbon show scene management, timeline editing, synchronized transport clock,
/// and scene/slot-safe media & slot adjustment commands.
@MainActor
extension ProjectStore {
    // MARK: - Show & Timeline Computed State

    var scenes: [ShowScene] {
        document.play.show?.scenes ?? []
    }

    var clips: [ShowClip] {
        document.play.show?.clips ?? []
    }

    var clipIntervals: [ClipInterval] {
        ShowTimelineEngine.clipIntervals(for: clips)
    }

    var activeSceneID: String {
        document.play.show?.activeSceneID
            ?? scenes.first?.id
            ?? ShowTimelineEngine.defaultMigratedSceneID
    }

    var activeScene: ShowScene? {
        document.play.show?.activeScene
    }

    var totalTimelineTicks: Int64 {
        ShowTimelineEngine.safeTotalDurationTicks(for: clips)
    }

    var activeTimelinePosition: ResolvedTimelinePosition? {
        guard let show = document.play.show else { return nil }
        return ShowTimelineEngine.resolve(ticks: playheadTicks, in: show)
    }

    var formattedPlayheadTimecode: String {
        ShowTime.formatTimecode(ticks: playheadTicks)
    }

    var formattedTotalDurationTimecode: String {
        ShowTime.formatTimecode(ticks: totalTimelineTicks)
    }

    // MARK: - Scene Commands (by ID)

    @discardableResult
    func captureScene(name: String? = nil, color: String? = nil) -> ShowScene {
        if isPlaying {
            pause()
        }

        let sanitizedName: String? = name.flatMap { raw in
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        var working = Self.synchronizedSnapshot(document)
        // Capture what the projector is showing, even when a different scene is selected
        // in the live editor. Keep the timeline preview parked on the same frame.
        if isTimelinePreviewActive {
            working.play.slots = presentationDocument.play.slots
            working.play.activeSlotIndex = presentationDocument.play.activeSlotIndex
        }
        let captured: ShowScene
        do {
            captured = try ShowTimelineEngine.captureScene(
                name: sanitizedName,
                color: color,
                activate: true,
                in: &working
            )
        } catch {
            // Guaranteed fallback so captureScene always returns a valid ShowScene.
            let fallbackSlots = working.play.slots.map { slot -> VisualSlot in
                var copy = slot
                copy.slotID = UUID().uuidString
                return copy
            }
            let fallbackScene = ShowScene(
                id: UUID().uuidString,
                name: "Scene \((working.play.show?.scenes.count ?? 0) + 1)",
                color: ShowScenePalette.colorHex(forIndex: working.play.show?.scenes.count ?? 0),
                slots: fallbackSlots,
                activeSlotIndex: working.play.activeSlotIndex
            )
            if var show = working.play.show {
                show.scenes.append(fallbackScene)
                show.activeSceneID = fallbackScene.id
                working.play.show = show
            } else {
                working.play.show = ShowSection(
                    activeSceneID: fallbackScene.id,
                    scenes: [fallbackScene],
                    clips: []
                )
            }
            ShowTimelineEngine.synchronizeActiveBankFromShow(&working.play)
            captured = fallbackScene
        }

        pushUndoSnapshot(timeline: isTimelinePreviewActive)
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return captured
    }

    @discardableResult
    func recallScene(id: String) -> Bool {
        if id == activeSceneID && !isTimelinePreviewActive && !isPlaying {
            lastOperationError = nil
            return true
        }
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.recallScene(id: id, in: &working)
        } catch {
            recordOperationError(error)
            return false
        }

        if isPlaying {
            pause()
        }
        if working != document {
            pushUndoSnapshot()
            document = working
        }
        setIsTimelinePreviewActive(false)
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func updateScene(id: String, name: String? = nil, color: String? = nil) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.updateScene(id: id, name: name, color: color, in: &working)
        } catch {
            recordOperationError(error)
            return false
        }

        guard working != document else {
            lastOperationError = nil
            return true
        }

        pushUndoSnapshot(timeline: isTimelinePreviewActive)
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func duplicateScene(id: String, name: String? = nil) -> ShowScene? {
        var working = Self.synchronizedSnapshot(document)
        let copy: ShowScene
        do {
            copy = try ShowTimelineEngine.duplicateScene(
                id: id,
                name: name,
                activate: false,
                in: &working
            )
        } catch {
            recordOperationError(error)
            return nil
        }

        pushUndoSnapshot(timeline: isTimelinePreviewActive)
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return copy
    }

    func moveScene(id: String, toIndex destinationIndex: Int) {
        if let sourceIndex = scenes.firstIndex(where: { $0.id == id }), sourceIndex == destinationIndex {
            return
        }
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.moveScene(id: id, toIndex: destinationIndex, in: &working)
        } catch {
            recordOperationError(error)
            return
        }

        pushUndoSnapshot(timeline: isTimelinePreviewActive)
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func moveScenes(fromOffsets: IndexSet, toOffset: Int) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              ShowTimelineEngine.safeMove(in: &show.scenes, fromOffsets: fromOffsets, toOffset: toOffset) else {
            return
        }

        pushUndoSnapshot()
        working.play.show = show
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    @discardableResult
    func removeScene(id: String) -> Result<Void, ShowOperationError> {
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.removeScene(id: id, in: &working)
        } catch let opError as ShowOperationError {
            recordOperationError(opError)
            return .failure(opError)
        } catch {
            let fallback = ShowOperationError.sceneNotFound(id)
            recordOperationError(fallback)
            return .failure(fallback)
        }

        if isPlaying {
            pause()
        }
        pushUndoSnapshot(timeline: isTimelinePreviewActive)
        document = working
        lastOperationError = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return .success(())
    }

    func timelineUsageCount(forSceneID sceneID: String) -> Int {
        guard let show = document.play.show else { return 0 }
        return ShowTimelineEngine.usageCount(ofSceneID: sceneID, in: show)
    }

    // MARK: - Timeline Clip Commands (by ID)

    /// Pauses active timeline playback and opens a single-gesture undo group for continuous timeline edits.
    func beginTimelineEdit() {
        if isPlaying {
            pause()
        }
        beginUndoGroup(timeline: true)
    }

    /// Closes the single-gesture undo group opened by `beginTimelineEdit()` and flushes recovery if edited.
    func endTimelineEdit() {
        endUndoGroup()
    }

    @discardableResult
    func appendClip(
        sceneID: String,
        durationTicks: Int64 = ShowTime.defaultClipDurationTicks,
        sourceStartTicks: Int64 = 0
    ) -> ShowClip? {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        let clip: ShowClip
        do {
            clip = try ShowTimelineEngine.appendClip(
                sceneID: sceneID,
                durationTicks: durationTicks,
                sourceStartTicks: sourceStartTicks,
                in: &working
            )
        } catch {
            recordOperationError(error)
            return nil
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return clip
    }

    @discardableResult
    func moveClip(id: String, toIndex destinationIndex: Int) -> Bool {
        if isPlaying {
            pause()
        }
        if let sourceIndex = clips.firstIndex(where: { $0.id == id }), sourceIndex == destinationIndex {
            lastOperationError = nil
            return true
        }
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.moveClip(id: id, toIndex: destinationIndex, in: &working)
        } catch {
            recordOperationError(error)
            return false
        }

        guard working != document else {
            lastOperationError = nil
            return true
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return true
    }

    @discardableResult
    func trimClip(
        id: String,
        sourceStartTicks: Int64? = nil,
        durationTicks: Int64,
        recordUndo: Bool = true
    ) -> Bool {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.trimClip(
                id: id,
                sourceStartTicks: sourceStartTicks,
                durationTicks: durationTicks,
                in: &working
            )
        } catch {
            recordOperationError(error)
            return false
        }

        guard working != document else {
            lastOperationError = nil
            return true
        }

        if recordUndo {
            pushUndoSnapshot(timeline: true)
        }
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: recordUndo,
            forceVideoSeek: isTimelinePreviewActive
        )
        return true
    }

    @discardableResult
    func splitClipAtPlayhead() -> (left: ShowClip, right: ShowClip)? {
        switch splitClip(atTicks: playheadTicks) {
        case .success(let pair):
            return pair
        case .failure:
            return nil
        }
    }

    @discardableResult
    func splitClip(atTicks ticks: Int64) -> Result<(left: ShowClip, right: ShowClip), ShowOperationError> {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        let pair: (left: ShowClip, right: ShowClip)
        do {
            pair = try ShowTimelineEngine.splitClip(at: ticks, in: &working)
        } catch let opError as ShowOperationError {
            recordOperationError(opError)
            return .failure(opError)
        } catch {
            let fallback = ShowOperationError.splitOutOfBounds(ticks: ticks)
            recordOperationError(fallback)
            return .failure(fallback)
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return .success(pair)
    }

    @discardableResult
    func duplicateClip(id: String) -> ShowClip? {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        let copy: ShowClip
        do {
            copy = try ShowTimelineEngine.duplicateClip(id: id, in: &working)
        } catch {
            recordOperationError(error)
            return nil
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return copy
    }

    @discardableResult
    func removeClip(id: String) -> Bool {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        do {
            try ShowTimelineEngine.removeClip(id: id, in: &working)
        } catch {
            recordOperationError(error)
            return false
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return true
    }

    @discardableResult
    func makeClipUnique(id: String, newSceneName: String? = nil) -> (scene: ShowScene, clip: ShowClip)? {
        if isPlaying {
            pause()
        }
        var working = Self.synchronizedSnapshot(document)
        let result: (clip: ShowClip, scene: ShowScene)
        do {
            result = try ShowTimelineEngine.makeClipUnique(
                clipID: id,
                newSceneName: newSceneName,
                in: &working
            )
        } catch {
            recordOperationError(error)
            return nil
        }

        pushUndoSnapshot(timeline: true)
        document = working
        lastOperationError = nil
        commitDocumentMutation(
            syncShowFromActiveBank: false,
            scheduleImmediateRecovery: true,
            forceVideoSeek: isTimelinePreviewActive
        )
        return (scene: result.scene, clip: result.clip)
    }

    @discardableResult
    func openSceneForClip(id: String) -> ShowScene? {
        guard let clip = clips.first(where: { $0.id == id }) else {
            recordOperationError(ShowOperationError.clipNotFound(id))
            return nil
        }
        let savedTicks = playheadTicks
        setEditingReturnTicks(savedTicks)
        guard recallScene(id: clip.sceneID) else {
            setEditingReturnTicks(nil)
            return nil
        }
        return activeScene
    }

    func returnToTimeline(atTicks ticks: Int64? = nil) {
        let targetTicks = ticks ?? editingReturnTicks ?? playheadTicks
        if isRemote {
            guard canEditRemote else { return }
            setEditingReturnTicks(nil)
            if clips.isEmpty {
                setPlayheadTicks(0)
                setIsTimelinePreviewActive(false)
                remoteLastTimelinePreviewActive = false
                refreshPresentationAndMedia(forceVideoSeek: false)
                sendRemoteCommand(["type": "timelinePreview", "active": false])
                return
            }
            let clamped = min(max(Int64(0), targetTicks), totalTimelineTicks)
            setPlayheadTicks(clamped)
            setIsTimelinePreviewActive(true)
            remoteLastTimelinePreviewActive = true
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteCommand(["type": "seek", "ticks": Int(clamped), "clearReturnTicks": true])
            return
        }
        setEditingReturnTicks(nil)
        if clips.isEmpty {
            setPlayheadTicks(0)
            setIsTimelinePreviewActive(false)
            refreshPresentationAndMedia(forceVideoSeek: false)
            return
        }
        seek(toTicks: targetTicks)
    }

    // MARK: - Transport & Synchronized Clock (Strictly Transient)

    func play() {
        guard !clips.isEmpty else { return }
        let total = totalTimelineTicks
        guard total > 0 else { return }
        if isRemote {
            guard canEditRemote else { return }
            if playheadTicks >= total {
                setPlayheadTicks(0)
            }
            setIsTimelinePreviewActive(true)
            remoteLastTimelinePreviewActive = true
            setIsPlaying(true)
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteCommand(["type": "playing", "on": true])
            return
        }

        if playheadTicks >= total {
            setPlayheadTicks(0)
        }

        let startHostTime = CACurrentMediaTime()
        setIsTimelinePreviewActive(true)
        setIsPlaying(true)
        lastClockHostTime = startHostTime
        refreshPresentationAndMedia(forceVideoSeek: true, anchorHostTime: startHostTime)
        syncTimelineAudio(play: true, atTicks: playheadTicks)
        startPlaybackTimer(anchorHostTime: startHostTime)
    }

    func pause() {
        if isRemote {
            guard canEditRemote else { return }
            if isPlaying {
                setIsPlaying(false)
                sendRemoteCommand(["type": "playing", "on": false])
            }
            return
        }
        stopPlaybackTimer()
        let wasPlaying = isPlaying
        setIsPlaying(false)
        syncTimelineAudio(play: false, atTicks: playheadTicks)

        if isTimelinePreviewActive {
            videoPool?.setPlaying(false)
            if let resolved = activeTimelinePosition {
                renderClock.syncTimeline(
                    mediaSeconds: resolved.mediaSourceSeconds,
                    isPlaying: false,
                    remainingClipSeconds: resolved.remainingClipSeconds
                )
            }
        } else if wasPlaying {
            refreshPresentationAndMedia(forceVideoSeek: false)
        }
    }

    func togglePlayback() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func restartTimeline() {
        seek(toTicks: 0)
    }

    func setLooping(_ looping: Bool) {
        if isRemote {
            guard canEditRemote else { return }
            setIsLooping(looping)
            sendRemoteCommand(["type": "loop", "on": looping])
            return
        }
        setIsLooping(looping)
        if isTimelinePreviewActive, let resolved = activeTimelinePosition {
            preloadUpcomingTimelineClip(after: resolved)
        }
    }

    func toggleLooping() {
        setLooping(!isLooping)
    }

    func enterTimelinePreview() {
        if isRemote {
            guard canEditRemote else { return }
            guard !clips.isEmpty else {
                setIsTimelinePreviewActive(false)
                remoteLastTimelinePreviewActive = false
                refreshPresentationAndMedia(forceVideoSeek: false)
                sendRemoteCommand(["type": "timelinePreview", "active": false])
                return
            }
            let clamped = min(max(Int64(0), playheadTicks), totalTimelineTicks)
            setPlayheadTicks(clamped)
            setIsTimelinePreviewActive(true)
            remoteLastTimelinePreviewActive = true
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteCommand(["type": "timelinePreview", "active": true])
            return
        }
        guard !clips.isEmpty else {
            setIsTimelinePreviewActive(false)
            refreshPresentationAndMedia(forceVideoSeek: false)
            return
        }
        let clamped = min(max(Int64(0), playheadTicks), totalTimelineTicks)
        setPlayheadTicks(clamped)
        setIsTimelinePreviewActive(true)
        refreshPresentationAndMedia(forceVideoSeek: true)
    }

    func exitTimelinePreview() {
        if isRemote {
            guard canEditRemote else { return }
            setIsPlaying(false)
            setIsTimelinePreviewActive(false)
            remoteLastTimelinePreviewActive = false
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteCommand(["type": "timelinePreview", "active": false])
            return
        }
        if isPlaying {
            pause()
        }
        setIsTimelinePreviewActive(false)
        lastResolvedClipID = nil
        refreshPresentationAndMedia(forceVideoSeek: false)
    }

    func seek(toTicks ticks: Int64) {
        let total = totalTimelineTicks
        if isRemote {
            guard canEditRemote else { return }
            guard !clips.isEmpty, total > 0 else {
                setIsPlaying(false)
                setPlayheadTicks(0)
                setIsTimelinePreviewActive(false)
                remoteLastTimelinePreviewActive = false
                refreshPresentationAndMedia(forceVideoSeek: false)
                sendRemoteCommand(["type": "timelinePreview", "active": false])
                return
            }
            let clamped = min(max(Int64(0), ticks), total)
            setPlayheadTicks(clamped)
            setIsTimelinePreviewActive(true)
            remoteLastTimelinePreviewActive = true
            refreshPresentationAndMedia(forceVideoSeek: false)
            sendRemoteCommand(["type": "seek", "ticks": Int(clamped)])
            return
        }
        guard !clips.isEmpty, total > 0 else {
            if isPlaying {
                pause()
            }
            setPlayheadTicks(0)
            setIsTimelinePreviewActive(false)
            refreshPresentationAndMedia(forceVideoSeek: false)
            return
        }

        let now = CACurrentMediaTime()
        let clamped = min(max(Int64(0), ticks), total)
        setPlayheadTicks(clamped)
        setIsTimelinePreviewActive(true)
        if isPlaying {
            lastClockHostTime = now
        }
        refreshPresentationAndMedia(forceVideoSeek: true, anchorHostTime: now)
        syncTimelineAudio(play: isPlaying, atTicks: clamped)
    }

    func stepClock(deltaTicks: Int64, hostTime: CFTimeInterval = CACurrentMediaTime()) {
        guard deltaTicks > 0 else { return }
        let total = totalTimelineTicks
        guard !clips.isEmpty, total > 0 else {
            pause()
            setPlayheadTicks(0)
            setIsTimelinePreviewActive(false)
            refreshPresentationAndMedia(forceVideoSeek: false, anchorHostTime: hostTime)
            return
        }

        let previousTicks = playheadTicks
        let previousClipID = activeTimelinePosition?.clip.id ?? lastResolvedClipID
        let advanced = ShowTimelineEngine.advancePlayhead(
            currentTicks: previousTicks,
            deltaTicks: deltaTicks,
            totalDurationTicks: total,
            isLooping: isLooping
        )
        let didWrap = isLooping && (advanced.ticks < previousTicks || deltaTicks >= total)

        setPlayheadTicks(advanced.ticks)
        setIsTimelinePreviewActive(true)

        if advanced.reachedEnd {
            stopPlaybackTimer()
            setIsPlaying(false)
        }
        guard let resolved = activeTimelinePosition else { return }
        if advanced.reachedEnd || didWrap || resolved.clip.id != previousClipID {
            refreshPresentationAndMedia(forceVideoSeek: true, anchorHostTime: hostTime)
            if advanced.reachedEnd {
                syncTimelineAudio(play: false, atTicks: advanced.ticks)
            } else if didWrap {
                syncTimelineAudio(play: isPlaying, atTicks: advanced.ticks)
            }
            return
        }

        // Re-evaluate live parameter automation curves if the active clip has any lanes.
        if !resolved.clip.paramLanes.isEmpty {
            let nextPresented = ShowTimelineEngine.presentationDocument(
                from: document,
                at: advanced.ticks,
                useTimeline: true
            )
            setPresentationDocument(nextPresented)
        }

        // Within one clip its scene and geometry stay the same. Advance only the clocks.
        videoPool?.seekAll(toSeconds: resolved.mediaSourceSeconds, onlyIfDriftExceeds: 0.12)
        lastResolvedClipID = resolved.clip.id
        lastResolvedMediaSourceTicks = resolved.mediaSourceTicks
        renderClock.syncTimeline(
            mediaSeconds: resolved.mediaSourceSeconds,
            isPlaying: isPlaying && !resolved.isHoldingLastFrame,
            remainingClipSeconds: resolved.remainingClipSeconds,
            hostTime: hostTime
        )
    }

    func handlePlaybackInterruption() {
        if isPlaying {
            pause()
        } else if isTimelinePreviewActive {
            videoPool?.setPlaying(false)
        }
    }

    // MARK: - Scene/Slot-Safe Video Import & Active Slot Adjustments

    func importVideo(
        from url: URL,
        targetSceneID: String,
        targetSlotID: String,
        completion: ((Result<VideoImportSuccess, VideoImportError>) -> Void)? = nil
    ) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let result = await self.importVideoAsync(
                from: url,
                targetSceneID: targetSceneID,
                targetSlotID: targetSlotID
            )
            completion?(result)
        }
    }

    @discardableResult
    func importVideoAsync(
        from url: URL,
        targetSceneID: String,
        targetSlotID: String
    ) async -> Result<VideoImportSuccess, VideoImportError> {
        let store = mediaStore
        let copyResult: Result<VisualInput, Error> = await Task.detached(priority: .userInitiated) {
            do {
                return .success(try store.importVideo(from: url))
            } catch {
                return .failure(error)
            }
        }.value

        switch copyResult {
        case .success(let imported):
            let applied = setSlotInput(
                imported,
                sceneID: targetSceneID,
                slotID: targetSlotID
            )
            if applied {
                let success = VideoImportSuccess(
                    input: imported,
                    sceneID: targetSceneID,
                    slotID: targetSlotID
                )
                setLastVideoImportResult(.success(success))
                lastOperationError = nil
                statusMessage = "Loaded video \(imported.name)"
                return .success(success)
            } else {
                let failure = VideoImportError.targetSlotMissing(
                    sceneID: targetSceneID,
                    slotID: targetSlotID,
                    importedInput: imported
                )
                setLastVideoImportResult(.failure(failure))
                lastOperationError = failure.localizedDescription
                statusMessage = "Imported \(imported.name), but target slot was removed"
                return .failure(failure)
            }

        case .failure(let error):
            let failure = VideoImportError.copyFailed(error.localizedDescription)
            setLastVideoImportResult(.failure(failure))
            lastOperationError = failure.localizedDescription
            statusMessage = failure.localizedDescription
            return .failure(failure)
        }
    }

    @discardableResult
    func setSlotInput(_ input: VisualInput, sceneID: String, slotID: String) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let sceneIndex = show.scenes.firstIndex(where: { $0.id == sceneID }),
              let slotIndex = show.scenes[sceneIndex].slots.firstIndex(where: { $0.slotID == slotID }) else {
            return false
        }

        pushUndoSnapshot()
        show.scenes[sceneIndex].slots[slotIndex].input = input
        working.play.show = show
        ShowTimelineEngine.synchronizeActiveBankFromShow(&working.play)
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func duplicateSlot(id: String) -> VisualSlot? {
        var working = Self.synchronizedSnapshot(document)
        guard let copy = ShowTimelineEngine.duplicateSlot(id: id, in: &working.play) else {
            return nil
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return copy
    }

    func resetActiveSlotAdjustments() {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        let idx = activeSlotIndex
        document.play.slots[idx].cropRect = .unit
        document.play.slots[idx].opacity = 1.0
        document.play.slots[idx].maskWarpIDs = []
        document.play.slots[idx].maskInverse = false
        document.play.slots[idx].fillViewEnabled = false
        document.play.slots[idx].borderGlowEnabled = false
        document.play.slots[idx].adjustParams = .default
        document.play.slots[idx].fxStack = []
        document.play.slots[idx].fxCropSplitIndex = 0
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func setActiveSlotFillView(_ enabled: Bool) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fillViewEnabled != enabled else { return }
        pushUndoSnapshot()
        document.play.slots[idx].fillViewEnabled = enabled
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func setActiveSlotMaskInverse(_ inverse: Bool) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].maskInverse != inverse else { return }
        pushUndoSnapshot()
        document.play.slots[idx].maskInverse = inverse
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func toggleMaskWarpInActiveSlot(_ warpID: String) {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        let idx = activeSlotIndex
        if let existing = document.play.slots[idx].maskWarpIDs.firstIndex(of: warpID) {
            document.play.slots[idx].maskWarpIDs.remove(at: existing)
        } else {
            document.play.slots[idx].maskWarpIDs.append(warpID)
        }
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    // MARK: - Internal Transport & Error Helpers

    internal func clampTransportToTimeline() {
        if clips.isEmpty {
            setPlayheadTicks(0)
            setIsTimelinePreviewActive(false)
            setEditingReturnTicks(nil)
            lastResolvedClipID = nil
            lastResolvedMediaSourceTicks = nil
            return
        }
        let total = totalTimelineTicks
        if playheadTicks > total {
            setPlayheadTicks(total)
        } else if playheadTicks < 0 {
            setPlayheadTicks(0)
        }
        if let returnTicks = editingReturnTicks {
            setEditingReturnTicks(min(max(Int64(0), returnTicks), total))
        }
    }

    internal func resetTransportToStart(exitTimelinePreview: Bool) {
        setPlayheadTicks(0)
        setEditingReturnTicks(nil)
        lastResolvedClipID = nil
        lastResolvedMediaSourceTicks = nil
        if exitTimelinePreview || clips.isEmpty {
            setIsTimelinePreviewActive(false)
        }
    }

    private func startPlaybackTimer(anchorHostTime: CFTimeInterval = CACurrentMediaTime()) {
        stopPlaybackTimer()
        lastClockHostTime = anchorHostTime
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handlePlaybackTimerTick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        playbackTimer = timer
    }

    private func stopPlaybackTimer() {
        playbackTimer?.invalidate()
        playbackTimer = nil
        lastClockHostTime = nil
    }

    private func handlePlaybackTimerTick() {
        guard isPlaying else {
            stopPlaybackTimer()
            return
        }
        let now = CACurrentMediaTime()
        let previous = lastClockHostTime ?? now
        let rawDelta = max(0.0, now - previous)
        if rawDelta > 0.25 {
            // Avoid giant jumps after a UI/debugger stall; re-anchor to now.
            let deltaTicks = Int64(floor(0.25 * Double(ShowTime.ticksPerSecond)))
            lastClockHostTime = now
            if deltaTicks > 0 {
                stepClock(deltaTicks: deltaTicks, hostTime: now)
            }
            return
        }
        let deltaTicks = Int64(floor(rawDelta * Double(ShowTime.ticksPerSecond)))
        guard deltaTicks > 0 else { return }
        // Advance anchor by the exact consumed ticks so fractional sub-tick remainders accumulate with zero drift.
        let nextAnchor = previous + ShowTime.seconds(for: deltaTicks)
        lastClockHostTime = nextAnchor
        stepClock(deltaTicks: deltaTicks, hostTime: nextAnchor)
    }

    private func recordOperationError(_ error: Error) {
        let message = error.localizedDescription
        lastOperationError = message
        statusMessage = message
    }
}
