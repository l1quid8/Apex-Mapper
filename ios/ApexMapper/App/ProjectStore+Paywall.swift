import Foundation
import Combine
import ApexCore
import ApexRender
#if canImport(UIKit)
import UIKit
#endif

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
        guard entitlement == .free, !isAppInBackground else { return false }
        if isExternalDisplayConnected {
            // Free Map mode shows only the calibration pattern over black.
            let isFreeCalibrationView = editorMode == .mapping && !isTimelinePreviewActive
                && suppressesProjectorContentWhileMapping
            return !showsTestPattern && !isFreeCalibrationView
        }
        return isMainSceneCaptured
    }

    /// Wires the paywall inputs together. Called once at the end of `init`.
    func bindPaywall() {
        outputMeter.$status
            .removeDuplicates()
            .sink { [weak self] status in self?.meterStatus = status }
            .store(in: &paywallCancellables)

        // @Published fires before the value is stored, so read isOutputLive on the next main turn.
        let inputs: [AnyPublisher<Void, Never>] = [
            $entitlement.map { _ in () }.eraseToAnyPublisher(),
            $isMainSceneCaptured.map { _ in () }.eraseToAnyPublisher(),
            $isAppInBackground.map { _ in () }.eraseToAnyPublisher(),
            $isExternalDisplayConnected.map { _ in () }.eraseToAnyPublisher(),
            $showsTestPattern.map { _ in () }.eraseToAnyPublisher(),
            $editorMode.map { _ in () }.eraseToAnyPublisher(),
            $isTimelinePreviewActive.map { _ in () }.eraseToAnyPublisher()
        ]
        Publishers.MergeMany(inputs)
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                guard let self else { return }
                self.outputMeter.setOutputLive(self.isOutputLive)
            }
            .store(in: &paywallCancellables)

        #if canImport(UIKit)
        let center = NotificationCenter.default
        center.publisher(for: UIApplication.didEnterBackgroundNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.isAppInBackground = true
                self?.outputMeter.flush()
            }
            .store(in: &paywallCancellables)
        center.publisher(for: UIApplication.willEnterForegroundNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.isAppInBackground = false
                self?.outputMeter.reconcileNow()
            }
            .store(in: &paywallCancellables)
        center.publisher(for: UIApplication.willResignActiveNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.outputMeter.flush() }
            .store(in: &paywallCancellables)
        #endif
    }
}
