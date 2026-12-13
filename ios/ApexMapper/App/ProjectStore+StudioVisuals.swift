import ApexCore
import ApexMedia

@MainActor
extension ProjectStore {
    func setAssignedShapes(_ ids: Set<String>) {
        guard let slot = activeSlot, slot.assignedIDs(in: document.mapping.warpViews) != ids else { return }
        pushUndoSnapshot()
        let ordered = document.mapping.warpViews.map(\.warpID).filter(ids.contains)
        document.play.slots[activeSlotIndex].assignShapes(ordered)
        commitDocumentMutation(scheduleImmediateRecovery: true)
    }

    func shiftVisual(by offset: Int) {
        let index = activeSlotIndex
        let target = index + offset
        guard document.play.slots.indices.contains(target) else { return }
        pushUndoSnapshot()
        document.play.slots.swapAt(index, target)
        document.play.activeSlotIndex = target
        commitDocumentMutation(scheduleImmediateRecovery: true)
    }

    func toggleVisualOpacity() {
        guard var slot = activeSlot else { return }
        pushUndoSnapshot()
        if slot.opacity > 0 {
            slot.extraFields["apexPreviousOpacity"] = .number(slot.opacity)
            slot.opacity = 0
        } else if case .number(let value) = slot.extraFields.removeValue(forKey: "apexPreviousOpacity") {
            slot.opacity = min(max(value, 0.01), 1)
        } else {
            slot.opacity = 1
        }
        document.play.slots[activeSlotIndex] = slot
        commitDocumentMutation(scheduleImmediateRecovery: true)
    }

    func cycleShader(by offset: Int) {
        let choices = StarterShaderID.allCases
        let current = choices.firstIndex { $0.rawValue == activeSlot?.input.name } ?? (offset > 0 ? -1 : 0)
        setActiveShader(choices[(current + offset + choices.count) % choices.count])
    }
}
