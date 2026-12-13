import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if canImport(AVFoundation)
import AVFoundation
#endif
import ApexCore
import ApexMedia

/// Studio parity actions bridging Lazy Lighting v4.3 features cleanly onto `ProjectStore`:
/// Adjust parameters & presets, Fit mode, Solid Color visuals, Add Shape (Square/Circle/Cube/Box/Outline/Text),
/// shape options (Rounded/Sphere/Flip), FX primary parameters, Timeline parameter automation lanes & audio,
/// and missing-media banner handling.
@MainActor
extension ProjectStore {

    // MARK: - Project Rename & Missing Media

    func renameProject(_ newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != document.name else { return }
        pushUndoSnapshot()
        document.name = trimmed
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func dismissMissingMediaBanner() {
        missingMediaBannerDismissed = true
    }

    /// Selects the first slot in the active scene that references a missing video file so the Visual Browser
    /// replaces the right slot. Returns `true` if a matching slot was found and selected.
    @discardableResult
    func selectFirstMissingMediaSlot() -> Bool {
        let missingKeys = Set(missingMediaInputs.map { "\($0.name)|\($0.ext ?? "")" })
        guard !missingKeys.isEmpty else { return false }
        if let idx = document.play.slots.firstIndex(where: { slot in
            slot.input.kind == .video && missingKeys.contains("\(slot.input.name)|\(slot.input.ext ?? "")")
        }) {
            selectSlot(at: idx)
            return true
        }
        return false
    }

    // MARK: - Adjust Parameters, Presets & Fit Mode

    func setActiveSlotAdjustParams(_ params: SlotAdjustParams, recordUndo: Bool = false) {
        guard !document.play.slots.isEmpty else { return }
        if recordUndo { pushUndoSnapshot() }
        document.play.slots[activeSlotIndex].adjustParams = params
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: recordUndo)
    }

    func updateActiveSlotAdjust(recordUndo: Bool = false, _ mutate: (inout SlotAdjustParams) -> Void) {
        guard let slot = activeSlot else { return }
        var next = slot.adjustParams
        mutate(&next)
        if next != slot.adjustParams {
            setActiveSlotAdjustParams(next, recordUndo: recordUndo)
        }
    }

    func setActiveSlotFitMode(_ mode: SlotFitMode) {
        updateActiveSlotAdjust(recordUndo: true) { $0.fitMode = mode }
    }

