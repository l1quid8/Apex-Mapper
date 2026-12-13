import Foundation

/// Value-typed editing and playback session coordinating a `MappingDocument`, undo/redo history,
/// scene bank synchronization, and transient timeline transport state.
public struct ShowSession: Equatable, Sendable {
    private struct Snapshot: Equatable, Sendable {
        let document: MappingDocument
        let selectedWarpID: String?
    }

    public private(set) var document: MappingDocument
    public var selectedWarpID: String?
    public private(set) var playheadTicks: Int64
    public private(set) var isPlaying: Bool
    public var isLooping: Bool
    public var isTimelinePreviewActive: Bool
    public var maxUndoDepth: Int

    private var undoStack: [Snapshot]
    private var redoStack: [Snapshot]
    private var undoGroupDepth: Int
    private var undoGroupCapturedSnapshot: Bool

    public init(
        document: MappingDocument,
        selectedWarpID: String? = nil,
        isLooping: Bool = false,
        maxUndoDepth: Int = 100
    ) {
        self.document = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
        self.selectedWarpID = selectedWarpID
        self.playheadTicks = 0
        self.isPlaying = false
        self.isLooping = isLooping
        self.isTimelinePreviewActive = false
        self.maxUndoDepth = max(1, maxUndoDepth)
        self.undoStack = []
        self.redoStack = []
        self.undoGroupDepth = 0
        self.undoGroupCapturedSnapshot = false
    }

    // MARK: - Derived State

    public var canUndo: Bool {
        !undoStack.isEmpty
    }

    public var canRedo: Bool {
        !redoStack.isEmpty
    }

    public var show: ShowSection {
        document.play.show ?? ShowTimelineEngine.makeDefaultShow(from: document.play)
    }

    public var scenes: [ShowScene] {
        show.scenes
    }

    public var clips: [ShowClip] {
        show.clips
    }

    public var activeSceneID: String {
        show.activeSceneID
    }

    public var activeScene: ShowScene? {
        show.scenes.first(where: { $0.id == show.activeSceneID })
    }

    public var totalTimelineTicks: Int64 {
        ShowTimelineEngine.safeTotalDurationTicks(for: clips)
    }

    public var activeTimelinePosition: ResolvedTimelinePosition? {
        ShowTimelineEngine.resolve(ticks: playheadTicks, in: show)
    }

    public var presentationDocument: MappingDocument {
        ShowTimelineEngine.presentationDocument(
            from: document,
            at: playheadTicks,
            useTimeline: isPlaying || isTimelinePreviewActive
        )
    }

    // MARK: - Undo / Redo

    public mutating func pushUndoSnapshot() {
        if undoGroupDepth > 0 {
            if undoGroupCapturedSnapshot {
                return
            }
            undoGroupCapturedSnapshot = true
        }
        let snapshot = Snapshot(document: document, selectedWarpID: selectedWarpID)
        undoStack.append(snapshot)
        let limit = max(1, maxUndoDepth)
        if undoStack.count > limit {
            undoStack.removeFirst(undoStack.count - limit)
        }
        redoStack.removeAll()
    }

    public mutating func beginUndoGroup() {
        if undoGroupDepth == 0 {
            undoGroupCapturedSnapshot = false
        }
        undoGroupDepth += 1
    }

    public mutating func endUndoGroup() {
        if undoGroupDepth > 0 {
            undoGroupDepth -= 1
        }
        if undoGroupDepth == 0 {
            undoGroupCapturedSnapshot = false
        }
    }

    public mutating func beginTimelineEdit() {
        isPlaying = false
        beginUndoGroup()
    }

