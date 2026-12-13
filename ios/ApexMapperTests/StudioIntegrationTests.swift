import XCTest
import ApexCore
import ApexMedia
import ApexRender
@testable import ApexMapper

/// Exercise the store and the actual closures used by the SwiftUI editor.
/// Every test has private media and recovery directories.
@MainActor
final class StudioIntegrationTests: XCTestCase {
    private func freshStore() -> ProjectStore {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        return ProjectStore(mediaStore: MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media")),
                            recoveryStore: ProjectRecoveryStore(directoryURL: root))
    }

    func testSlotEditsSurviveRecallAndUndo() async throws {
        let store = freshStore()
        let sceneA = store.activeSceneID
        let geometry = store.document.mapping.warpViews.map(\.points)
        store.setActiveShader(.amberEcho)
        store.setActiveSlotCrop(NormalizedRect(x: 0.1, y: 0, w: 0.8, h: 1), recordUndo: true)
        store.addFXToActiveSlot(.kaleido, preCrop: true)
        store.addFXToActiveSlot(.rotate)
        store.addFXToActiveSlot(.slide)
        XCTAssertTrue(store.moveFX(from: 2, to: 1))
        XCTAssertFalse(store.moveFX(from: 1, to: 0))
        XCTAssertEqual(store.activeSlot?.fxStack.map(\.postFXKind), [.kaleido, .slide, .rotate])
        let sceneB = store.captureScene(name: "B")
        store.setActiveShader(.aurora)
        store.setAssignedShapes([])
        XCTAssertTrue(RenderSceneBuilder.buildBatches(document: store.presentationDocument).flatMap(\.quads).isEmpty)
        for _ in 0..<10 {
            XCTAssertTrue(store.recallScene(id: sceneA))
            XCTAssertEqual(store.activeSlot?.input.name, "amberEcho")
            XCTAssertEqual(store.activeSlot?.cropRect.w, 0.8)
            XCTAssertEqual(store.activeSlot?.selectedWarpIDs.count, 3)
            XCTAssertTrue(store.recallScene(id: sceneB.id))
            XCTAssertEqual(store.activeSlot?.input.name, "aurora")
            XCTAssertEqual(store.activeSlot?.usesAllShapes, false)
            XCTAssertEqual(geometry, store.document.mapping.warpViews.map(\.points))
        }
        store.beginUndoGroup()
        store.addSlot()
        store.setActiveShader(.rosePetal)
        store.endUndoGroup()
        XCTAssertEqual(store.activeScene?.slots.count, 2)
        store.undo()
        XCTAssertEqual(store.activeScene?.slots.count, 1)
        store.redo()
        XCTAssertEqual(store.activeSlot?.input.name, "rosePetal")
        XCTAssertTrue(store.moveSlot(from: 1, to: 0))
        XCTAssertTrue(store.toggleActiveSlotVisibility())
        XCTAssertEqual(store.activeScene?.slots.first?.isVisible, false)
    }

