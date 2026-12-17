import Foundation
import CoreGraphics
import ApexCore

extension ProjectStore {
    var projectionSettings: ProjectionSettings {
        document.mapping.projection
    }

    /// Aspect ratio (`width / height`) shared by the editor preview frame and the letterboxed projector viewport.
    var effectiveCanvasAspectRatio: Double {
        if let fixed = projectionSettings.aspect.ratio {
            return fixed
        }
        if let remoteAspectRatio, remoteAspectRatio.isFinite, remoteAspectRatio > 0 {
            return remoteAspectRatio
        }
        if let resolution = externalDisplayResolution,
           resolution.width > 0, resolution.height > 0 {
            return Double(resolution.width / resolution.height)
        }
        return 16.0 / 9.0
    }

    /// Active letterboxed pixel dimensions on the external display, or `nil` when disconnected.
    var effectiveOutputPixelSize: CGSize? {
        guard let resolution = externalDisplayResolution,
              resolution.width > 0, resolution.height > 0 else {
            return nil
        }
        return ProjectionGeometry.outputPixelSize(
            displayPixelSize: resolution,
            aspectRatio: projectionSettings.aspect.ratio
        )
    }

    /// Formatted physical pixel dimensions of the connected display (e.g. `"1920×1080"`).
    var externalDisplayResolutionLabel: String? {
        guard let resolution = externalDisplayResolution,
              resolution.width > 0, resolution.height > 0 else {
            return nil
        }
        return "\(Int(resolution.width.rounded()))×\(Int(resolution.height.rounded()))"
    }

    /// Formatted active letterboxed pixel dimensions (e.g. `"1440×1080"`), or `nil` if matching full display.
    var letterboxedOutputResolutionLabel: String? {
        guard let full = externalDisplayResolution,
              let active = effectiveOutputPixelSize,
              active.width > 0, active.height > 0 else {
            return nil
        }
        let fullW = Int(full.width.rounded())
        let fullH = Int(full.height.rounded())
        let activeW = Int(active.width.rounded())
        let activeH = Int(active.height.rounded())
        guard activeW != fullW || activeH != fullH else { return nil }
        return "\(activeW)×\(activeH)"
    }

    func setProjectionAspect(_ aspect: CanvasAspect) {
        guard document.mapping.projection.aspect != aspect else { return }
        pushUndoSnapshot()
        document.mapping.projection.aspect = aspect
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    func setShowsTestPattern(_ enabled: Bool) {
        guard showsTestPattern != enabled else { return }
        if isRemote {
            guard canEditRemote else { return }
            showsTestPattern = enabled
            sendRemoteCommand(["type": "testPattern", "on": enabled])
            return
        }
        showsTestPattern = enabled
    }

    func toggleTestPattern() {
        setShowsTestPattern(!showsTestPattern)
    }

    /// Translates every warp in the document as one rigid group, clamped inside `canvasRect`.
    func nudgeAllWarps(deltaX: Double, deltaY: Double) {
        guard !document.mapping.warpViews.isEmpty else { return }
        let clamped = ProjectionGeometry.clampedWholeMappingTranslation(
            warpViews: document.mapping.warpViews,
            deltaX: deltaX,
            deltaY: deltaY,
            to: document.mapping.canvasRect
        )
        guard abs(clamped.deltaX) > 1e-9 || abs(clamped.deltaY) > 1e-9 else {
            return
        }

        pushUndoSnapshot()
        for idx in document.mapping.warpViews.indices {
            document.mapping.warpViews[idx].points = document.mapping.warpViews[idx].points.map {
                NormalizedPoint(x: $0.x + clamped.deltaX, y: $0.y + clamped.deltaY)
            }
        }
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    /// Converts a pixel nudge step into normalized X/Y deltas scaled to the active projector picture.
    func normalizedNudgeDelta(pixelStep: Double) -> (dx: Double, dy: Double) {
        let refWidth: Double
        let refHeight: Double
        if let active = effectiveOutputPixelSize, active.width > 0, active.height > 0 {
            refWidth = Double(active.width)
            refHeight = Double(active.height)
        } else {
            let aspect = effectiveCanvasAspectRatio
            refHeight = 1080.0
            refWidth = (refHeight * aspect).rounded()
        }
        return (pixelStep / max(refWidth, 1.0), pixelStep / max(refHeight, 1.0))
    }
}