    public mutating func endTimelineEdit() {
        endUndoGroup()
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = undoStack.popLast() else { return false }
        undoGroupDepth = 0
        undoGroupCapturedSnapshot = false
        redoStack.append(Snapshot(document: document, selectedWarpID: selectedWarpID))
        document = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: previous.document)
        selectedWarpID = previous.selectedWarpID
        isPlaying = false
        clampPlayheadAndPreview()
        return true
    }

    @discardableResult
    public mutating func redo() -> Bool {
        guard let next = redoStack.popLast() else { return false }
        undoGroupDepth = 0
        undoGroupCapturedSnapshot = false
        undoStack.append(Snapshot(document: document, selectedWarpID: selectedWarpID))
        document = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: next.document)
        selectedWarpID = next.selectedWarpID
        isPlaying = false
        clampPlayheadAndPreview()
        return true
    }

    // MARK: - Document & Mapping Mutations

    public mutating func replaceDocument(
        _ newDocument: MappingDocument,
        selectedWarpID: String? = nil,
        recordUndo: Bool = true
    ) {
        if recordUndo {
            pushUndoSnapshot()
        }
        document = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: newDocument)
        self.selectedWarpID = selectedWarpID
        isPlaying = false
        clampPlayheadAndPreview()
    }

    public mutating func mutateActiveBank(
        recordUndo: Bool = true,
        _ mutate: (inout PlaySection) throws -> Void
    ) rethrows {
        var updatedPlay = document.play
        try mutate(&updatedPlay)
        if recordUndo {
            pushUndoSnapshot()
        }
        document.play = updatedPlay
        ShowTimelineEngine.synchronizeShowFromActiveBank(&document.play)
        isPlaying = false
        isTimelinePreviewActive = false
    }

    public mutating func mutateMapping(
        recordUndo: Bool = true,
        _ mutate: (inout MappingSection) throws -> Void
    ) rethrows {
        var updatedMapping = document.mapping
        try mutate(&updatedMapping)
        if recordUndo {
            pushUndoSnapshot()
        }
        document.mapping = updatedMapping
    }

    @discardableResult
    public mutating func deleteWarp(id warpID: String) -> Bool {
        guard document.mapping.warpViews.contains(where: { $0.warpID == warpID }) else {
            return false
        }
        pushUndoSnapshot()
        document.mapping.warpViews.removeAll { $0.warpID == warpID }
        ShowTimelineEngine.removeWarpReferences(warpID: warpID, in: &document)
        if selectedWarpID == warpID {
            selectedWarpID = document.mapping.warpViews.first?.warpID
        }
        return true
    }

    // MARK: - Layer, Effect & Slot Commands

    @discardableResult
    public mutating func moveWarp(id warpID: String, toIndex destinationIndex: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveWarp(id: warpID, toIndex: destinationIndex, in: &working) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        return true
    }

    @discardableResult
    public mutating func moveWarps(fromOffsets: IndexSet, toOffset: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveWarps(fromOffsets: fromOffsets, toOffset: toOffset, in: &working) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        return true
    }

    @discardableResult
    public mutating func moveFXWithinSameSide(
        slotID: String? = nil,
        from sourceIndex: Int,
        to destinationIndex: Int
    ) -> Bool {
        var working = document
        let targetIndex: Int?
        if let slotID {
            targetIndex = working.play.slots.firstIndex(where: { $0.slotID == slotID })
        } else {
            targetIndex = working.play.slots.isEmpty
                ? nil
                : min(max(working.play.activeSlotIndex, 0), working.play.slots.count - 1)
        }
        guard let idx = targetIndex,
              ShowTimelineEngine.moveFXWithinSameSide(
                in: &working.play.slots[idx],
                from: sourceIndex,
                to: destinationIndex
              ) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        ShowTimelineEngine.synchronizeShowFromActiveBank(&document.play)
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    @discardableResult
    public mutating func moveFX(
        slotID: String? = nil,
        fromLocalIndex sourceLocal: Int,
        toLocalIndex destinationLocal: Int,
        preCrop: Bool
    ) -> Bool {
        var working = document
        let targetIndex: Int?
        if let slotID {
            targetIndex = working.play.slots.firstIndex(where: { $0.slotID == slotID })
        } else {
            targetIndex = working.play.slots.isEmpty
                ? nil
                : min(max(working.play.activeSlotIndex, 0), working.play.slots.count - 1)
        }
        guard let idx = targetIndex,
              ShowTimelineEngine.moveFX(
                in: &working.play.slots[idx],
                fromLocalIndex: sourceLocal,
                toLocalIndex: destinationLocal,
                preCrop: preCrop
              ) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        ShowTimelineEngine.synchronizeShowFromActiveBank(&document.play)
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    @discardableResult
    public mutating func moveSlot(id slotID: String, toIndex destinationIndex: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveSlot(id: slotID, toIndex: destinationIndex, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    @discardableResult
    public mutating func moveSlots(fromOffsets: IndexSet, toOffset: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveSlots(fromOffsets: fromOffsets, toOffset: toOffset, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    @discardableResult
    public mutating func duplicateSlot(id slotID: String, newID: String = UUID().uuidString) -> VisualSlot? {
        var working = document
        guard let copy = ShowTimelineEngine.duplicateSlot(id: slotID, newID: newID, in: &working.play) else {
            return nil
        }
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return copy
    }

    @discardableResult
    public mutating func setSlotVisibility(id slotID: String, isVisible: Bool) -> Bool {
        var working = document
        guard ShowTimelineEngine.setSlotVisibility(id: slotID, isVisible: isVisible, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    @discardableResult
    public mutating func toggleSlotVisibility(id slotID: String) -> Bool {
        var working = document
        guard ShowTimelineEngine.toggleSlotVisibility(id: slotID, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return true
    }

    // MARK: - Scene Commands

    @discardableResult
    public mutating func captureScene(
        name: String? = nil,
        color: String? = nil,
        id: String = UUID().uuidString,
        activate: Bool = true
    ) throws -> ShowScene {
        var working = document
        let scene = try ShowTimelineEngine.captureScene(
            name: name,
            color: color,
            id: id,
            activate: activate,
            in: &working
        )
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return scene
    }

    @discardableResult
    public mutating func recallScene(id sceneID: String) throws -> ShowScene {
        var working = document
        let scene = try ShowTimelineEngine.recallScene(id: sceneID, in: &working)
        pushUndoSnapshot()
        document = working
        isPlaying = false
        isTimelinePreviewActive = false
        return scene
    }

    @discardableResult
    public mutating func updateScene(
        id sceneID: String,
        name: String? = nil,
        color: String? = nil
    ) throws -> ShowScene {
        var working = document
        let updated = try ShowTimelineEngine.updateScene(
            id: sceneID,
            name: name,
            color: color,
            in: &working
        )
        if working != document {
            pushUndoSnapshot()
            document = working
        }
        return updated
    }

    @discardableResult
    public mutating func duplicateScene(
        id sceneID: String,
        newID: String = UUID().uuidString,
        name: String? = nil,
        color: String? = nil,
        activate: Bool = false
    ) throws -> ShowScene {
        var working = document
        let copy = try ShowTimelineEngine.duplicateScene(
            id: sceneID,
            newID: newID,
            name: name,
            color: color,
            activate: activate,
            in: &working
        )
        pushUndoSnapshot()
        document = working
        if activate {
            isPlaying = false
            isTimelinePreviewActive = false
        }
        return copy
    }

    public mutating func moveScene(id sceneID: String, toIndex destinationIndex: Int) throws {
        var working = document
        try ShowTimelineEngine.moveScene(id: sceneID, toIndex: destinationIndex, in: &working)
        if working != document {
            pushUndoSnapshot()
            document = working
        }
    }

    public mutating func removeScene(id sceneID: String) throws {
        var working = document
        try ShowTimelineEngine.removeScene(id: sceneID, in: &working)
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
    }

    // MARK: - Timeline Clip Commands

    @discardableResult
    public mutating func appendClip(
        sceneID: String,
        durationTicks: Int64 = ShowTime.defaultClipDurationTicks,
        sourceStartTicks: Int64 = 0,
        id: String = UUID().uuidString
    ) throws -> ShowClip {
        var working = document
        let clip = try ShowTimelineEngine.appendClip(
            sceneID: sceneID,
            durationTicks: durationTicks,
            sourceStartTicks: sourceStartTicks,
            id: id,
            in: &working
        )
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
        return clip
    }

    public mutating func moveClip(id clipID: String, toIndex destinationIndex: Int) throws {
        var working = document
        try ShowTimelineEngine.moveClip(id: clipID, toIndex: destinationIndex, in: &working)
        isPlaying = false
        if working != document {
            pushUndoSnapshot()
            document = working
        }
        clampPlayheadAndPreview()
    }

    @discardableResult
    public mutating func trimClip(
        id clipID: String,
        sourceStartTicks: Int64? = nil,
        durationTicks: Int64? = nil
    ) throws -> ShowClip {
        var working = document
        let trimmed = try ShowTimelineEngine.trimClip(
            id: clipID,
            sourceStartTicks: sourceStartTicks,
            durationTicks: durationTicks,
            in: &working
        )
        isPlaying = false
        if working != document {
            pushUndoSnapshot()
            document = working
        }
        clampPlayheadAndPreview()
        return trimmed
    }

    @discardableResult
    public mutating func splitClip(
        at timelineTicks: Int64,
        rightClipID: String = UUID().uuidString
    ) throws -> (left: ShowClip, right: ShowClip) {
        var working = document
        let split = try ShowTimelineEngine.splitClip(
            at: timelineTicks,
            rightClipID: rightClipID,
            in: &working
        )
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
        return split
    }

    @discardableResult
    public mutating func duplicateClip(
        id clipID: String,
        newID: String = UUID().uuidString
    ) throws -> ShowClip {
        var working = document
        let copy = try ShowTimelineEngine.duplicateClip(id: clipID, newID: newID, in: &working)
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
        return copy
    }

    @discardableResult
    public mutating func removeClip(id clipID: String) throws -> ShowClip {
        var working = document
        let removed = try ShowTimelineEngine.removeClip(id: clipID, in: &working)
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
        return removed
    }

    @discardableResult
    public mutating func makeClipUnique(
        clipID: String,
        newSceneName: String? = nil,
        newSceneID: String = UUID().uuidString,
        newSceneColor: String? = nil
    ) throws -> (clip: ShowClip, scene: ShowScene) {
        var working = document
        let result = try ShowTimelineEngine.makeClipUnique(
            clipID: clipID,
            newSceneName: newSceneName,
            newSceneID: newSceneID,
            newSceneColor: newSceneColor,
            in: &working
        )
        pushUndoSnapshot()
        document = working
        isPlaying = false
        clampPlayheadAndPreview()
        return result
    }

    // MARK: - Transport (Transient: Never Writes Undo, Never Mutates Active Bank)

    public mutating func seek(toTicks ticks: Int64) {
        let total = totalTimelineTicks
        playheadTicks = min(max(Int64(0), ticks), total)
        if total > 0 {
            isTimelinePreviewActive = true
        } else {
            isTimelinePreviewActive = false
            isPlaying = false
        }
    }

    public mutating func play() {
        let total = totalTimelineTicks
        guard total > 0 else {
            isPlaying = false
            isTimelinePreviewActive = false
            playheadTicks = 0
            return
        }
        if playheadTicks >= total {
            playheadTicks = 0
        }
        isPlaying = true
        isTimelinePreviewActive = true
    }

    public mutating func pause() {
        isPlaying = false
    }

    public mutating func restartTimeline() {
        playheadTicks = 0
        if totalTimelineTicks > 0 {
            isTimelinePreviewActive = true
        } else {
            isTimelinePreviewActive = false
            isPlaying = false
        }
    }

    @discardableResult
    public mutating func stepClock(deltaTicks: Int64) -> ResolvedTimelinePosition? {
        guard isPlaying else {
            return activeTimelinePosition
        }
        let total = totalTimelineTicks
        guard total > 0 else {
            isPlaying = false
            isTimelinePreviewActive = false
            playheadTicks = 0
            return nil
        }

        let advanced = ShowTimelineEngine.advancePlayhead(
            currentTicks: playheadTicks,
            deltaTicks: deltaTicks,
            totalDurationTicks: total,
            isLooping: isLooping
        )
        playheadTicks = advanced.ticks
        if advanced.reachedEnd && !isLooping {
            isPlaying = false
        }
        return activeTimelinePosition
    }

    // MARK: - Private Helpers

    private mutating func clampPlayheadAndPreview() {
        let total = totalTimelineTicks
        playheadTicks = min(max(Int64(0), playheadTicks), total)
        if total == 0 {
            isTimelinePreviewActive = false
        }
    }
}
