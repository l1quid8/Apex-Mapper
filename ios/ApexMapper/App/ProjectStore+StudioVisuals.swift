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

    func cycleShader(by offset: Int) {
        let choices = StarterShaderID.allCases
        let current = choices.firstIndex { $0.rawValue == activeSlot?.input.name } ?? (offset > 0 ? -1 : 0)
        setActiveShader(choices[(current + offset + choices.count) % choices.count])
    }
}