    func toggleActiveSlotBackgroundFill() {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        document.play.slots[activeSlotIndex].fillViewEnabled.toggle()
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func toggleActiveSlotMaskInverse() {
        guard let slot = activeSlot else { return }
        setActiveSlotMaskInverse(!slot.maskInverse)
    }

    func applyAdjustPreset(_ preset: SlotAdjustPreset) {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        var params = document.play.slots[activeSlotIndex].adjustParams
        params.speed = preset.speed
        params.density = preset.density
        params.glow = preset.glow
        params.hue = preset.hue
        params.saturation = preset.saturation
        params.brightness = preset.brightness
        document.play.slots[activeSlotIndex].opacity = SlotAdjustParams.clamp(preset.opacity, 0.0...1.0)
        document.play.slots[activeSlotIndex].adjustParams = params
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    @discardableResult
    func saveCurrentAsAdjustPreset() -> SlotAdjustPreset? {
        guard let slot = activeSlot else { return nil }
        let p = slot.adjustParams
        let letterIndex = customAdjustPresets.count + 1
        let preset = SlotAdjustPreset(
            name: "Custom \(letterIndex)",
            opacity: slot.opacity,
            speed: p.speed,
            density: p.density,
            glow: p.glow,
            hue: p.hue,
            saturation: p.saturation,
            brightness: p.brightness
        )
        customAdjustPresets.append(preset)
        statusMessage = "Saved \(preset.name)"
        return preset
    }

    func randomizeActiveSlotAdjustParams() {
        guard !document.play.slots.isEmpty else { return }
        pushUndoSnapshot()
        var params = document.play.slots[activeSlotIndex].adjustParams
        params.speed = Double.random(in: -0.75...0.95)
        params.density = Double.random(in: 0.15...0.9)
        params.glow = Double.random(in: 0.0...0.85)
        params.hue = Double.random(in: 0.0...1.0)
        params.saturation = Double.random(in: 0.35...1.0)
        params.brightness = Double.random(in: 0.45...0.85)
        document.play.slots[activeSlotIndex].adjustParams = params
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    func setActiveSlotSolidColor(hex: String, addingSlot: Bool = false) {
        beginUndoGroup()
        defer { endUndoGroup() }
        if addingSlot || activeSlot == nil {
            addSlot()
        }
        guard !document.play.slots.isEmpty else { return }
        let cleanHex = hex.hasPrefix("#") ? hex : "#\(hex)"
        document.play.slots[activeSlotIndex].input = VisualSlot.solidColorInput(hex: cleanHex)
        var params = document.play.slots[activeSlotIndex].adjustParams
        params.solidColorHex = cleanHex
        document.play.slots[activeSlotIndex].adjustParams = params
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: true)
    }

    // MARK: - FX Primary Parameter & Toggle Helpers

    func setFXParam1(at fxIndex: Int, value: Double, recordUndo: Bool = false) {
        guard !document.play.slots.isEmpty, value.isFinite else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        let key = document.play.slots[idx].fxStack[fxIndex].postFXKind?.primaryParamKey ?? "param1"
        if let existing = document.play.slots[idx].fxStack[fxIndex].params[key], abs(existing - value) <= 1e-6 {
            return
        }
        if recordUndo { pushUndoSnapshot() }
        document.play.slots[idx].fxStack[fxIndex].params[key] = value
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: recordUndo)
    }

    func setFXSecondaryParam(at fxIndex: Int, key: String, value: Double, recordUndo: Bool = false) {
        guard !document.play.slots.isEmpty, value.isFinite else { return }
        let idx = activeSlotIndex
        guard document.play.slots[idx].fxStack.indices.contains(fxIndex) else { return }
        if recordUndo { pushUndoSnapshot() }
        document.play.slots[idx].fxStack[fxIndex].params[key] = value
        commitDocumentMutation(syncShowFromActiveBank: true, scheduleImmediateRecovery: recordUndo)
    }

    /// Lazy Lighting-style effect card toggle: if the kind already exists in the chosen bucket,
    /// toggles its enabled state (or removes it when turning off if desired); otherwise adds it enabled.
    func setFXKindEnabled(_ kind: PostFXKind, enabled: Bool, preCrop: Bool) {
        guard !document.play.slots.isEmpty else { return }
        let idx = activeSlotIndex
        let split = min(max(document.play.slots[idx].fxCropSplitIndex, 0), document.play.slots[idx].fxStack.count)
        let range = preCrop ? (0..<split) : (split..<document.play.slots[idx].fxStack.count)
        if let existingIndex = range.first(where: { document.play.slots[idx].fxStack[$0].postFXKind == kind }) {
            if !enabled {
                removeFX(at: existingIndex)
            } else if !document.play.slots[idx].fxStack[existingIndex].isEnabled {
                toggleFXEnabled(at: existingIndex)
            }
        } else if enabled {
            addFXToActiveSlot(kind, preCrop: preCrop)
        }
    }

    // MARK: - Add Shape Presets & Shape Options

    enum StudioShapeTemplate: String, CaseIterable, Identifiable {
        case square = "Square"
        case circle = "Circle"
        case text = "Text"
        case outline = "Outline"
        case cube = "Cube"
        case box = "Box"

        var id: String { rawValue }
    }

    @discardableResult
    func addStudioShape(_ template: StudioShapeTemplate) -> [WarpView] {
        pushUndoSnapshot()
        let canvas = document.mapping.canvasRect
        let cx = canvas.midX
        let cy = canvas.midY
        let created: [WarpView]

        switch template {
        case .square:
            let w = min(0.32, canvas.w * 0.45)
            let h = min(0.42, canvas.h * 0.52)
            created = [WarpView(
                kind: .quad,
                points: [
                    NormalizedPoint(x: cx - w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy + h / 2),
                    NormalizedPoint(x: cx - w / 2, y: cy + h / 2)
                ],
                isVisible: true,
                isSelected: true
            )]

        case .circle:
            let rX = min(0.16, canvas.w * 0.24)
            let rY = min(0.26, canvas.h * 0.34)
            created = [WarpView(
                kind: .sphere,
                points: [
                    NormalizedPoint(x: cx - rX, y: cy - rY),
                    NormalizedPoint(x: cx + rX, y: cy - rY),
                    NormalizedPoint(x: cx + rX, y: cy + rY),
                    NormalizedPoint(x: cx - rX, y: cy + rY)
                ],
                isSphere: false,
                isVisible: true,
                isSelected: true
            )]

        case .text:
            let w = min(0.42, canvas.w * 0.56)
            let h = min(0.20, canvas.h * 0.28)
            created = [WarpView(
                kind: .text,
                points: [
                    NormalizedPoint(x: cx - w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy + h / 2),
                    NormalizedPoint(x: cx - w / 2, y: cy + h / 2)
                ],
                cornerRadius: 0.04,
                isVisible: true,
                isSelected: true,
                extraFields: ["text": .string("APEX")]
            )]

        case .outline:
            let w = min(0.44, canvas.w * 0.6)
            let h = min(0.48, canvas.h * 0.6)
            created = [WarpView(
                kind: .polygon,
                points: [
                    NormalizedPoint(x: cx - w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy - h / 2),
                    NormalizedPoint(x: cx + w / 2, y: cy + h / 2),
                    NormalizedPoint(x: cx - w / 2, y: cy + h / 2)
                ],
                isVisible: true,
                isSelected: true
            )]

        case .cube:
            // 3-face convex isometric cube (top, left, right)
            let dx = min(0.15, canvas.w * 0.20)
            let dyTop = min(0.10, canvas.h * 0.14)
            let dySide = min(0.24, canvas.h * 0.30)
            let topPt = NormalizedPoint(x: cx, y: cy - dySide * 0.72)
            let midPt = NormalizedPoint(x: cx, y: cy - dySide * 0.72 + dyTop * 2)
            let leftTop = NormalizedPoint(x: cx - dx, y: cy - dySide * 0.72 + dyTop)
            let rightTop = NormalizedPoint(x: cx + dx, y: cy - dySide * 0.72 + dyTop)
            let leftBot = NormalizedPoint(x: cx - dx, y: leftTop.y + dySide)
            let midBot = NormalizedPoint(x: cx, y: midPt.y + dySide)
            let rightBot = NormalizedPoint(x: cx + dx, y: rightTop.y + dySide)

            created = [
                WarpView(kind: .cube, points: [topPt, rightTop, midPt, leftTop], isVisible: true, isSelected: false),
                WarpView(kind: .cube, points: [leftTop, midPt, midBot, leftBot], isVisible: true, isSelected: false),
                WarpView(kind: .cube, points: [midPt, rightTop, rightBot, midBot], isVisible: true, isSelected: true)
            ]

        case .box:
            // Concave room/box (back wall + left wall + right wall)
            let outerX = min(0.26, canvas.w * 0.34)
            let innerX = min(0.13, canvas.w * 0.18)
            let outerY = min(0.28, canvas.h * 0.36)
            let innerY = min(0.14, canvas.h * 0.18)
            let oTL = NormalizedPoint(x: cx - outerX, y: cy - outerY)
            let oTR = NormalizedPoint(x: cx + outerX, y: cy - outerY)
            let oBR = NormalizedPoint(x: cx + outerX, y: cy + outerY)
            let oBL = NormalizedPoint(x: cx - outerX, y: cy + outerY)
            let iTL = NormalizedPoint(x: cx - innerX, y: cy - innerY)
            let iTR = NormalizedPoint(x: cx + innerX, y: cy - innerY)
            let iBR = NormalizedPoint(x: cx + innerX, y: cy + innerY)
            let iBL = NormalizedPoint(x: cx - innerX, y: cy + innerY)

            created = [
                WarpView(kind: .quad, points: [iTL, iTR, iBR, iBL], isVisible: true, isSelected: false),
                WarpView(kind: .quad, points: [oTL, iTL, iBL, oBL], isVisible: true, isSelected: false),
                WarpView(kind: .quad, points: [iTR, oTR, oBR, iBR], isVisible: true, isSelected: true)
            ]
        }

        for idx in document.mapping.warpViews.indices {
            document.mapping.warpViews[idx].isSelected = false
        }
        document.mapping.warpViews.append(contentsOf: created)
        selectedWarpID = created.last?.warpID
        selectedCornerIndex = nil
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return created
    }

    func toggleSelectedWarpRounded() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        pushUndoSnapshot()
        let current = document.mapping.warpViews[idx].cornerRadius
        document.mapping.warpViews[idx].cornerRadius = current > 0.01 ? 0.0 : 0.18
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func setSelectedWarpCornerRadius(_ radius: Double, recordUndo: Bool = false) {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        if recordUndo { pushUndoSnapshot() }
        document.mapping.warpViews[idx].cornerRadius = SlotAdjustParams.clamp(radius, 0.0...0.5)
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: recordUndo)
    }

