import Foundation
import SwiftUI
import ApexCore

/// Studio Carbon layer stack, corner selection/nudging, and rigid scale/rotation transform operations.
@MainActor
extension ProjectStore {
    // MARK: - Corner Selection & Nudging

    func selectCorner(_ index: Int?) {
        guard let index else {
            selectedCornerIndex = nil
            return
        }
        if let warp = selectedWarp {
            selectedCornerIndex = warp.points.indices.contains(index) ? index : nil
        } else {
            selectedCornerIndex = (0..<4).contains(index) ? index : nil
        }
        if isRemote, !isApplyingRemoteSnapshot, let corner = selectedCornerIndex, let warpID = selectedWarpID {
            sendRemoteCommand(["type": "corner", "surface": warpID, "corner": corner])
        }
    }

    func nudgeSelectedCorner(deltaX: Double, deltaY: Double, recordUndo: Bool = true) {
        guard let warpID = selectedWarpID,
              let cornerIndex = selectedCornerIndex,
              deltaX.isFinite, deltaY.isFinite,
              let warpIdx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[warpIdx].points.indices.contains(cornerIndex) else {
            return
        }

        let current = document.mapping.warpViews[warpIdx].points[cornerIndex]
        let raw = NormalizedPoint(x: current.x + deltaX, y: current.y + deltaY)
        let clamped = ProjectionGeometry.clamp(raw, to: document.mapping.canvasRect)
        guard clamped != current else { return }

        var candidatePoints = document.mapping.warpViews[warpIdx].points
        candidatePoints[cornerIndex] = clamped

        guard HomographySolver.solve(quad: candidatePoints) != nil else {
            return
        }

        if recordUndo {
            pushUndoSnapshot()
        }
        document.mapping.warpViews[warpIdx].points = candidatePoints
        activeSnapTarget = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: recordUndo, remoteWarpID: warpID)
    }

    // MARK: - Layer Reordering & Visibility

    @discardableResult
    func moveWarp(fromOffsets: IndexSet, toOffset: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveWarps(fromOffsets: fromOffsets, toOffset: toOffset, in: &working) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func moveWarp(from sourceIndex: Int, to destinationIndex: Int) -> Bool {
        var working = document
        guard ShowTimelineEngine.moveWarp(from: sourceIndex, to: destinationIndex, in: &working) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    @discardableResult
    func moveWarp(id: String, toIndex destinationIndex: Int) -> Bool {
        guard document.mapping.warpViews.count > 1 else { return false }
        let targetIndex = min(max(destinationIndex, 0), document.mapping.warpViews.count - 1)
        var working = document
        guard ShowTimelineEngine.moveWarp(id: id, toIndex: targetIndex, in: &working) else {
            return false
        }
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return true
    }

    func setWarpVisibility(id: String, isVisible: Bool) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == id }),
              document.mapping.warpViews[idx].isVisible != isVisible else {
            return
        }
        pushUndoSnapshot()
        document.mapping.warpViews[idx].isVisible = isVisible
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func toggleWarpVisibility(id: String) {
        guard let warp = document.warpView(id: id) else { return }
        setWarpVisibility(id: id, isVisible: !warp.isVisible)
    }

    // MARK: - Duplicate & Delete by ID

    func duplicateWarp(id: String) {
        guard let current = document.warpView(id: id),
              let shifted = QuadDuplicator.duplicatedCopy(
                  of: current.points,
                  canvasRect: document.mapping.canvasRect
              ) else {
            return
        }
        guard requestShapeCapacity(1) else { return }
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
            if let slot = activeSlot, !slot.usesAllShapes {
                document.play.slots[activeSlotIndex].assignShapes(slot.selectedWarpIDs + [newID])
            }
        }
        selectWarp(newID)
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func deleteWarp(id: String) {
        guard document.mapping.warpViews.count > 1,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == id }) else {
            return
        }
        pushUndoSnapshot()
        document.mapping.warpViews.remove(at: idx)
        ShowTimelineEngine.removeWarpReferences(warpID: id, in: &document)
        if selectedWarpID == id {
            selectWarp(document.mapping.warpViews.first?.warpID)
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    // MARK: - Rigid Scale & Rotation Transform

    /// Scales and rotates a quad around its baseline centroid, rigidly clamped inside `canvasRect`
    /// and validated non-degenerate via `HomographySolver`.
    func transformWarp(
        warpID: String,
        scale: Double,
        rotationRadians: Double,
        baselinePoints: [NormalizedPoint]
    ) {
        guard let warpIdx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              baselinePoints.count == 4,
              scale.isFinite, rotationRadians.isFinite else {
            return
        }

        let canvasRect = document.mapping.canvasRect
        guard canvasRect.x.isFinite, canvasRect.y.isFinite,
              canvasRect.w.isFinite, canvasRect.h.isFinite,
              canvasRect.w > 0, canvasRect.h > 0 else {
            return
        }

        let clampedScale = min(max(scale, 0.1), 8.0)
        let count = Double(baselinePoints.count)
        let cx = baselinePoints.reduce(0.0) { $0 + $1.x } / count
        let cy = baselinePoints.reduce(0.0) { $0 + $1.y } / count

        let cosAngle = cos(rotationRadians)
        let sinAngle = sin(rotationRadians)

        func applyTransform(scaleFactor: Double) -> [NormalizedPoint] {
            baselinePoints.map { point in
                let dx = point.x - cx
                let dy = point.y - cy
                let rx = dx * cosAngle - dy * sinAngle
                let ry = dx * sinAngle + dy * cosAngle
                return NormalizedPoint(
                    x: cx + rx * scaleFactor,
                    y: cy + ry * scaleFactor
                )
            }
        }

        var transformed = applyTransform(scaleFactor: clampedScale)

        // If the transformed quad spans wider/taller than canvasRect, uniformly shrink scale
        // around the centroid so the shape fits cleanly without distorting corners.
        let xs = transformed.map(\.x)
        let ys = transformed.map(\.y)
        guard let rawMinX = xs.min(), let rawMaxX = xs.max(),
              let rawMinY = ys.min(), let rawMaxY = ys.max() else {
            return
        }
        let spanX = rawMaxX - rawMinX
        let spanY = rawMaxY - rawMinY
        if spanX > canvasRect.w || spanY > canvasRect.h {
            let fitX = spanX > 1e-9 ? canvasRect.w / spanX : 1.0
            let fitY = spanY > 1e-9 ? canvasRect.h / spanY : 1.0
            let fitFactor = min(fitX, fitY)
            guard fitFactor.isFinite, fitFactor > 0 else { return }
            transformed = applyTransform(scaleFactor: clampedScale * fitFactor.nextDown)
        }

        // Rigidly translate the fitted quad back inside canvasRect so no corner leaves bounds.
        let fittedXs = transformed.map(\.x)
        let fittedYs = transformed.map(\.y)
        guard let minX = fittedXs.min(), let maxX = fittedXs.max(),
              let minY = fittedYs.min(), let maxY = fittedYs.max() else {
            return
        }

        var shiftX = 0.0
        if minX < canvasRect.minX {
            shiftX = canvasRect.minX - minX
        } else if maxX > canvasRect.maxX {
            shiftX = canvasRect.maxX - maxX
        }

        var shiftY = 0.0
        if minY < canvasRect.minY {
            shiftY = canvasRect.minY - minY
        } else if maxY > canvasRect.maxY {
            shiftY = canvasRect.maxY - maxY
        }

        let finalPoints = transformed.map { point in
            ProjectionGeometry.clamp(
                NormalizedPoint(x: point.x + shiftX, y: point.y + shiftY),
                to: canvasRect
            )
        }

        guard HomographySolver.solve(quad: finalPoints) != nil else {
            return
        }

        document.mapping.warpViews[warpIdx].points = finalPoints
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false, remoteWarpID: warpID)
    }
}
