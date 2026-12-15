import Foundation
import Combine
import ApexCore
import ApexRender

/// The paywall's view of the project: the shape gate every create path asks, the watermark every output
/// surface draws, and the liveness signal that drives the output meter. Rules: `docs/paywall.md`.
extension ProjectStore {
    // MARK: Shape cap

    /// Every path that adds shapes calls this first, with the number it is about to add.
    /// Returns false and raises the paywall when that would take a free project past the cap.
    @discardableResult
    func requestShapeCapacity(_ count: Int) -> Bool {
        if ShapeGate.allows(adding: count, existing: document.mapping.warpViews.count, entitlement: entitlement) {
            return true
        }
        paywallReason = .shapeCap
        return false
    }

    /// True when this free project holds more shapes than the cap (opened from a file, a recovery or web).
    var isProjectOverCap: Bool {
        ShapeGate.isOverCap(shapeCount: document.mapping.warpViews.count, entitlement: entitlement)
    }

    // MARK: Watermark

    /// Free, and either the projection allowance is used up or the project is over the cap.
    var isWatermarkActive: Bool {
        guard entitlement == .free else { return false }
        return meterStatus.isLocked || isProjectOverCap
    }

    /// What the projector output draws.
    var projectorWatermark: WatermarkStyle {
        isWatermarkActive ? .standard : .off
    }

    /// What editor previews draw. Only while the main screen is captured with no projector scene,
    /// because then the preview is the output.
    var previewWatermark: WatermarkStyle {
        isWatermarkActive && isMainSceneCaptured && !isExternalDisplayConnected ? .standard : .off
    }

    /// In Map mode a projector driven by a free (or not yet resolved) install shows only the calibration
    /// pattern over black. That keeps calibration unmetered without letting a faint pattern carry a show.
    var suppressesProjectorContentWhileMapping: Bool {
        entitlement != .unlocked
    }

    // MARK: Output liveness

    /// True while free content is reaching a viewer beyond this phone's own screen. Task 4 owns this rule:
    /// free entitlement, app not in the background, and either the projector scene is showing slot content
    /// (connected, no test pattern, not the free Map-mode calibration view) or, with no projector scene,
    /// the main screen is being captured.
    var isOutputLive: Bool {
        // Task 4 implements.
        false
    }

    /// Wires the paywall inputs together. Called once at the end of `init`.
    /// Task 4 extends this to drive `outputMeter.setOutputLive(isOutputLive)` and lifecycle reconciling.
    func bindPaywall() {
        outputMeter.$status
            .removeDuplicates()
            .sink { [weak self] status in self?.meterStatus = status }
            .store(in: &paywallCancellables)
    }
}
