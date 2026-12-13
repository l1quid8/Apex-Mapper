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
        guard document.play.slots.count > 1 else { return }
        pushUndoSnapshot()
        let idx = activeSlotIndex
        document.play.slots.remove(at: idx)
        document.play.activeSlotIndex = min(idx, document.play.slots.count - 1)
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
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
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        let clamped = min(max(intensity, 0.0), 1.0)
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

    // MARK: - Preset (.mapping.json) Import / Export

    func importMappingDocument(from url: URL) {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try PresetLoader.decodeForEditing(from: data)
            pause()
            pushUndoSnapshot()
            document = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: decoded)
            selectedWarpID = document.mapping.warpViews.first?.warpID
            selectedCornerIndex = nil
            activeSnapTarget = nil
            resetTransportToStart(exitTimelinePreview: true)
            lastOperationError = nil
            statusMessage = "Imported \"\(document.name)\" (\(document.mapping.warpViews.count) quads, \(scenes.count) scenes)"
            commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        } catch {
            lastOperationError = error.localizedDescription
            statusMessage = "Preset import failed: \(error.localizedDescription)"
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