    func testTimelineCutsSplitLoopEditingAndRecovery() async throws {
        let store = freshStore()
        let a = store.activeSceneID
        store.setActiveShader(.thermalTide)
        let b = store.captureScene(name: "Second").id
        store.setActiveShader(.opal)
        let first = try XCTUnwrap(store.appendClip(sceneID: a, durationTicks: 1800))
        let middle = try XCTUnwrap(store.appendClip(sceneID: b, durationTicks: 1200))
        let last = try XCTUnwrap(store.appendClip(sceneID: a, durationTicks: 1800))
        let actions = ShowBinding.actions(for: store)
        actions.setLooping(true)
        actions.seek(1799)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "thermalTide")
        actions.play()
        store.stepClock(deltaTicks: 1)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "opal")
        store.stepClock(deltaTicks: 1200)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "thermalTide")
        store.stepClock(deltaTicks: 1800)
        XCTAssertEqual(store.playheadTicks, 0)
        actions.pause()
        actions.seek(2400)
        XCTAssertNil(actions.splitClip(middle.id, 2400))
        XCTAssertEqual(store.clips[2].sourceStartTicks, 600)
        XCTAssertEqual(store.totalTimelineTicks, 4800)
        actions.undo()
        XCTAssertEqual(store.clips.count, 3)
        actions.beginTimelineEdit()
        actions.trimClip(middle.id, 660)
        actions.trimClip(middle.id, 600)
        actions.endTimelineEdit()
        XCTAssertEqual(store.totalTimelineTicks, 4200)
        actions.undo()
        XCTAssertEqual(store.totalTimelineTicks, 4800)
        actions.moveClip(last.id, 0)
        XCTAssertEqual(store.clips.first?.id, last.id)
        actions.undo()
        actions.makeUnique(last.id)
        XCTAssertNotEqual(store.clips.first?.sceneID, store.clips.last?.sceneID)
        actions.seek(3400)
        actions.openClipScene(last.id)
        store.setActiveShader(.iris)
        store.returnToTimeline()
        XCTAssertEqual(store.playheadTicks, 3400)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "iris")
        actions.seek(0)
        XCTAssertEqual(store.clips.first?.id, first.id)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "thermalTide")
        store.flushRecoverySave()
        let reopened = ProjectStore(mediaStore: store.mediaStore, recoveryStore: store.recoveryStore, restoreRecovery: true)
        XCTAssertEqual(reopened.clips, store.clips)
        XCTAssertEqual(reopened.scenes, store.scenes)
        XCTAssertFalse(reopened.isPlaying)
        XCTAssertEqual(reopened.playheadTicks, 0)
        XCTAssertEqual(reopened.activeSceneID, store.activeSceneID)
    }

    func testTimelineCaptureCopiesPresentedSceneAndStaysUnderPlayhead() async throws {
        let store = freshStore()
        let first = store.activeSceneID
        store.setActiveShader(.aurora)
        let second = store.captureScene().id
        store.setActiveShader(.iris)
        _ = store.appendClip(sceneID: first)
        _ = store.appendClip(sceneID: second)
        store.seek(toTicks: 90)
        store.play()
        let shown = store.captureScene(name: "Still here")
        XCTAssertEqual(shown.slots.first?.input.name, "aurora")
        XCTAssertEqual(store.scenes.first { $0.id == second }?.slots.first?.input.name, "iris")
        XCTAssertTrue(store.isTimelinePreviewActive)
        XCTAssertFalse(store.isPlaying)
        XCTAssertTrue(store.canUndoTimeline)
        XCTAssertEqual(store.playheadTicks, 90)
        XCTAssertEqual(store.activeTimelinePosition?.scene.id, first)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.input.name, "aurora")
        store.undo()
        XCTAssertEqual(store.scenes.count, 2)
    }

    func testForegroundResumeRestoresLiveVideoWithoutStartingPausedTimeline() async throws {
        let store = freshStore()
        store.loadDemoVideoForActiveSlot()
        XCTAssertEqual(store.activeSlot?.input.kind, .video)
        store.handlePlaybackInterruption()
        store.handleForegroundResume()
        if let pool = store.videoPool {
            XCTAssertTrue(pool.isPlaying)
        }
        _ = store.appendClip(sceneID: store.activeSceneID)
        store.enterTimelinePreview()
        store.pause()
        store.handlePlaybackInterruption()
        store.handleForegroundResume()
        XCTAssertFalse(store.isPlaying)
        if let pool = store.videoPool {
            XCTAssertFalse(pool.isPlaying)
        }
    }

    func testTimelineHistoryStopsAtProjectChange() async throws {
        let store = freshStore()
        store.loadBuiltInPreset(.calibrationQuad)
        let actions = ShowBinding.actions(for: store)
        XCTAssertTrue(store.canUndo)
        XCTAssertFalse(ShowBinding.state(for: store).canUndo)
        let project = store.document
        actions.appendClip(store.activeSceneID)
        XCTAssertTrue(ShowBinding.state(for: store).canUndo)
        actions.undo()
        XCTAssertTrue(ShowBinding.state(for: store).canRedo)
        XCTAssertFalse(store.canUndoTimeline)
        actions.undo()
        XCTAssertEqual(store.document.mapping.warpViews.map(\.warpID), project.mapping.warpViews.map(\.warpID))
        actions.redo()
        XCTAssertEqual(store.clips.count, 1)
        XCTAssertTrue(store.isTimelinePreviewActive)
        XCTAssertFalse(store.canRedoTimeline)
    }

    func testLiveMappingDoesNotReanchorVideoDuringPlayback() async throws {
        let store = freshStore()
        store.loadDemoVideoForActiveSlot()
        XCTAssertEqual(store.activeSlot?.input.kind, .video)
        _ = store.appendClip(sceneID: store.activeSceneID)
        _ = store.appendClip(sceneID: store.activeSceneID)
        store.play()
        store.stepClock(deltaTicks: 60, hostTime: 100)
        let quad = try XCTUnwrap(store.selectedWarp)
        store.beginUndoGroup()
        for step in 1...20 {
            store.translateWarp(warpID: quad.warpID, deltaX: Double(step) / 1000, deltaY: 0,
                                baselinePoints: quad.points)
        }
        store.endUndoGroup()
        XCTAssertNotEqual(store.selectedWarp?.points, quad.points)
        XCTAssertEqual(store.presentationDocument.mapping.warpViews, store.document.mapping.warpViews)
        XCTAssertTrue(store.isPlaying)
        XCTAssertEqual(store.renderClock.mediaSeconds(at: 100.25), 0.35, accuracy: 0.0001)
        if let pool = store.videoPool {
            XCTAssertTrue(pool.isPlaying)
            XCTAssertEqual(pool.activeProviderCount, 1)
        }
        store.handlePlaybackInterruption()
        XCTAssertFalse(store.isPlaying)
        store.exitTimelinePreview()
        XCTAssertFalse(store.renderClock.isTimelineMode)
    }

    func testPresetImportExportAndFailureDoNotLoseProject() async throws {
        let store = freshStore()
        for preset in PresetLoader.BuiltInPreset.allCases {
            var old = PresetLoader.makeBuiltIn(preset)
            old.play.show = nil
            old.play.extraFields["unrecognized"] = .number(42)
            _ = try store.importMappingDocument(from: PresetLoader.encode(old)).get()
            XCTAssertEqual(store.scenes.count, 1)
            store.addSlot()
            let exported = try PresetLoader.decodeForEditing(from: store.makeExportDocument().data)
            XCTAssertEqual(exported.play.extraFields["unrecognized"], .number(42))
            XCTAssertEqual(exported.play.show?.activeScene?.slots, store.document.play.slots)
            let before = store.document
            XCTAssertThrowsError(try store.importMappingDocument(from: Data("{}".utf8)).get())
            XCTAssertEqual(before, store.document)
        }
    }

    func testCatalogAndGestureMath() async throws {
        XCTAssertEqual(Set(VisualBrowserCategory.shelves.flatMap(\.sources)), Set(StarterShaderID.allCases))
        let clip = TimelineClipModel(id: "B", sceneID: "2", startTicks: 1800, durationTicks: 1200, sourceStartTicks: 0)
        XCTAssertFalse(ShowTimelineMath.canSplit(clip, at: 1859))
        XCTAssertTrue(ShowTimelineMath.canSplit(clip, at: 1860))
        XCTAssertFalse(ShowTimelineMath.canSplit(clip, at: 2941))
        for zoom in [CGFloat(12), 60, 480] {
            let x = ShowTimelineMath.x(forTicks: 2400, pointsPerSecond: zoom, leadingInset: 16)
            XCTAssertEqual(ShowTimelineMath.ticks(forX: x, pointsPerSecond: zoom, leadingInset: 16, totalTicks: 4800), 2400)
            XCTAssertEqual(ShowTimelineMath.trimmedDuration(original: 1200, translation: -zoom, pointsPerSecond: zoom), 600)
        }
    }
}
