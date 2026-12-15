import XCTest
import ApexCore
import ApexMedia
@testable import ApexMapper

/// What counts as projecting (docs/paywall.md). Each store has an in-memory meter and private directories.
@MainActor
final class PaywallLivenessTests: XCTestCase {
    private func freshStore(_ entitlement: Entitlement = .free) -> ProjectStore {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        let store = ProjectStore(mediaStore: MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media")),
                                 recoveryStore: ProjectRecoveryStore(directoryURL: root))
        store.entitlement = entitlement
        return store
    }

    private func projecting(_ store: ProjectStore, mode: EditorMode = .play) {
        store.setExternalDisplayConnected(true, resolution: CGSize(width: 1920, height: 1080))
        store.editorMode = mode
    }

    /// Lets the binding's main-queue sink run.
    private func settle() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }

    func testNotLiveWithoutProjectorOrCapture() {
        let store = freshStore()
        store.editorMode = .play
        XCTAssertFalse(store.isOutputLive)
    }

    func testLiveWhenFreeProjectorShowsContent() {
        let store = freshStore()
        projecting(store)
        XCTAssertTrue(store.isOutputLive)
    }

    func testMapModeIsNotLive() {
        let store = freshStore()
        projecting(store, mode: .mapping)
        XCTAssertTrue(store.suppressesProjectorContentWhileMapping)
        XCTAssertFalse(store.isOutputLive)

        // Timeline preview in Map mode shows content, so it counts.
        store.setIsTimelinePreviewActive(true)
        XCTAssertTrue(store.isOutputLive)
    }

    func testTestPatternIsNotLive() {
        let store = freshStore()
        projecting(store)
        store.showsTestPattern = true
        XCTAssertFalse(store.isOutputLive)
    }

    func testBackgroundIsNotLive() {
        let store = freshStore()
        projecting(store)
        store.isAppInBackground = true
        XCTAssertFalse(store.isOutputLive)

        store.isAppInBackground = false
        store.isMainSceneCaptured = true
        store.setExternalDisplayConnected(false, resolution: nil)
        store.isAppInBackground = true
        XCTAssertFalse(store.isOutputLive)
    }

    func testCapturedEditorIsWatermarkedNotMetered() {
        // Only a projector scene spends the allowance. A captured editor carries the mark from the start.
        let store = freshStore()
        store.isMainSceneCaptured = true
        XCTAssertFalse(store.isOutputLive)
        XCTAssertEqual(store.previewWatermark, .standard)
        store.editorMode = .mapping
        XCTAssertFalse(store.isOutputLive)
        XCTAssertEqual(store.previewWatermark, .standard)
    }

    func testEditorWindowsAreTrackedSeparately() {
        let store = freshStore()
        // Both objects must stay alive, or the second can reuse the first's address and identifier.
        let firstObject = NSObject()
        let secondObject = NSObject()
        let first = ObjectIdentifier(firstObject)
        let second = ObjectIdentifier(secondObject)
        store.setEditorWindow(first, isOutput: true)
        store.setEditorWindow(second, isOutput: false)
        XCTAssertTrue(store.isMainSceneCaptured, "a window that isn't output mustn't clear another that is")
        store.setEditorWindow(first, isOutput: false)
        XCTAssertFalse(store.isMainSceneCaptured)
        withExtendedLifetime((firstObject, secondObject)) {}
    }

    func testCapturedWithProjectorInMapModeIsNotLive() {
        let store = freshStore()
        store.isMainSceneCaptured = true
        projecting(store, mode: .mapping)
        XCTAssertFalse(store.isOutputLive)
    }

    func testUnlockedIsNeverLive() {
        let store = freshStore(.unlocked)
        projecting(store)
        store.isMainSceneCaptured = true
        XCTAssertFalse(store.isOutputLive)
        store.editorMode = .mapping
        XCTAssertFalse(store.isOutputLive)
    }

    func testPendingIsNeverLive() {
        let store = freshStore(.pending)
        projecting(store)
        store.isMainSceneCaptured = true
        XCTAssertFalse(store.isOutputLive)
        store.setExternalDisplayConnected(false, resolution: nil)
        XCTAssertFalse(store.isOutputLive)
    }

    func testBindingDrivesMeter() {
        let store = freshStore()
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)

        projecting(store)
        settle()
        XCTAssertTrue(store.outputMeter.isOutputLive)

        store.showsTestPattern = true
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)

        store.showsTestPattern = false
        settle()
        XCTAssertTrue(store.outputMeter.isOutputLive)

        store.editorMode = .mapping
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)

        store.setIsTimelinePreviewActive(true)
        settle()
        XCTAssertTrue(store.outputMeter.isOutputLive)

        store.isAppInBackground = true
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)

        store.isAppInBackground = false
        settle()
        XCTAssertTrue(store.outputMeter.isOutputLive)

        store.entitlement = .unlocked
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)

        store.entitlement = .free
        store.setExternalDisplayConnected(false, resolution: nil)
        store.isMainSceneCaptured = true
        settle()
        XCTAssertFalse(store.outputMeter.isOutputLive)
    }
}
