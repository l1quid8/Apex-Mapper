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
        if isRemote { return true }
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
        if isRemote { return false }
        guard entitlement == .free else { return false }
        return meterStatus.isLocked || isProjectOverCap
    }

    /// What the projector output draws.
    var projectorWatermark: WatermarkStyle {
        isWatermarkActive ? .standard : .off
    }

    /// What editor previews draw. A free editor window that is itself the output (captured, on another
    /// screen, or on a Mac) carries the mark from the first frame: only a projector scene gets the free
    /// allowance, so ten clean minutes can't be recorded off the editor and looped.
    var previewWatermark: WatermarkStyle {
        if isRemote { return .off }
        return entitlement == .free && isMainSceneCaptured ? .standard : .off
    }

    /// The calibration style the projector draws in Map mode. Free installs get the fixed default, so a
    /// custom-coloured fill can't stand in for a show.
    var projectorMappingStyle: MappingSurfaceStyle {
        suppressesProjectorContentWhileMapping ? .externalDefault : preferences.externalMappingStyle
    }

    /// Records whether one editor window is acting as output. Several windows can be open on iPad.
    func setEditorWindow(_ window: ObjectIdentifier, isOutput: Bool) {
        if isOutput {
            outputEditorWindows.insert(window)
        } else {
            outputEditorWindows.remove(window)
        }
        let anyOutput = !outputEditorWindows.isEmpty
        if isMainSceneCaptured != anyOutput {
            isMainSceneCaptured = anyOutput
        }
    }

    /// In Map mode a projector driven by a free (or not yet resolved) install shows only the calibration
    /// pattern over black. That keeps calibration unmetered without letting a faint pattern carry a show.
    var suppressesProjectorContentWhileMapping: Bool {
        entitlement != .unlocked
    }

    // MARK: Output liveness

    /// True while the free allowance is being spent: free entitlement, app not in the background, and the
    /// projector scene showing slot content (no test pattern, not the free Map-mode calibration view).
    /// Editor windows acting as output aren't metered; they carry the watermark instead.
    var isOutputLive: Bool {
        guard entitlement == .free, !isAppInBackground, isExternalDisplayConnected else { return false }
        // Free Map mode shows only the calibration pattern over black.
        let isFreeCalibrationView = editorMode == .mapping && !isTimelinePreviewActive
            && suppressesProjectorContentWhileMapping
        return !showsTestPattern && !isFreeCalibrationView
    }

    /// Wires the paywall inputs together. Called once at the end of `init`.
    func bindPaywall() {
        // Only a lock starting or ending reaches the whole store. The per-second countdown stays on
        // `outputMeter`, which the banner and Settings observe, so the editor doesn't redraw every second.
        outputMeter.$status
            .removeDuplicates { $0.isLocked == $1.isLocked }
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
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                guard let self else { return }
                self.outputMeter.setOutputLive(self.isOutputLive)
            }
            .store(in: &paywallCancellables)

        #if canImport(UIKit)
        let center = NotificationCenter.default
        center.publisher(for: UIApplication.didEnterBackgroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isAppInBackground = true
                self?.outputMeter.flush()
            }
            .store(in: &paywallCancellables)
        center.publisher(for: UIApplication.willEnterForegroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isAppInBackground = false
                self?.outputMeter.reconcileNow()
            }
            .store(in: &paywallCancellables)
        center.publisher(for: UIApplication.willResignActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.outputMeter.flush() }
            .store(in: &paywallCancellables)
        #endif
    }
}