    func toggleSelectedWarpSphere() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        pushUndoSnapshot()
        if document.mapping.warpViews[idx].kind != .sphere {
            document.mapping.warpViews[idx].kind = .sphere
            document.mapping.warpViews[idx].isSphere = true
        } else {
            document.mapping.warpViews[idx].isSphere.toggle()
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func flipSelectedWarpHorizontal() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[idx].points.count == 4 else { return }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        geom.uvFlipH.toggle()
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func flipSelectedWarpVertical() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[idx].points.count == 4 else { return }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        geom.uvFlipV.toggle()
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func rotateSelectedWarpUV90() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[idx].points.count == 4 else { return }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        geom.uvRotationQuarterTurns = (geom.uvRotationQuarterTurns + 1) % 4
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func resetSelectedWarpFlipAndRotation() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        var geom = document.mapping.warpViews[idx].shapeGeometry
        guard geom.hasUVTransform else { return }
        pushUndoSnapshot()
        geom.uvRotationQuarterTurns = 0
        geom.uvFlipH = false
        geom.uvFlipV = false
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func toggleSelectedWarpRoundedCorner(index: Int) {
        guard (0..<4).contains(index),
              let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        if geom.roundedCorners.count != 4 {
            geom.roundedCorners = [true, true, true, true]
        }
        geom.roundedCorners[index].toggle()
        document.mapping.warpViews[idx].shapeGeometry = geom
        if document.mapping.warpViews[idx].cornerRadius < 0.01 && geom.roundedCorners.contains(true) {
            document.mapping.warpViews[idx].cornerRadius = 0.14
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func toggleSelectedCircleEdgesMode() {
        guard let warpID = selectedWarpID,
              let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews[idx].kind == .sphere else { return }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        geom.circleEdgesMode.toggle()
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    // MARK: - Add Point & Bend Edge Control Points

    /// Inserts a new edge control point on `side` (`0=Top, 1=Right, 2=Bottom, 3=Left`) at `insertIndex` within that side's chain.
    @discardableResult
    func addEdgeControlPoint(
        warpID: String,
        side: Int,
        insertIndex: Int,
        position: NormalizedPoint,
        initialCurve: Double = 0.0
    ) -> String? {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return nil }
        pushUndoSnapshot()
        var geom = document.mapping.warpViews[idx].shapeGeometry
        let newPoint = WarpEdgeControlPoint(
            side: side,
            position: position,
            curve: initialCurve
        )
        // Insert into geom.edgePoints preserving order within `side`
        let sideIndices = geom.edgePoints.indices.filter { geom.edgePoints[$0].side == side }
        let clampedPos = min(max(insertIndex, 0), sideIndices.count)
        if clampedPos < sideIndices.count {
            geom.edgePoints.insert(newPoint, at: sideIndices[clampedPos])
        } else if let lastIdx = sideIndices.last {
            geom.edgePoints.insert(newPoint, at: lastIdx + 1)
        } else {
            geom.edgePoints.append(newPoint)
        }
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        return newPoint.id
    }

    func updateEdgeControlPoint(
        warpID: String,
        pointID: String,
        rawPosition: NormalizedPoint,
        threshold: Double = 0.018
    ) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        var geom = document.mapping.warpViews[idx].shapeGeometry
        guard let ptIdx = geom.edgePoints.firstIndex(where: { $0.id == pointID }) else { return }

        let snapResult = CornerSnapper.snap(
            candidate: rawPosition,
            editingWarpID: warpID,
            editingCornerIndex: -1,
            warpViews: document.mapping.warpViews,
            canvasRect: document.mapping.canvasRect,
            threshold: threshold,
            enabled: isSnappingEnabled,
            clampToCanvas: false,
            workspaceBounds: QuadTransformMath.workspaceBounds
        )

        geom.edgePoints[ptIdx].position = snapResult.point
        document.mapping.warpViews[idx].shapeGeometry = geom
        activeSnapTarget = snapResult.target
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false)
    }

    func setEdgeControlPointCurve(
        warpID: String,
        pointID: String,
        curve: Double,
        recordUndo: Bool = false
    ) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        var geom = document.mapping.warpViews[idx].shapeGeometry
        guard let ptIdx = geom.edgePoints.firstIndex(where: { $0.id == pointID }) else { return }
        let clamped = SlotAdjustParams.clamp(curve, 0.0...1.0)
        if abs(geom.edgePoints[ptIdx].curve - clamped) < 1e-5 &&
            geom.edgePoints[ptIdx].inHandleOffset == nil &&
            geom.edgePoints[ptIdx].outHandleOffset == nil {
            return
        }
        if recordUndo { pushUndoSnapshot() }
        geom.edgePoints[ptIdx].curve = clamped
        // Reset manual tangent overrides when adjusting the symmetric Curve slider
        geom.edgePoints[ptIdx].inHandleOffset = nil
        geom.edgePoints[ptIdx].outHandleOffset = nil
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: recordUndo)
    }

    func updateEdgeControlPointHandle(
        warpID: String,
        pointID: String,
        isOutHandle: Bool,
        handlePosition: NormalizedPoint,
        mirrorOpposite: Bool = true
    ) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        var geom = document.mapping.warpViews[idx].shapeGeometry
        guard let ptIdx = geom.edgePoints.firstIndex(where: { $0.id == pointID }) else { return }
        let anchor = geom.edgePoints[ptIdx].position
        let clampedHandle = ProjectionGeometry.clamp(handlePosition, to: QuadTransformMath.workspaceBounds)
        let offset = NormalizedPoint(x: clampedHandle.x - anchor.x, y: clampedHandle.y - anchor.y)
        if isOutHandle {
            geom.edgePoints[ptIdx].outHandleOffset = offset
            if mirrorOpposite {
                geom.edgePoints[ptIdx].inHandleOffset = NormalizedPoint(x: -offset.x, y: -offset.y)
            }
        } else {
            geom.edgePoints[ptIdx].inHandleOffset = offset
            if mirrorOpposite {
                geom.edgePoints[ptIdx].outHandleOffset = NormalizedPoint(x: -offset.x, y: -offset.y)
            }
        }
        // Keep curve tension synced approximately to handle length relative to chord
        if let neighbors = WarpMeshBuilder.neighbors(for: pointID, in: document.mapping.warpViews[idx]) {
            let chord = max(neighbors.prev.distance(to: neighbors.next), 0.02)
            let handleLen = (offset.x * offset.x + offset.y * offset.y).squareRoot()
            geom.edgePoints[ptIdx].curve = SlotAdjustParams.clamp(handleLen / (0.36 * chord), 0.02...1.0)
        }
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false)
    }

    func deleteEdgeControlPoint(warpID: String, pointID: String) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }) else { return }
        var geom = document.mapping.warpViews[idx].shapeGeometry
        guard geom.edgePoints.contains(where: { $0.id == pointID }) else { return }
        pushUndoSnapshot()
        geom.edgePoints.removeAll { $0.id == pointID }
        document.mapping.warpViews[idx].shapeGeometry = geom
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    /// Replaces a warp's full geometry (corners + edge control points + handles) during interactive transforms.
    func replaceWarpGeometry(_ updatedWarp: WarpView) {
        guard let idx = document.mapping.warpViews.firstIndex(where: { $0.warpID == updatedWarp.warpID }) else { return }
        document.mapping.warpViews[idx] = updatedWarp
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: false)
    }

    // MARK: - Timeline Parameter Automation Lanes & Clip Customization

    func addClipParamLane(clipID: String, slotID: String, param: TimelineParamKind) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let clipIdx = show.clips.firstIndex(where: { $0.id == clipID }),
              let scene = show.scene(id: show.clips[clipIdx].sceneID),
              let slot = scene.slots.first(where: { $0.slotID == slotID }) else { return }
        var lanes = show.clips[clipIdx].paramLanes
        if lanes.contains(where: { $0.slotID == slotID && $0.param == param }) { return }
        let baseValue = param.normalizedValue(from: slot)
        lanes.append(.flat(slotID: slotID, param: param, value: baseValue))
        show.clips[clipIdx].paramLanes = lanes
        working.play.show = show
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func updateClipParamLane(clipID: String, lane: ClipParamLane, recordUndo: Bool = false) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let clipIdx = show.clips.firstIndex(where: { $0.id == clipID }) else { return }
        var lanes = show.clips[clipIdx].paramLanes
        if let laneIdx = lanes.firstIndex(where: { $0.id == lane.id }) {
            lanes[laneIdx] = lane
        } else {
            lanes.append(lane)
        }
        show.clips[clipIdx].paramLanes = lanes
        working.play.show = show
        if recordUndo { pushUndoSnapshot() }
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: recordUndo)
    }

    func flattenClipParamLane(clipID: String, laneID: String) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let clipIdx = show.clips.firstIndex(where: { $0.id == clipID }) else { return }
        var lanes = show.clips[clipIdx].paramLanes
        guard let laneIdx = lanes.firstIndex(where: { $0.id == laneID }) else { return }
        let value = lanes[laneIdx].keyframes.first?.value ?? 1.0
        lanes[laneIdx].keyframes = [
            ParamKeyframe(time: 0.0, value: value),
            ParamKeyframe(time: 1.0, value: value)
        ]
        show.clips[clipIdx].paramLanes = lanes
        working.play.show = show
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func removeClipParamLane(clipID: String, laneID: String) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let clipIdx = show.clips.firstIndex(where: { $0.id == clipID }) else { return }
        var lanes = show.clips[clipIdx].paramLanes
        lanes.removeAll { $0.id == laneID }
        show.clips[clipIdx].paramLanes = lanes
        working.play.show = show
        pushUndoSnapshot()
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    // MARK: - Timeline Audio Track

    func importTimelineAudio(from url: URL) {
        #if canImport(AVFoundation)
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        do {
            let ext = url.pathExtension.isEmpty ? "m4a" : url.pathExtension.lowercased()
            let baseName = url.deletingPathExtension().lastPathComponent
            let safeName = "audio_\(UUID().uuidString.prefix(8)).\(ext)"
            let dest = mediaStore.mediaDirectory.appendingPathComponent(safeName)
            try FileManager.default.createDirectory(at: mediaStore.mediaDirectory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: url, to: dest)
            let player = try AVAudioPlayer(contentsOf: dest)
            let duration = max(player.duration, 1.0)
            var working = Self.synchronizedSnapshot(document)
            working.play.show?.audioTrack = ShowAudioTrack(
                fileName: safeName,
                displayName: baseName,
                durationSeconds: duration,
                volume: 1.0
            )
            pushUndoSnapshot()
            document = working
            timelineAudioPlayer = player
            loadedAudioFileName = safeName
            player.prepareToPlay()
            statusMessage = "Added audio track: \(baseName)"
            commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
        } catch {
            lastOperationError = "Could not import audio: \(error.localizedDescription)"
        }
        #endif
    }

    func removeTimelineAudio() {
        #if canImport(AVFoundation)
        timelineAudioPlayer?.stop()
        timelineAudioPlayer = nil
        loadedAudioFileName = nil
        #endif
        var working = Self.synchronizedSnapshot(document)
        guard working.play.show?.audioTrack != nil else { return }
        pushUndoSnapshot()
        working.play.show?.audioTrack = nil
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func syncTimelineAudio(play: Bool, atTicks ticks: Int64) {
        #if canImport(AVFoundation)
        guard let track = document.play.show?.audioTrack else {
            timelineAudioPlayer?.stop()
            return
        }
        if loadedAudioFileName != track.fileName || timelineAudioPlayer == nil {
            let url = mediaStore.mediaDirectory.appendingPathComponent(track.fileName)
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.volume = Float(track.volume)
                player.prepareToPlay()
                timelineAudioPlayer = player
                loadedAudioFileName = track.fileName
            }
        }
        guard let player = timelineAudioPlayer else { return }
        let seconds = ShowTime.seconds(for: ticks)
        if seconds >= player.duration {
            player.stop()
            return
        }
        if abs(player.currentTime - seconds) > 0.15 || !play {
            player.currentTime = max(0, seconds)
        }
        if play {
            if !player.isPlaying { player.play() }
        } else if player.isPlaying {
            player.pause()
        }
        #endif
    }

    // MARK: - Mapping Background Reference Image

    #if canImport(UIKit)
    func importMappingBackgroundImage(from url: URL) {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
            mappingBackgroundImage = image
            statusMessage = "Loaded mapping background reference"
        } else {
            lastOperationError = "Could not load selected image."
        }
    }

    func clearMappingBackgroundImage() {
        mappingBackgroundImage = nil
    }
    #endif
}
