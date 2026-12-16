import XCTest
import SwiftUI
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
        let store = ProjectStore(mediaStore: MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media")),
                                 recoveryStore: ProjectRecoveryStore(directoryURL: root))
        // These tests cover Studio features, not the free tier (PaywallGateTests does), so run unlocked.
        store.entitlement = .unlocked
        return store
    }

    func testProjectedTemplatesAndShapeGlyphs() async throws {
        let store = freshStore()
        store.externalDisplayResolution = CGSize(width: 1080, height: 1920)
        let starter = PresetLoader.makeBuiltIn(.starterCube).mapping.warpViews

        for mode in CanvasAspect.allCases {
            store.setProjectionAspect(mode)
            let aspect = mode.ratio ?? 9.0 / 16.0
            for template in [ProjectStore.StudioShapeTemplate.square, .circle] {
                let warp = try XCTUnwrap(store.addStudioShape(template).first)
                let box = try XCTUnwrap(warp.boundingBox)
                XCTAssertEqual(box.w * aspect, box.h, accuracy: 1e-8)
            }

            let cube = store.addStudioShape(.cube)
            for faces in mode == .widescreen ? [starter, cube] : [cube] {
                XCTAssertEqual(faces[0].points[2], faces[1].points[1])
                XCTAssertEqual(faces[0].points[2], faces[2].points[0])
                let edge = faces[0].points[2].y - faces[0].points[0].y
                XCTAssertGreaterThan(edge, 0)
                for face in faces {
                    for (a, b) in zip(face.points, face.points.dropFirst() + [face.points[0]]) {
                        XCTAssertEqual(hypot((a.x - b.x) * aspect, a.y - b.y), edge, accuracy: 1e-8)
                    }
                }
                let glyph = ShapeGlyph(warp: faces[0], canvasAspect: aspect)
                for rect in [CGRect(x: 0, y: 0, width: 28, height: 28),
                             CGRect(x: 8, y: 13, width: 240, height: 90)] {
                    let fit = glyph.path(in: rect).boundingRect
                    XCTAssertEqual(fit.width / fit.height, CGFloat(3).squareRoot(), accuracy: 1e-5)
                    XCTAssertEqual(fit.midX, rect.midX, accuracy: 0.001)
                    XCTAssertEqual(fit.midY, rect.midY, accuracy: 0.001)
                }
            }
        }
    }

    func testFitOverlayStretchesHexagonAcrossTheWholeCropRect() async throws {
        var hexagon = WarpView(kind: .quad, points: [
            .init(x: 0.3, y: 0.2), .init(x: 0.7, y: 0.2),
            .init(x: 0.7, y: 0.8), .init(x: 0.3, y: 0.8)
        ])
        hexagon.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(side: 1, position: .init(x: 0.9, y: 0.5)),
            WarpEdgeControlPoint(side: 3, position: .init(x: 0.1, y: 0.5))
        ])
        let crop = CGRect(x: 12, y: 30, width: 320, height: 180)
        let stretched = ShapeGlyph(warp: hexagon, canvasAspect: 16.0 / 9.0, stretchesToFill: true)
            .path(in: crop).boundingRect
        XCTAssertEqual(stretched.minX, crop.minX, accuracy: 1e-5)
        XCTAssertEqual(stretched.maxX, crop.maxX, accuracy: 1e-5)
        XCTAssertEqual(stretched.minY, crop.minY, accuracy: 1e-5)
        XCTAssertEqual(stretched.maxY, crop.maxY, accuracy: 1e-5)

        // Thumbnail mode still fits the outline inside the crop instead of stretching it to
        // every edge. At 16:9 this hexagon is width-limited, so it keeps its true proportions
        // and leaves vertical room rather than filling the whole rect.
        let fitted = ShapeGlyph(warp: hexagon, canvasAspect: 16.0 / 9.0).path(in: crop).boundingRect
        XCTAssertLessThanOrEqual(fitted.width, crop.width + 1e-5)
        XCTAssertLessThan(fitted.height, crop.height - 1)
        XCTAssertEqual(fitted.width, crop.width, accuracy: 1e-3)
    }

    func testFitOverlayOnlyStretchesShapesTheRendererTreatsAsCutouts() {
        let hexagon: WarpView = {
            var warp = WarpView(kind: .quad, points: [
                .init(x: 0.3, y: 0.2), .init(x: 0.7, y: 0.2),
                .init(x: 0.7, y: 0.8), .init(x: 0.3, y: 0.8)
            ])
            warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
                WarpEdgeControlPoint(side: 1, position: .init(x: 0.9, y: 0.5)),
                WarpEdgeControlPoint(side: 3, position: .init(x: 0.1, y: 0.5))
            ])
            return warp
        }()
        XCTAssertTrue(WarpMeshBuilder.usesPlanarCutout(hexagon))

        // A plain skewed quad pins the crop corners to its own corners, so the Fit overlay must
        // not draw it as an inscribed outline.
        let skewedQuad = WarpView(kind: .quad, points: [
            .init(x: 0.5, y: 0.1), .init(x: 0.9, y: 0.5),
            .init(x: 0.5, y: 0.9), .init(x: 0.1, y: 0.5)
        ])
        XCTAssertFalse(WarpMeshBuilder.usesPlanarCutout(skewedQuad))

        var bent = skewedQuad
        bent.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(side: 0, position: .init(x: 0.75, y: 0.25), curve: 0.6)
        ])
        XCTAssertFalse(WarpMeshBuilder.usesPlanarCutout(bent))
    }

    func testEditedEllipseInPlayAndOffCanvasMiniMap() async throws {
        let warp = WarpView(kind: .sphere, points: [
            .init(x: -0.25, y: 0.25), .init(x: 0.25, y: 0.25),
            .init(x: 0.25, y: 0.75), .init(x: -0.25, y: 0.75)
        ])
        let glyph = ShapeGlyph(warp: warp, canvasAspect: 16.0 / 9.0)
        let tile = CGRect(x: 0, y: 0, width: 40, height: 40)
        let fit = glyph.path(in: tile).boundingRect
        XCTAssertEqual(fit.width, 40, accuracy: 1e-5)
        XCTAssertEqual(fit.height, 22.5, accuracy: 1e-5)
        let bounds = CGRect(x: 0, y: 0, width: 1, height: 1).union(glyph.outline.boundingRect)
        let mini = glyph.path(in: tile, bounds: bounds).boundingRect
        XCTAssertEqual(mini.minX, 0, accuracy: 1e-5)
        XCTAssertEqual(mini.midY, 20, accuracy: 1e-5)
        XCTAssertEqual(mini.width, 16, accuracy: 1e-5)
        XCTAssertEqual(mini.height, 9, accuracy: 1e-5)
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
        let pool = try XCTUnwrap(store.videoPool)
        // Explicitly pause the live-mode pool (as happens on interruption/call/Siri), then verify resume restores playback.
        pool.setPlaying(false)
        XCTAssertFalse(pool.isPlaying)
        store.handleForegroundResume()
        XCTAssertTrue(pool.isPlaying)

        _ = store.appendClip(sceneID: store.activeSceneID)
        store.enterTimelinePreview()
        store.pause()
        store.handlePlaybackInterruption()
        store.handleForegroundResume()
        XCTAssertFalse(store.isPlaying)
        XCTAssertFalse(pool.isPlaying)
    }

    func testStudioParityAdjustFitShapesAndTimelineAutomation() async throws {
        let store = freshStore()

        // 1. Adjust parameters, presets & Fit mode
        store.applyAdjustPreset(SlotAdjustPreset.builtInPresets[1])
        XCTAssertEqual(store.activeSlot?.adjustParams.density, 0.72)
        store.setActiveSlotFitMode(.uniform)
        XCTAssertEqual(store.activeSlot?.adjustParams.fitMode, .uniform)
        let saved = try XCTUnwrap(store.saveCurrentAsAdjustPreset())
        XCTAssertEqual(store.customAdjustPresets.last?.id, saved.id)

        // 2. FX card toggle & primary param
        store.setFXKindEnabled(.tile, enabled: true, preCrop: true)
        XCTAssertEqual(store.activeSlot?.preCropFX.count, 1)
        store.setFXParam1(at: 0, value: 4.0, recordUndo: true)
        XCTAssertEqual(store.activeSlot?.fxStack[0].resolvedParam1, 4.0)
        store.setFXKindEnabled(.tile, enabled: false, preCrop: true)
        XCTAssertEqual(store.activeSlot?.preCropFX.count, 0)

        // 3. Add Shape templates (Cube adds 3 faces, Circle sets .sphere + toggleSphere + Flip + Rounded)
        let initialCount = store.document.mapping.warpViews.count
        store.addStudioShape(.cube)
        XCTAssertEqual(store.document.mapping.warpViews.count, initialCount + 3)
        store.addStudioShape(.circle)
        XCTAssertEqual(store.selectedWarp?.kind, .sphere)
        store.toggleSelectedWarpSphere()
        XCTAssertEqual(store.selectedWarp?.isSphere, true)
        store.flipSelectedWarpHorizontal()
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.uvFlipH, true)
        XCTAssertEqual(store.selectedWarp?.needsMeshWarp, true)

        // 4. Timeline parameter automation curve live evaluation during playback & scrubbing
        let slotID = try XCTUnwrap(store.activeSlot?.slotID)
        let clip = try XCTUnwrap(store.appendClip(sceneID: store.activeSceneID, durationTicks: 1800))
        store.addClipParamLane(clipID: clip.id, slotID: slotID, param: .opacity)
        var lane = try XCTUnwrap(store.clips.first?.paramLanes.first)
        lane.keyframes = [
            ParamKeyframe(time: 0.0, value: 0.0),
            ParamKeyframe(time: 1.0, value: 1.0)
        ]
        store.updateClipParamLane(clipID: clip.id, lane: lane, recordUndo: true)
        store.enterTimelinePreview()
        store.seek(toTicks: 900)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.opacity ?? -1, 0.5, accuracy: 0.01)

        // Flatten lane returns to flat constant value
        store.flattenClipParamLane(clipID: clip.id, laneID: lane.id)
        store.seek(toTicks: 1500)
        XCTAssertEqual(store.renderedDocument.play.slots.first?.opacity ?? -1, 0.0, accuracy: 0.01)

        // 5. Missing media banner dismiss & target-slot selection
        store.dismissMissingMediaBanner()
        XCTAssertTrue(store.missingMediaBannerDismissed)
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

    func testChristmasShelfLeadsInSeasonAndSearchFindsVisualsByTheme() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        func noon(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
            try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
        }
        let everyShelf = VisualBrowserCategory.shelves
        for inSeason in [try noon(2026, 11, 15), try noon(2026, 12, 13), try noon(2026, 12, 25), try noon(2027, 1, 6)] {
            let order = VisualBrowserCategory.shelves(on: inSeason, calendar: calendar)
            XCTAssertEqual(order.first, .christmas)
            XCTAssertEqual(order.count, everyShelf.count)
            XCTAssertEqual(Set(order), Set(everyShelf))
            XCTAssertEqual(Array(order.dropFirst()), everyShelf.filter { $0 != .christmas })
        }
        for outOfSeason in [try noon(2026, 11, 14), try noon(2027, 1, 7), try noon(2027, 7, 4)] {
            XCTAssertEqual(VisualBrowserCategory.shelves(on: outOfSeason, calendar: calendar), everyShelf)
        }
        XCTAssertEqual(everyShelf.last, .christmas)
        XCTAssertEqual(Set(VisualBrowserCategory.rows.flatMap { $0 }), Set(VisualBrowserCategory.allCases))
        XCTAssertEqual(VisualBrowserCategory.rows.flatMap { $0 }.count, VisualBrowserCategory.allCases.count)
        for shelf in everyShelf {
            XCTAssertEqual(Set(shelf.sources).count, shelf.sources.count, "\(shelf.title) lists a visual twice")
        }

        func item(_ shader: StarterShaderID) -> VisualBrowserItem {
            VisualBrowserItem(id: shader.rawValue, title: shader.displayName, subtitle: "Shader",
                              keywords: shader.browserKeywords, action: .shader(shader))
        }
        func find(_ query: String) -> Set<StarterShaderID> {
            Set(StarterShaderID.allCases.filter { item($0).matches(query) })
        }
        XCTAssertEqual(find("christmas"), Set(VisualBrowserCategory.christmas.sources))
        XCTAssertEqual(find("xmas").count, 12)
        XCTAssertEqual(find("snow"), [.firstSnow, .frostCrystals])
        XCTAssertEqual(find("  Snow   XMAS "), find("snow"))
        XCTAssertEqual(find("christmas tree"), [.tinselTree])
        XCTAssertEqual(find("neon"), Set(VisualBrowserCategory.neon.sources))
        XCTAssertTrue(find("fire").isSuperset(of: [.emberFire, .fireworks]))
        XCTAssertEqual(find(""), Set(StarterShaderID.allCases))
        XCTAssertTrue(find("no such visual").isEmpty)

        // A library visual is an ordinary slot source: it applies, undoes and survives export.
        let store = freshStore()
        store.setActiveShader(.tinselTree)
        XCTAssertEqual(store.activeSlot?.input, VisualInput(kind: .shader, name: "tinselTree"))
        let exported = try PresetLoader.decodeForEditing(from: store.makeExportDocument().data)
        XCTAssertEqual(exported.play.slots[store.activeSlotIndex].input.name, "tinselTree")
        XCTAssertEqual(VisualCatalog.resolve(exported.play.slots[store.activeSlotIndex].input), .starterShader(.tinselTree))
        XCTAssertEqual(PlayStyle.sourceTitle(for: exported.play.slots[store.activeSlotIndex].input), "Tinsel Tree")
        store.undo()
        XCTAssertNotEqual(store.activeSlot?.input.name, "tinselTree")
    }

    func testGranularAddPointBendRoundedFlipAndOffCanvasTransforms() async throws {
        let store = freshStore()
        let warp = try XCTUnwrap(store.selectedWarp)

        // 1. Add Point & Bend curve & tangent handle drag & delete with Undo
        let addedID = try XCTUnwrap(store.addEdgeControlPoint(
            warpID: warp.warpID,
            side: 0,
            insertIndex: 0,
            position: NormalizedPoint(x: 0.5, y: 0.12),
            initialCurve: 0.65
        ))
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.edgePoints.count, 1)
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.edgePoints.first?.curve ?? 0, 0.65, accuracy: 1e-5)

        store.setEdgeControlPointCurve(warpID: warp.warpID, pointID: addedID, curve: 0.9, recordUndo: true)
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.edgePoints.first?.curve ?? 0, 0.9, accuracy: 1e-5)

        store.updateEdgeControlPointHandle(
            warpID: warp.warpID,
            pointID: addedID,
            isOutHandle: true,
            handlePosition: NormalizedPoint(x: 0.72, y: 0.12),
            mirrorOpposite: true
        )
        XCTAssertNotNil(store.selectedWarp?.shapeGeometry.edgePoints.first?.outHandleOffset)
        XCTAssertNotNil(store.selectedWarp?.shapeGeometry.edgePoints.first?.inHandleOffset)

        // 2. Off-canvas corner dragging is no longer artificially pinned at canvasRect [0,1]
        store.updateCorner(
            warpID: warp.warpID,
            cornerIndex: 0,
            rawPoint: NormalizedPoint(x: -0.20, y: -0.15),
            threshold: 0.01,
            clampToCanvas: false
        )
        XCTAssertEqual(store.selectedWarp?.points[0].x ?? 0, -0.20, accuracy: 1e-5)
        XCTAssertEqual(store.selectedWarp?.points[0].y ?? 0, -0.15, accuracy: 1e-5)

        // 3. Per-corner Rounded mask + Flip H / V / Rotate 90 / Reset
        store.toggleSelectedWarpRoundedCorner(index: 1)
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.roundedCorners, [true, false, true, true])
        store.rotateSelectedWarpUV90()
        store.flipSelectedWarpHorizontal()
        store.flipSelectedWarpVertical()
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.uvRotationQuarterTurns, 1)
        XCTAssertTrue(store.selectedWarp?.shapeGeometry.uvFlipH == true)
        XCTAssertTrue(store.selectedWarp?.shapeGeometry.uvFlipV == true)
        store.resetSelectedWarpFlipAndRotation()
        XCTAssertFalse(store.selectedWarp?.shapeGeometry.hasUVTransform == true)

        // 4. Delete edge control point cleanly
        store.deleteEdgeControlPoint(warpID: warp.warpID, pointID: addedID)
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.edgePoints.count, 0)
        store.undo()
        XCTAssertEqual(store.selectedWarp?.shapeGeometry.edgePoints.count, 1)
    }

    func testExternalDisplaySceneAccessoryAndShowModeTransition() async throws {
        let store = freshStore()
        let externalView = ExternalProjectionView(store: store)

        // Map mode shows the external mapping alignment overlay on the projector.
        XCTAssertEqual(store.editorMode, .mapping)
        XCTAssertTrue(externalView.showsExternalMappingOverlay)

        // Switching to Play enters clean Show mode (no mapping grid/overlay on projector).
        store.editorMode = .play
        XCTAssertFalse(externalView.showsExternalMappingOverlay)

        // Returning to Map restores the external mapping overlay unless calibration test pattern or Timeline is active.
        store.editorMode = .mapping
        XCTAssertTrue(externalView.showsExternalMappingOverlay)
        store.setShowsTestPattern(true)
        XCTAssertFalse(externalView.showsExternalMappingOverlay)
        store.setShowsTestPattern(false)
        _ = store.appendClip(sceneID: store.activeSceneID)
        store.enterTimelinePreview()
        XCTAssertFalse(externalView.showsExternalMappingOverlay)
        store.exitTimelinePreview()
        XCTAssertTrue(externalView.showsExternalMappingOverlay)

        // On iOS 27+ (when built with Swift 6.4 / iOS 27 SDK), MainEditorHostingController registers the external display scene accessory.
        let host = MainEditorHostingController(rootView: RootEditorView(store: store))
        host.loadViewIfNeeded()
        #if compiler(>=6.4)
        if #available(iOS 27.0, *) {
            XCTAssertTrue(host.hasExternalDisplayAccessoryRegistration)
        }
        #endif
    }

    func testReleaseMetadataAndPrivacyManifest() throws {
        let bundle = Bundle.main
        let info = try XCTUnwrap(bundle.infoDictionary)
        // Answers Apple's export-compliance question so an upload doesn't wait on it.
        XCTAssertEqual(info["ITSAppUsesNonExemptEncryption"] as? Bool, false)
        let version = try XCTUnwrap(info["CFBundleShortVersionString"] as? String)
        let build = try XCTUnwrap(info["CFBundleVersion"] as? String)
        XCTAssertFalse(version.isEmpty || version.contains("$"), "Unresolved version \(version)")
        XCTAssertFalse(build.isEmpty || build.contains("$"), "Unresolved build \(build)")

        let url = try XCTUnwrap(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try XCTUnwrap(
            PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any]
        )
        XCTAssertEqual(manifest["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((manifest["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        XCTAssertEqual((manifest["NSPrivacyTrackingDomains"] as? [Any])?.count, 0)
        let accessed = try XCTUnwrap(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: accessed.compactMap { entry -> (String, [String])? in
            guard let type = entry["NSPrivacyAccessedAPIType"] as? String,
                  let codes = entry["NSPrivacyAccessedAPITypeReasons"] as? [String] else { return nil }
            return (type, codes)
        })
        XCTAssertEqual(reasons, [
            "NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1"],
            "NSPrivacyAccessedAPICategoryFileTimestamp": ["C617.1"],
            "NSPrivacyAccessedAPICategorySystemBootTime": ["35F9.1"],
        ])
    }

    func testBrandAssetsAndLaunchScreenStoryboard() throws {
        let bundle = Bundle.main
        let expectedColors = [
            "LaunchBackground",
            "ApexMapperObsidian",
            "ApexMapperWhite",
            "ApexMapperRed",
            "ApexMapperOrange",
            "ApexMapperYellow",
            "ApexMapperGreen",
            "ApexMapperCyan",
            "ApexMapperBlue",
            "ApexMapperViolet",
            "ApexMapperMagenta",
        ]
        for name in expectedColors {
            XCTAssertNotNil(UIColor(named: name, in: bundle, compatibleWith: nil), "Missing brand color \(name)")
        }

        let expectedImages = [
            "ApexMapperMark",
            "ApexMapperMarkLight",
            "ApexMapperLogo",
            "ApexMapperLogoLight",
            "ApexMapperHorizontal",
            "ApexMapperHorizontalLight",
            "ApexMapperWordmark",
            "ApexMapperWordmarkLight",
            "ApexMapperGlyph",
        ]
        for name in expectedImages {
            XCTAssertNotNil(UIImage(named: name, in: bundle, compatibleWith: nil), "Missing brand image \(name)")
        }

        // iOS cannot animate a launch screen, so the storyboard is only the launch background
        // and the in-app splash draws the logo on top of the same colour.
        let storyboard = UIStoryboard(name: "LaunchScreen", bundle: bundle)
        let vc = try XCTUnwrap(storyboard.instantiateInitialViewController())
        vc.loadViewIfNeeded()
        XCTAssertTrue(vc.view.subviews.isEmpty)
        let traits = UITraitCollection(userInterfaceStyle: .dark)
        let launchBackground = try XCTUnwrap(UIColor(named: "LaunchBackground", in: bundle, compatibleWith: traits))
        let storyboardBackground = try XCTUnwrap(vc.view.backgroundColor).resolvedColor(with: traits)
        XCTAssertEqual(storyboardBackground.cgColor.components, launchBackground.cgColor.components)
    }

    /// The splash has to leave the finished logo up long enough to read, and its masks have to
    /// line up with the logo image they reveal.
    func testLaunchSplashTimingAndGeometry() throws {
        XCTAssertGreaterThanOrEqual(SplashTiming.readable, 0.7)
        XCTAssertGreaterThanOrEqual(SplashTiming.fade, 0.2)
        XCTAssertLessThanOrEqual(SplashTiming.total, 3)

        // The logo image fills the brand canvas the masks are measured on, at the splash's shape.
        let logo = try XCTUnwrap(UIImage(named: SplashLogoArtwork.imageName, in: Bundle.main, compatibleWith: nil))
        let canvasAspect = SplashLogoArtwork.canvasSize.width / SplashLogoArtwork.canvasSize.height
        XCTAssertEqual(logo.size.width / logo.size.height, canvasAspect, accuracy: 0.01)
        XCTAssertEqual(LaunchSplashMetrics.logoWidth / LaunchSplashMetrics.logoHeight, canvasAspect, accuracy: 0.01)

        // Every part of the build ends by buildDuration, when the image is drawn whole.
        let end = SplashLogoArtwork.buildDuration
        XCTAssertTrue(SplashLogoArtwork.isComplete(at: end))
        XCTAssertFalse(SplashLogoArtwork.isComplete(at: end - 0.01))
        XCTAssertEqual(SplashLogoArtwork.edgeProgress(at: end), 1)
        XCTAssertEqual(SplashLogoArtwork.gridProgress(at: end), 1)
        XCTAssertEqual(SplashLogoArtwork.sparkOpacity(edgeProgress: SplashLogoArtwork.edgeProgress(at: end)), 0)
        let letters = SplashLogoArtwork.letterSpans
        XCTAssertEqual(letters.count, "APEXMAPPER".count)
        XCTAssertEqual(SplashLogoArtwork.letterProgress(letters.count - 1, at: end), 1, accuracy: 0.0001)
        XCTAssertEqual(SplashLogoArtwork.edgeProgress(at: 0), 0)
        XCTAssertEqual(SplashLogoArtwork.letterProgress(0, at: SplashLogoArtwork.wordmarkStart), 0)

        // Letter cells sit side by side inside the wordmark strip without overlapping.
        let cells = letters.map(SplashLogoArtwork.letterCell)
        for (left, right) in zip(cells, cells.dropFirst()) {
            XCTAssertLessThanOrEqual(left.maxX, right.minX)
        }
        let canvas = CGRect(origin: .zero, size: SplashLogoArtwork.canvasSize)
        XCTAssertTrue(cells.allSatisfy { canvas.contains($0) })

        // The sweep starts at the top apex and travels clockwise along the middle of the edges.
        let top = SplashLogoArtwork.sweepFront(progress: 0)
        XCTAssertEqual(top.x, SplashLogoArtwork.centre.x, accuracy: 0.001)
        XCTAssertEqual(top.y, SplashLogoArtwork.centre.y - SplashLogoArtwork.edgeMidRadius, accuracy: 0.001)
        let right = SplashLogoArtwork.sweepFront(progress: 0.25)
        XCTAssertEqual(right.x, SplashLogoArtwork.centre.x + SplashLogoArtwork.edgeMidRadius, accuracy: 0.001)
        XCTAssertEqual(right.y, SplashLogoArtwork.centre.y, accuracy: 0.001)
    }

    /// The finished splash frame must be the brand logo itself, pixel for pixel.
    func testSplashFinishedFrameIsTheBrandLogo() throws {
        let logo = try XCTUnwrap(UIImage(named: SplashLogoArtwork.imageName, in: Bundle.main, compatibleWith: nil))
        // Compared at the image's own pixel size, so neither side is resampled.
        let size = CGSize(width: logo.size.width * logo.scale, height: logo.size.height * logo.scale)

        func pixels(_ content: some View) throws -> [UInt8] {
            let renderer = ImageRenderer(content: content.frame(width: size.width, height: size.height))
            renderer.scale = 1
            let image = try XCTUnwrap(renderer.cgImage)
            let width = Int(size.width), height = Int(size.height)
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            let context = try XCTUnwrap(CGContext(
                data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return bytes
        }

        let reference = try pixels(Image(uiImage: logo).resizable().interpolation(.high))
        let finished = try pixels(SplashLogoFrame(time: SplashLogoArtwork.buildDuration, image: Image(uiImage: logo)))
        let blank = try pixels(SplashLogoFrame(time: 0, image: Image(uiImage: logo)))
        let halfway = try pixels(SplashLogoFrame(time: SplashLogoArtwork.buildDuration / 2, image: Image(uiImage: logo)))

        XCTAssertGreaterThan(reference.reduce(0) { $0 + Int($1) }, 0)
        let worst = zip(reference, finished).map { abs(Int($0) - Int($1)) }.max() ?? 0
        XCTAssertLessThanOrEqual(worst, 2, "The finished splash frame differs from the logo image")

        // The build really is a build: nothing at the start, part of the logo halfway.
        let lit: ([UInt8]) -> Int = { $0.reduce(0) { $0 + Int($1) } }
        XCTAssertEqual(lit(blank), 0)
        XCTAssertGreaterThan(lit(halfway), 0)
        XCTAssertLessThan(lit(halfway), lit(finished))
    }

    func testBrandFooterVersionText() {
        XCTAssertEqual(
            BrandFooter.versionText(info: ["CFBundleShortVersionString": "0.1.0", "CFBundleVersion": "56"]),
            "Version 0.1.0 (56)"
        )
        XCTAssertEqual(BrandFooter.versionText(info: ["CFBundleShortVersionString": "0.1.0"]), "Version 0.1.0")
        XCTAssertEqual(BrandFooter.versionText(info: ["CFBundleVersion": "56"]), "Build 56")
        XCTAssertEqual(BrandFooter.versionText(info: [:]), "Apex Mapper")
    }

    func testPhotosImportCopiesMovieAndSetsBackgroundFromData() throws {
        let source = FileManager.default.temporaryDirectory.appendingPathComponent("IMG_0001.MOV")
        try Data([1, 2, 3]).write(to: source)
        defer { try? FileManager.default.removeItem(at: source) }
        let movie = PickedMovie(url: try PickedMovie.copyToTemporaryFolder(source))
        XCTAssertEqual(movie.url.lastPathComponent, "IMG_0001.MOV")
        XCTAssertEqual(try Data(contentsOf: movie.url), Data([1, 2, 3]))
        movie.discard()
        XCTAssertFalse(FileManager.default.fileExists(atPath: movie.url.deletingLastPathComponent().path))

        let store = freshStore()
        let png = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).pngData { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
        store.setMappingBackgroundImage(data: png)
        XCTAssertNotNil(store.mappingBackgroundImage)
        store.clearMappingBackgroundImage()
        store.setMappingBackgroundImage(data: Data([0]))
        XCTAssertNil(store.mappingBackgroundImage)
        XCTAssertEqual(store.lastOperationError, "Could not load selected image.")
    }

    func testImportedImagesShowInMediaAndCanBeDeleted() throws {
        let store = freshStore()
        let png = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 4)).pngData { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 4)) }
        let input = try store.mediaStore.importImage(data: png, suggestedName: "Wall \(UUID().uuidString)")
        let url = try XCTUnwrap(store.mediaStore.resolveImageURL(for: input))
        defer { try? FileManager.default.removeItem(at: url) }

        XCTAssertTrue(VisualBrowserView.isImage(url))
        XCTAssertFalse(VisualBrowserView.isImage(URL(fileURLWithPath: "/x/clip.mov")))
        XCTAssertTrue(VisualBrowserView.input(input, refersTo: url))
        XCTAssertFalse(VisualBrowserView.input(VisualInput(kind: .shader, name: input.name), refersTo: url))
        XCTAssertEqual(VisualBrowserItem(id: "m", title: "t", subtitle: "s", action: .localFile(url)).deletableURL, url)
        XCTAssertNil(VisualBrowserItem(id: "d", title: "t", subtitle: "s", action: .demoLoop).deletableURL)
        XCTAssertTrue(store.mediaStore.importedMedia().contains(url))

        store.addSlot()
        let slot = try XCTUnwrap(store.activeSlot)
        XCTAssertTrue(store.setSlotInput(input, sceneID: store.activeSceneID, slotID: slot.slotID))
        XCTAssertTrue(store.missingMediaInputs.isEmpty)

        XCTAssertFalse(store.isMissingMedia(input))

        let revision = store.mediaRevision
        try store.mediaStore.deleteMedia(at: url)
        store.mediaFilesDidChange()
        XCTAssertEqual(store.mediaRevision, revision + 1, "thumbnails key their loads on this, so a delete must bump it")
        XCTAssertEqual(store.missingMediaInputs, [input], "a deleted image in use shows the missing-media banner")
        XCTAssertTrue(store.isMissingMedia(input), "the Play strip tile shows its missing-media badge")
        XCTAssertTrue(store.selectFirstMissingMediaSlot())
        XCTAssertEqual(store.activeSlot?.slotID, slot.slotID)
    }

    func testInterfaceStylePreferenceMigrationAndClassicFallback() throws {
        // Legacy saved StudioPreferences JSON without `interfaceStyle` must decode cleanly to `.focus`.
        let legacyJSON = #"{"showBorder":true,"targetFPS":30,"enableMaskMode":true}"#
        let decoded = try JSONDecoder().decode(StudioPreferences.self, from: Data(legacyJSON.utf8))
        XCTAssertEqual(decoded.interfaceStyle, .focus)
        XCTAssertTrue(decoded.showBorder)
        XCTAssertEqual(decoded.targetFPS, 30)
        XCTAssertTrue(decoded.enableMaskMode)

        var classicPrefs = decoded
        classicPrefs.interfaceStyle = .classic
        let roundTripped = try JSONDecoder().decode(StudioPreferences.self, from: JSONEncoder().encode(classicPrefs))
        XCTAssertEqual(roundTripped.interfaceStyle, .classic)
    }

    func testFocusXYPadCameraAutoFitAndMapPadGeometryMath() async throws {
        let store = freshStore()
        let warp = try XCTUnwrap(store.selectedWarp)

        // 1. FocusXYPair round-trips Color, Motion (signed speed), and Light cleanly
        var params = SlotAdjustParams.default
        FocusXYPair.color.apply(x: 0.75, y: 0.9, to: &params)
        XCTAssertEqual(FocusXYPair.color.normalizedPoint(from: params).x, 0.75, accuracy: 1e-6)
        XCTAssertEqual(FocusXYPair.color.normalizedPoint(from: params).y, 0.9, accuracy: 1e-6)
        XCTAssertEqual(FocusXYPair.color.formattedX(from: params), "270°")

        FocusXYPair.motion.apply(x: 0.25, y: 0.8, to: &params)
        XCTAssertEqual(params.speed, -0.5, accuracy: 1e-6)
        XCTAssertEqual(params.density, 0.8, accuracy: 1e-6)
        XCTAssertEqual(FocusXYPair.motion.formattedX(from: params), "-50%")

        FocusXYPair.light.apply(x: 0.65, y: 0.4, to: &params)
        XCTAssertEqual(params.brightness, 0.65, accuracy: 1e-6)
        XCTAssertEqual(params.glow, 0.4, accuracy: 1e-6)

        // 2. FocusCameraMath zooms into starter cube and detects off-preview clipped pins
        let previewSize = CGSize(width: 393, height: 340)
        let fittedVP = FocusCameraMath.viewportFittingSurfaces(
            in: previewSize,
            aspect: store.effectiveCanvasAspectRatio,
            warps: store.document.mapping.warpViews,
            inset: 10,
            coverage: 0.84,
            includePins: true
        )
        XCTAssertGreaterThan(fittedVP.zoom, 1.1)
        XCTAssertFalse(
            FocusCameraMath.hasClippedPins(
                warp: warp,
                in: previewSize,
                aspect: store.effectiveCanvasAspectRatio,
                viewport: fittedVP,
                inset: 10
            )
        )
        var offscreenWarp = warp
        offscreenWarp.points[0] = NormalizedPoint(x: 0.5, y: 2.2)
        XCTAssertTrue(
            FocusCameraMath.hasClippedPins(
                warp: offscreenWarp,
                in: previewSize,
                aspect: store.effectiveCanvasAspectRatio,
                viewport: fittedVP,
                inset: 10
            )
        )

        // 3. MapPadGeometryMath: surface move, 10:1 precision corner nudge, and Warp edge bend creation/reuse
        let movedSurface = try XCTUnwrap(
            MapPadGeometryMath.applyingPadDelta(
                to: warp,
                mode: .position,
                cornerIndex: 4,
                sideIndex: 0,
                edgePointID: "unused",
                deltaX: 0.05,
                deltaY: -0.04,
                allWarps: store.document.mapping.warpViews,
                canvasRect: store.document.mapping.canvasRect,
                snapEnabled: false,
                precision: false,
                zoom: 1.0
            )
        )
        XCTAssertEqual(movedSurface.warp.points[0].x, warp.points[0].x + 0.05, accuracy: 1e-6)
        XCTAssertEqual(movedSurface.warp.points[0].y, warp.points[0].y - 0.04, accuracy: 1e-6)

        let fineCorner = try XCTUnwrap(
            MapPadGeometryMath.applyingPadDelta(
                to: warp,
                mode: .position,
                cornerIndex: 0,
                sideIndex: 0,
                edgePointID: "unused",
                deltaX: 0.1,
                deltaY: 0.0,
                allWarps: store.document.mapping.warpViews,
                canvasRect: store.document.mapping.canvasRect,
                snapEnabled: true,
                precision: true,
                zoom: 1.0
            )
        )
        // 10:1 precision scales delta by 0.1 and bypasses magnetic snapping
        XCTAssertEqual(fineCorner.warp.points[0].x, warp.points[0].x + 0.01, accuracy: 1e-6)

        let bendID = "bend-top-1"
        let bentOnce = try XCTUnwrap(
            MapPadGeometryMath.applyingPadDelta(
                to: warp,
                mode: .warp,
                cornerIndex: 4,
                sideIndex: 0,
                edgePointID: bendID,
                deltaX: 0.0,
                deltaY: -0.06,
                allWarps: store.document.mapping.warpViews,
                canvasRect: store.document.mapping.canvasRect,
                snapEnabled: false,
                precision: false,
                zoom: 1.0
            )
        )
        XCTAssertEqual(bentOnce.activeEdgeID, bendID)
        XCTAssertEqual(bentOnce.warp.shapeGeometry.edgePoints.count, 1)
        let bentTwice = try XCTUnwrap(
            MapPadGeometryMath.applyingPadDelta(
                to: bentOnce.warp,
                mode: .warp,
                cornerIndex: 4,
                sideIndex: 0,
                edgePointID: bendID,
                deltaX: 0.02,
                deltaY: -0.02,
                allWarps: store.document.mapping.warpViews,
                canvasRect: store.document.mapping.canvasRect,
                snapEnabled: false,
                precision: false,
                zoom: 1.0
            )
        )
        XCTAssertEqual(bentTwice.warp.shapeGeometry.edgePoints.count, 1, "Second drag must reuse existing edge bend point")

        // 4. Single-undo surface Mask mode (`Off | Inside | Cutout`)
        store.setActiveSlotSurfaceMaskMode(warpID: warp.warpID, mode: .cutout)
        XCTAssertEqual(store.activeSlot?.maskWarpIDs, [warp.warpID])
        XCTAssertEqual(store.activeSlot?.maskInverse, true)
        store.setActiveSlotSurfaceMaskMode(warpID: warp.warpID, mode: .inside)
        XCTAssertEqual(store.activeSlot?.maskWarpIDs, [warp.warpID])
        XCTAssertEqual(store.activeSlot?.maskInverse, false)
        store.undo()
        XCTAssertEqual(store.activeSlot?.maskInverse, true)
        store.undo()
        XCTAssertEqual(store.activeSlot?.maskWarpIDs, [])
    }

    func testFocusReviewFollowUpsClassicSwitchAndAccessibilityStepping() async throws {
        let store = freshStore()

        // 1. Switching to Classic from Show while timeline preview is active must exit preview cleanly.
        let scene = store.captureScene(name: "Scene 2")
        XCTAssertNotNil(store.appendClip(sceneID: scene.id))
        store.enterTimelinePreview()
        XCTAssertTrue(store.isTimelinePreviewActive)

        store.setInterfaceStyle(.classic)
        XCTAssertEqual(store.preferences.interfaceStyle, .classic)
        XCTAssertFalse(store.isTimelinePreviewActive, "Switching to Classic must exit timeline preview")
        XCTAssertFalse(store.isPlaying)
        XCTAssertEqual(store.scenes.count, 2)

        store.setInterfaceStyle(.focus)
        XCTAssertEqual(store.preferences.interfaceStyle, .focus)

        // 2. FocusXYPair VoiceOver stepping clamps properly and reset only touches the active pair.
        var params = SlotAdjustParams.default
        FocusXYPair.color.apply(x: 0.98, y: 0.02, to: &params)
        FocusXYPair.light.apply(x: 0.72, y: 0.35, to: &params)

        let steppedColor = FocusXYPair.color.stepped(dx: 0.05, dy: -0.05, from: params)
        XCTAssertEqual(steppedColor.hue, 1.0, accuracy: 1e-6)
        XCTAssertEqual(steppedColor.saturation, 0.0, accuracy: 1e-6)
        XCTAssertEqual(steppedColor.brightness, 0.72, accuracy: 1e-6)

        var resetColor = steppedColor
        FocusXYPair.color.reset(in: &resetColor)
        XCTAssertEqual(resetColor.hue, SlotAdjustParams.default.hue, accuracy: 1e-6)
        XCTAssertEqual(resetColor.saturation, SlotAdjustParams.default.saturation, accuracy: 1e-6)
        XCTAssertEqual(resetColor.brightness, 0.72, accuracy: 1e-6)

        // 3. Clearing warp selection leaves selectedWarp nil and selecting a corner tracks accurately.
        let warpID = try XCTUnwrap(store.document.mapping.warpViews.first?.warpID)
        store.selectWarp(nil)
        XCTAssertNil(store.selectedWarp)
        XCTAssertNil(store.selectedCornerIndex)

        store.selectWarp(warpID)
        store.selectCorner(2)
        XCTAssertEqual(store.selectedWarp?.warpID, warpID)
        XCTAssertEqual(store.selectedCornerIndex, 2)

        // 4. Undo / Redo on the same surface preserves the active corner target.
        let originalCorner = try XCTUnwrap(store.selectedWarp?.points[2])
        store.beginUndoGroup()
        store.updateCorner(
            warpID: warpID,
            cornerIndex: 2,
            rawPoint: NormalizedPoint(x: originalCorner.x + 0.04, y: originalCorner.y + 0.03),
            threshold: 0
        )
        store.endUndoGroup()
        store.undo()
        XCTAssertEqual(store.selectedWarp?.warpID, warpID)
        XCTAssertEqual(store.selectedCornerIndex, 2)
        store.redo()
        XCTAssertEqual(store.selectedWarp?.warpID, warpID)
        XCTAssertEqual(store.selectedCornerIndex, 2)
    }

    func testSharedPaletteFollowsInterfaceStyle() async throws {
        let store = freshStore()
        defer { store.setInterfaceStyle(.focus) }

        store.setInterfaceStyle(.classic)
        XCTAssertEqual(ApexTheme.interfaceStyle, .classic)
        let classicAction = ApexTheme.Palette.action
        XCTAssertEqual(ApexTheme.Palette.onAction, .white)
        XCTAssertEqual(ApexTheme.mappingHex("#4D469E"), "#4D469E", "Classic keeps the factory violet")
        XCTAssertEqual(ShowSceneColor.name(0), "Violet")

        store.setInterfaceStyle(.focus)
        XCTAssertEqual(ApexTheme.interfaceStyle, .focus)
        XCTAssertNotEqual(ApexTheme.Palette.action, classicAction)
        XCTAssertNotEqual(ApexTheme.Palette.onAction, .white, "Volt fills need dark text")
        XCTAssertEqual(ApexTheme.mappingHex("#4d469e"), "#0B5F73")
        XCTAssertEqual(ApexTheme.mappingHex("#6259B8"), "#0E7C96")
        XCTAssertEqual(ApexTheme.mappingHex("#FF8800"), "#FF8800", "A colour the person picked is left alone")
        XCTAssertEqual(ShowSceneColor.name(0), "Cyan")
        XCTAssertEqual(ShowSceneColor.name(5), "Slate")
        XCTAssertEqual(ShowSceneColor.hex(forIndex: 0), "#8B5CF6", "The saved swatch hex never changes")
    }

    func testSlideDirectionPadVelocityUndoClampingAndRoundTrip() async throws {
        let store = freshStore()
        store.addFXToActiveSlot(.rotate)
        store.addFXToActiveSlot(.slide)

        let slideIndex = 1
        let initial = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertNil(initial.params[PostFXKind.slideVerticalSpeedKey])
        XCTAssertEqual(initial.resolvedSlideSpeedY, 0.0)

        // Updating horizontal speed with speedY = 0 keeps legacy speedY key absent
        store.setFXSlideVelocity(at: slideIndex, speedX: 0.4, speedY: 0.0)
        let afterHorizontal = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(afterHorizontal.params["speed"] ?? 0, 0.4, accuracy: 1e-6)
        XCTAssertNil(afterHorizontal.params[PostFXKind.slideVerticalSpeedKey])

        // Grouped undo edit for diagonal velocity
        store.pushUndoSnapshot()
        store.setFXSlideVelocity(at: slideIndex, speedX: -0.6, speedY: 0.45)
        let afterDiag = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(afterDiag.resolvedParam1, -0.6, accuracy: 1e-6)
        XCTAssertEqual(afterDiag.resolvedSlideSpeedY, 0.45, accuracy: 1e-6)

        store.undo()
        let undone = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(undone.params["speed"] ?? 0, 0.4, accuracy: 1e-6)
        XCTAssertNil(undone.params[PostFXKind.slideVerticalSpeedKey])

        store.redo()
        let redone = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(redone.resolvedParam1, -0.6, accuracy: 1e-6)
        XCTAssertEqual(redone.resolvedSlideSpeedY, 0.45, accuracy: 1e-6)

        // Clamping out-of-range values and ignoring non-finite / non-Slide indices
        store.setFXSlideVelocity(at: slideIndex, speedX: 3.2, speedY: -2.5)
        let clamped = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(clamped.resolvedParam1, 1.0, accuracy: 1e-6)
        XCTAssertEqual(clamped.resolvedSlideSpeedY, -1.0, accuracy: 1e-6)

        store.setFXSlideVelocity(at: slideIndex, speedX: .nan, speedY: 0.2)
        let afterNaN = try XCTUnwrap(store.activeSlot?.fxStack[slideIndex])
        XCTAssertEqual(afterNaN.resolvedParam1, 1.0, accuracy: 1e-6)
        XCTAssertEqual(afterNaN.resolvedSlideSpeedY, -1.0, accuracy: 1e-6)

        let rotateBefore = try XCTUnwrap(store.activeSlot?.fxStack[0])
        store.setFXSlideVelocity(at: 0, speedX: 0.5, speedY: 0.5)
        XCTAssertEqual(store.activeSlot?.fxStack[0], rotateBefore)

        // Encode / decode round trip preserves speedY intact
        let encoded = try JSONEncoder().encode(store.document)
        let decoded = try JSONDecoder().decode(MappingDocument.self, from: encoded)
        let decodedSlide = try XCTUnwrap(decoded.play.slots[store.activeSlotIndex].fxStack[slideIndex])
        XCTAssertEqual(decodedSlide.resolvedParam1, 1.0, accuracy: 1e-6)
        XCTAssertEqual(decodedSlide.resolvedSlideSpeedY, -1.0, accuracy: 1e-6)
    }

    @MainActor
    func testAppearanceSyncClearsPresentedSheetStyleWhenSwitchingDarkToSystem() {
        let original = ApexTheme.appearance
        defer { ApexTheme.appearance = original }

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()

        let sheet = UIHostingController(rootView: GeneralSettingsSheet(store: ProjectStore.shared))
        root.present(sheet, animated: false)

        ApexTheme.appearance = .dark
        ApexTheme.applyUserInterfaceStyle(ApexTheme.userInterfaceStyle, to: window)
        XCTAssertEqual(window.overrideUserInterfaceStyle, .dark)
        XCTAssertEqual(sheet.overrideUserInterfaceStyle, .dark)

        // Switching Dark -> System while General Settings is open must clear the sheet's override immediately.
        ApexTheme.appearance = .system
        ApexTheme.applyUserInterfaceStyle(ApexTheme.userInterfaceStyle, to: window)
        XCTAssertEqual(window.overrideUserInterfaceStyle, .unspecified)
        XCTAssertEqual(root.overrideUserInterfaceStyle, .unspecified)
        XCTAssertEqual(sheet.overrideUserInterfaceStyle, .unspecified)
    }
}
