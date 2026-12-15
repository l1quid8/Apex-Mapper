import Foundation
import ApexCore
import ApexMedia

/// Milestone 2 actions: multi-slot switching, live video inputs, per-slot cropRect,
/// split pre-crop / post-crop FX stack, and `.mapping.json` import/export.
@MainActor
extension ProjectStore {
    // MARK: - Slot Management

    func selectSlot(at index: Int) {
        guard document.play.slots.indices.contains(index) else { return }
        guard document.play.activeSlotIndex != index else { return }
        document.play.activeSlotIndex = index
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func addSlot() {
        pushUndoSnapshot()
        let nextNum = document.play.slots.count + 1
        let targetIDs: [String]
        if let selectedWarpID {
            targetIDs = [selectedWarpID]
        } else {
            targetIDs = document.mapping.warpViews.map(\.warpID)
        }
        let slot = VisualSlot(
            slotID: UUID().uuidString,
            name: "Slot \(nextNum)",
            input: VisualInput(kind: .shader, name: StarterShaderID.flowGradient.rawValue),
            cropRect: .unit,
            opacity: 1.0,
            selectedWarpIDs: targetIDs,
            borderGlowEnabled: false
        )
        document.play.slots.append(slot)
        document.play.activeSlotIndex = document.play.slots.count - 1
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func deleteActiveSlot() {
        guard let active = activeSlot else { return }
        _ = removeSlot(id: active.slotID)
    }

    @discardableResult
    func removeSlot(id: String) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.removeSlot(id: id, in: &working.play) != nil else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func duplicateActiveSlot() -> VisualSlot? {
        guard let active = activeSlot else { return nil }
        return duplicateSlot(id: active.slotID)
    }

    @discardableResult
    func moveSlot(id: String, toIndex destinationIndex: Int) -> Bool {
        guard document.play.slots.count > 1 else { return false }
        let targetIndex = min(max(destinationIndex, 0), document.play.slots.count - 1)
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.moveSlot(id: id, toIndex: targetIndex, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func moveSlot(from sourceIndex: Int, to destinationIndex: Int) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.moveSlot(from: sourceIndex, to: destinationIndex, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func moveSlots(fromOffsets: IndexSet, toOffset: Int) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.moveSlots(fromOffsets: fromOffsets, toOffset: toOffset, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func setSlotVisibility(id: String, isVisible: Bool) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.setSlotVisibility(id: id, isVisible: isVisible, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func toggleSlotVisibility(id: String) -> Bool {
        var working = Self.synchronizedSnapshot(document)
        guard ShowTimelineEngine.toggleSlotVisibility(id: id, in: &working.play) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func toggleActiveSlotVisibility() -> Bool {
        guard let active = activeSlot else { return false }
        return toggleSlotVisibility(id: active.slotID)
    }

    // MARK: - Video Sources

    func loadDemoVideoForActiveSlot() {
        guard !document.play.slots.isEmpty else { return }
        do {
            let videoInput = try mediaStore.ensureDemoLoopVideo()
            pushUndoSnapshot()
            document.play.slots[activeSlotIndex].input = videoInput
            lastOperationError = nil
            statusMessage = "Loaded demo video loop"
            commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        } catch {
            lastOperationError = error.localizedDescription
            statusMessage = "Video error: \(error.localizedDescription)"
        }
    }

    func importVideoForActiveSlot(from url: URL) {
        guard let slot = activeSlot else { return }
        importVideo(from: url, targetSceneID: activeSceneID, targetSlotID: slot.slotID)
    }

    // MARK: - Crop Rect

    func setActiveSlotCrop(_ rect: NormalizedRect, recordUndo: Bool = false) {
        guard !document.play.slots.isEmpty else { return }
        if recordUndo {
            pushUndoSnapshot()
        }
        document.play.slots[activeSlotIndex].cropRect = rect.clampedCrop()
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: recordUndo)
    }

    func applyCropPreset(_ preset: NormalizedRect.CropPreset) {
        setActiveSlotCrop(preset.rect, recordUndo: true)
    }

    // MARK: - Split Pre-Crop / Post-Crop FX Stack

    func addFXToActiveSlot(_ kind: PostFXKind, preCrop: Bool = false) {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        let idx = activeSlotIndex
        let item = FXItem.make(kind)
        let split = min(max(document.play.slots[idx].fxCropSplitIndex, 0), document.play.slots[idx].fxStack.count)
        if preCrop {
            document.play.slots[idx].fxStack.insert(item, at: split)
            document.play.slots[idx].fxCropSplitIndex = split + 1
        } else {
            document.play.slots[idx].fxStack.append(item)
            document.play.slots[idx].fxCropSplitIndex = split
        }
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func toggleFXEnabled(at fxIndex: Int) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        pushUndoSnapshot()
        document.play.slots[idx].fxStack[fxIndex].isEnabled.toggle()
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func setFXIntensity(at fxIndex: Int, intensity: Double) {
        guard !document.play.slots.isEmpty, intensity.isFinite else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        let clamped = min(max(intensity, 0.0), 1.0)
        if let existing = document.play.slots[idx].fxStack[fxIndex].params["intensity"],
           abs(existing - clamped) <= 1e-6 {
            return
        }
        document.play.slots[idx].fxStack[fxIndex].params["intensity"] = clamped
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: false)
    }

    func removeFX(at fxIndex: Int) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        pushUndoSnapshot()
        let split = min(max(document.play.slots[idx].fxCropSplitIndex, 0), document.play.slots[idx].fxStack.count)
        document.play.slots[idx].fxStack.remove(at: fxIndex)
        if fxIndex < split {
            document.play.slots[idx].fxCropSplitIndex = max(split - 1, 0)
        } else {
            document.play.slots[idx].fxCropSplitIndex = min(split, document.play.slots[idx].fxStack.count)
        }
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func moveFXAcrossCropBoundary(at fxIndex: Int) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        pushUndoSnapshot()
        let count = document.play.slots[idx].fxStack.count
        let split = min(max(document.play.slots[idx].fxCropSplitIndex, 0), count)
        let item = document.play.slots[idx].fxStack.remove(at: fxIndex)
        if fxIndex < split {
            // Move from pre-crop to first post-crop slot
            let newSplit = max(split - 1, 0)
            document.play.slots[idx].fxStack.insert(item, at: newSplit)
            document.play.slots[idx].fxCropSplitIndex = newSplit
        } else {
            // Move from post-crop to last pre-crop slot
            document.play.slots[idx].fxStack.insert(item, at: split)
            document.play.slots[idx].fxCropSplitIndex = split + 1
        }
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    /// Reorders an effect within the same side of the crop boundary (both pre-crop or both post-crop).
    @discardableResult
    func moveFX(from sourceIndex: Int, to destinationIndex: Int) -> Bool {
        guard !document.play.slots.isEmpty else { return false }
        let idx = activeSlotIndex
        var updatedSlot = document.play.slots[idx]
        guard ShowTimelineEngine.moveFXWithinSameSide(
            in: &updatedSlot,
            from: sourceIndex,
            to: destinationIndex
        ) else {
            return false
        }
        pushUndoSnapshot()
        document.play.slots[idx] = updatedSlot
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    /// Reorders an effect using side-local indices (`0..<preCropFX.count` or `0..<postCropFX.count`).
    @discardableResult
    func moveFX(fromLocalIndex sourceLocal: Int, toLocalIndex destinationLocal: Int, preCrop: Bool) -> Bool {
        guard !document.play.slots.isEmpty else { return false }
        let idx = activeSlotIndex
        var updatedSlot = document.play.slots[idx]
        guard ShowTimelineEngine.moveFX(
            in: &updatedSlot,
            fromLocalIndex: sourceLocal,
            toLocalIndex: destinationLocal,
            preCrop: preCrop
        ) else {
            return false
        }
        pushUndoSnapshot()
        document.play.slots[idx] = updatedSlot
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    /// Reorders effects within either the pre-crop or post-crop list using SwiftUI `IndexSet` + `toOffset`.
    @discardableResult
    func moveFX(fromOffsets: IndexSet, toOffset: Int, preCrop: Bool) -> Bool {
        guard !document.play.slots.isEmpty else { return false }
        let idx = activeSlotIndex
        var updatedSlot = document.play.slots[idx]
        guard ShowTimelineEngine.moveFX(
            in: &updatedSlot,
            fromOffsets: fromOffsets,
            toOffset: toOffset,
            preCrop: preCrop
        ) else {
            return false
        }
        pushUndoSnapshot()
        document.play.slots[idx] = updatedSlot
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
        return true
    }

    // MARK: - Preset (.mapping.json) Import / Export

    @discardableResult
    func importMappingDocument(from url: URL) -> Result<MappingImportSuccess, MappingImportError> {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            let failure = MappingImportError.unreadableFile(error.localizedDescription)
            setLastMappingImportResult(.failure(failure))
            lastOperationError = failure.localizedDescription
            statusMessage = "Preset import failed: \(failure.localizedDescription)"
            return .failure(failure)
        }
        return importMappingDocument(from: data)
    }

    @discardableResult
    func importMappingDocument(from data: Data) -> Result<MappingImportSuccess, MappingImportError> {
        let result = PresetLoader.importDocument(from: data)
        switch result {
        case .success(let imported):
            pause()
            pushUndoSnapshot()
            var nextDocument = imported.document
            let preferredWarpID = nextDocument.mapping.warpViews.first(where: \.isSelected)?.warpID
                ?? nextDocument.mapping.warpViews.first?.warpID
            for idx in nextDocument.mapping.warpViews.indices {
                nextDocument.mapping.warpViews[idx].isSelected = (nextDocument.mapping.warpViews[idx].warpID == preferredWarpID)
            }
            document = nextDocument
            selectedWarpID = preferredWarpID
            selectedCornerIndex = nil
            activeSnapTarget = nil
            resetTransportToStart(exitTimelinePreview: true)
            lastOperationError = nil
            let updatedSuccess = MappingImportSuccess(
                document: nextDocument,
                migratedLegacyShow: imported.migratedLegacyShow,
                warpCount: imported.warpCount,
                sceneCount: imported.sceneCount,
                clipCount: imported.clipCount
            )
            setLastMappingImportResult(.success(updatedSuccess))
            statusMessage = "Imported \"\(document.name)\" (\(imported.warpCount) quads, \(imported.sceneCount) scenes)"
            commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
            // Over-cap files still open. Explain the watermark once.
            if isProjectOverCap {
                paywallReason = .overCapProject
            }
            return .success(updatedSuccess)

        case .failure(let error):
            setLastMappingImportResult(.failure(error))
            lastOperationError = error.localizedDescription
            statusMessage = "Preset import failed: \(error.localizedDescription)"
            return .failure(error)
        }
    }

    func makeExportDocument() -> MappingFileDocument {
        flushRecoverySave()
        var synced = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
        ShowTimelineEngine.synchronizeShowFromActiveBank(&synced.play)
        return MappingFileDocument(document: synced)
    }

    func dismissStatusMessage() {
        statusMessage = nil
    }
}
