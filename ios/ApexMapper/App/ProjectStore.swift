import Foundation
import CoreGraphics
import Metal
import ApexCore
import ApexMedia

/// Editor workspace mode matching `.mapping.json`'s `lastMode`.
enum EditorMode: String, CaseIterable, Identifiable {
    case mapping = "Mapping"
    case play = "Play"

    var id: String { rawValue }
}

/// Shared application state synchronized between the Main editor scene and External Display output scene.
@MainActor
final class ProjectStore: ObservableObject {
    static let shared = ProjectStore()

    @Published var document: MappingDocument
    @Published var editorMode: EditorMode = .mapping
    @Published var selectedWarpID: String?
    @Published var isSnappingEnabled: Bool = true
    @Published var activeSnapTarget: SnapTarget?
    @Published var isExternalDisplayConnected: Bool = false
    @Published var externalDisplayResolution: CGSize?
    /// Runtime-only calibration grid overlay (never persisted to `.mapping.json` or rewound by undo).
    @Published var showsTestPattern: Bool = false
    @Published var statusMessage: String?

    let mediaStore: MediaAssetStore = .shared
    let videoPool: SlotVideoPlaybackPool? = MTLCreateSystemDefaultDevice().map {
        SlotVideoPlaybackPool(device: $0, mediaStore: .shared)
    }

    private var undoStack: [(document: MappingDocument, selectedWarpID: String?)] = []
    private let maxUndoDepth = 30

    var canUndo: Bool { !undoStack.isEmpty }

    init(document: MappingDocument = PresetLoader.makeBuiltIn(.starterCube)) {
        self.document = document
        self.selectedWarpID = document.mapping.warpViews.first?.warpID
    }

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

    func pushUndoSnapshot() {
        undoStack.append((document, selectedWarpID))
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }
    }

    func undo() {
        guard let previous = undoStack.popLast() else { return }
        document = previous.document
        selectedWarpID = previous.selectedWarpID
        activeSnapTarget = nil
    }

    func loadBuiltInPreset(_ preset: PresetLoader.BuiltInPreset) {
        pushUndoSnapshot()
        let next = PresetLoader.makeBuiltIn(preset)
        document = next
        selectedWarpID = next.mapping.warpViews.first?.warpID
        activeSnapTarget = nil
    }

    func selectWarp(_ warpID: String?) {
        selectedWarpID = warpID
        for idx in document.mapping.warpViews.indices {
            document.mapping.warpViews[idx].isSelected = (document.mapping.warpViews[idx].warpID == warpID)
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

        document.mapping.warpViews[warpIdx].points = candidatePoints
        activeSnapTarget = snapResult.target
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
    }

    func endInteractiveDrag() {
        activeSnapTarget = nil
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
    }

    func duplicateSelectedQuad() {
        guard let current = selectedWarp,
              let shifted = QuadDuplicator.duplicatedCopy(
                  of: current.points,
                  canvasRect: document.mapping.canvasRect
              ) else {
            return
        }
        pushUndoSnapshot()
        let newID = UUID().uuidString
        let copy = WarpView(
            warpID: newID,
            kind: current.kind,
            points: shifted,
            cornerRadius: current.cornerRadius,
            isSphere: current.isSphere,
            isVisible: true,
            isSelected: true,
            extraFields: current.extraFields
        )
        document.mapping.warpViews.append(copy)
        if !document.play.slots.isEmpty {
            document.play.slots[activeSlotIndex].selectedWarpIDs.append(newID)
        }
        selectWarp(newID)
    }

    func toggleVisibilityForSelectedQuad() {
        guard let selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == selectedWarpID }) else {
            return
        }
        pushUndoSnapshot()
        document.mapping.warpViews[idx].isVisible.toggle()
    }

    func deleteSelectedQuad() {
        guard let selectedWarpID,
              document.mapping.warpViews.count > 1,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == selectedWarpID }) else {
            return
        }
        pushUndoSnapshot()
        document.mapping.warpViews.remove(at: idx)
        for sIdx in document.play.slots.indices {
            document.play.slots[sIdx].selectedWarpIDs.removeAll { $0 == selectedWarpID }
            document.play.slots[sIdx].maskWarpIDs.removeAll { $0 == selectedWarpID }
        }
        selectWarp(document.mapping.warpViews.first?.warpID)
    }

    func setActiveShader(_ shader: StarterShaderID) {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        document.play.slots[activeSlotIndex].input = VisualInput(kind: .shader, name: shader.rawValue)
    }

    func setActiveSlotOpacity(_ opacity: Double) {
        guard !document.play.slots.isEmpty else { return }
        document.play.slots[activeSlotIndex].opacity = min(max(opacity, 0.0), 1.0)
    }

    func toggleActiveSlotBorderGlow() {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        document.play.slots[activeSlotIndex].borderGlowEnabled.toggle()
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
    }

    func setExternalDisplayConnected(_ connected: Bool, resolution: CGSize?) {
        isExternalDisplayConnected = connected
        externalDisplayResolution = resolution
    }
}
