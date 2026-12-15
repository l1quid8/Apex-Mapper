import XCTest
import ApexCore
import ApexMedia
import ApexRender
@testable import ApexMapper

/// What the projector and the editor previews draw for each entitlement. Rules: `docs/paywall.md` 4 and 5.
@MainActor
final class PaywallOutputTests: XCTestCase {
    private func makeStore(
        entitlement: Entitlement,
        locked: Bool = false,
        document: MappingDocument = PresetLoader.makeBuiltIn(.starterCube)
    ) -> ProjectStore {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        let clock = ManualClock()
        var state = OutputMeterState.fresh(at: clock.now())
        if locked {
            state = OutputMeterPolicy.charge(state, seconds: FreeTier.outputAllowance, at: clock.now())
        }
        let meter = OutputMeter(persistence: InMemoryMeterPersistence(stored: state), clock: clock)
        let store = ProjectStore(
            document: document,
            mediaStore: MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media")),
            recoveryStore: ProjectRecoveryStore(directoryURL: root),
            outputMeter: meter
        )
        store.entitlement = entitlement
        store.isExternalDisplayConnected = true
        return store
    }

    private func overCapDocument() -> MappingDocument {
        var document = PresetLoader.makeBuiltIn(.starterCube)
        while document.mapping.warpViews.count <= FreeTier.shapeCap {
            document.mapping.warpViews.append(WarpView(kind: .quad, points: [
                .init(x: 0.1, y: 0.1), .init(x: 0.2, y: 0.1),
                .init(x: 0.2, y: 0.2), .init(x: 0.1, y: 0.2)
            ]))
        }
        return document
    }

    func testProjectorGetsStandardWatermarkWhenLocked() {
        let store = makeStore(entitlement: .free, locked: true)
        XCTAssertTrue(store.meterStatus.isLocked)
        XCTAssertEqual(ExternalProjectionView(store: store).watermark, .standard)
    }

    func testOverCapProjectWatermarksProjector() {
        let store = makeStore(entitlement: .free, document: overCapDocument())
        XCTAssertFalse(store.meterStatus.isLocked)
        XCTAssertTrue(store.isProjectOverCap)
        XCTAssertEqual(ExternalProjectionView(store: store).watermark, .standard)
    }

    func testUnlockedProjectorHasNoWatermark() {
        let store = makeStore(entitlement: .unlocked, locked: true, document: overCapDocument())
        XCTAssertEqual(ExternalProjectionView(store: store).watermark, .off)
        store.isExternalDisplayConnected = false
        store.isMainSceneCaptured = true
        XCTAssertEqual(store.previewWatermark, .off)
    }

    func testPendingDrawsNoWatermark() {
        let store = makeStore(entitlement: .pending, locked: true, document: overCapDocument())
        XCTAssertEqual(ExternalProjectionView(store: store).watermark, .off)
        store.isExternalDisplayConnected = false
        store.isMainSceneCaptured = true
        XCTAssertEqual(store.previewWatermark, .off)
    }

    func testFreeMapModeSuppressesContent() {
        let store = makeStore(entitlement: .free)
        store.editorMode = .mapping
        XCTAssertFalse(store.presentationDocument.play.slots.isEmpty)
        let view = ExternalProjectionView(store: store)
        XCTAssertTrue(view.showsExternalMappingOverlay)
        XCTAssertTrue(view.renderedDocument.play.slots.isEmpty)
        XCTAssertEqual(view.renderedDocument.mapping, store.presentationDocument.mapping)

        // Outside Map mode the projector shows content as usual.
        store.editorMode = .play
        XCTAssertEqual(view.renderedDocument, store.presentationDocument)
    }

    func testUnlockedMapModeKeepsContent() {
        let store = makeStore(entitlement: .unlocked)
        store.editorMode = .mapping
        XCTAssertFalse(store.presentationDocument.play.slots.isEmpty)
        XCTAssertEqual(ExternalProjectionView(store: store).renderedDocument, store.presentationDocument)
    }

    func testPreviewWatermarkWheneverAFreeEditorIsOutput() {
        // Even with allowance left: only the projector scene gets clean minutes.
        let store = makeStore(entitlement: .free, locked: false)
        store.isMainSceneCaptured = false
        XCTAssertEqual(store.previewWatermark, .off)

        store.isMainSceneCaptured = true
        XCTAssertEqual(store.previewWatermark, .standard)

        store.isExternalDisplayConnected = true
        XCTAssertEqual(store.previewWatermark, .standard)
        XCTAssertEqual(ExternalProjectionView(store: store).watermark, .off)

        store.entitlement = .unlocked
        XCTAssertEqual(store.previewWatermark, .off)
    }

    func testFreeProjectorCalibrationUsesTheFixedStyle() {
        let store = makeStore(entitlement: .free, locked: false)
        var custom = MappingSurfaceStyle.externalDefault
        custom.pattern = .fill
        custom.primaryColorHex = "#FF0000"
        store.preferences.externalMappingStyle = custom
        XCTAssertEqual(store.projectorMappingStyle, .externalDefault)
        store.entitlement = .unlocked
        XCTAssertEqual(store.projectorMappingStyle, custom)
    }
}
