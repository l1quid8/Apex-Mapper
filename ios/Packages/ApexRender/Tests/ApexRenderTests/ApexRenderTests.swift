import XCTest
import Metal
import ApexCore
import ApexMedia
@testable import ApexRender

final class ApexRenderTests: XCTestCase {
    func testUniformMemoryLayoutsMatchMetalSpec() {
        XCTAssertEqual(MemoryLayout<WarpUniforms>.stride, 128)
        XCTAssertEqual(MemoryLayout<WarpMeshVertex>.stride, 24) // position, uv, shape (float2 each)
        XCTAssertEqual(MemoryLayout<ProceduralUniforms>.stride, 48)
        XCTAssertEqual(MemoryLayout<CropUniforms>.stride, 16)
        XCTAssertEqual(MemoryLayout<FXUniforms>.stride, 32)
        XCTAssertEqual(MemoryLayout<TestPatternUniforms>.stride, 16)
    }

    func testSceneBuilderCompilesBackToFrontBatchesAndSkipsInvisibleQuads() {
        var doc = PresetLoader.makeBuiltIn(.starterCube)
        // Hide the second warp and verify it is excluded from draw commands
        doc.mapping.warpViews[1].isVisible = false
        let selectedID = doc.mapping.warpViews[0].warpID

        let batches = RenderSceneBuilder.buildBatches(document: doc, selectedWarpID: selectedID)
        XCTAssertEqual(batches.count, 1)
        XCTAssertEqual(batches[0].shader, .discoTexture)
        XCTAssertEqual(batches[0].quads.count, 2)
        XCTAssertTrue(batches[0].quads[0].isSelected)
        XCTAssertFalse(batches[0].quads[1].isSelected)
    }

    func testSceneBuilderCompilesVideoSourceCropAndSplitFXChains() {
        var doc = PresetLoader.makeBuiltIn(.calibrationQuad)
        doc.play.slots[0].input = VisualInput(kind: .video, name: "demo-16x91", ext: "mp4")
        doc.play.slots[0].cropRect = NormalizedRect(x: 0.5, y: 0.5, w: 0.5, h: 0.5)
        doc.play.slots[0].fxStack = [
            FXItem.make(.tile, isEnabled: true, intensity: 1.0, param1: 2.0),
            FXItem.make(.invert, isEnabled: false, intensity: 1.0),
            FXItem.make(.crt, isEnabled: true, intensity: 0.8, param1: 1.0)
        ]
        doc.play.slots[0].fxCropSplitIndex = 2

        let batches = RenderSceneBuilder.buildBatches(document: doc)
        XCTAssertEqual(batches.count, 1)
        let batch = batches[0]
        XCTAssertEqual(batch.source, .video(name: "demo-16x91", ext: "mp4", fallback: .calibrationGrid))
        XCTAssertFalse(batch.isUnitCrop)
        XCTAssertEqual(batch.preCropFX.map(\.kind), [.tile])
        XCTAssertEqual(batch.postCropFX.map(\.kind), [.crt])
    }

    func testUnavailableVideoStaysDarkAndMissingThumbnailCanRecover() async throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("Metal unavailable on this host")
        }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let media = MediaAssetStore(mediaDirectory: directory)
        let thumbnails = try XCTUnwrap(ThumbnailRenderer(device: device, mediaStore: media))
        let video = VisualInput(kind: .video, name: MediaAssetStore.demoLoopName, ext: "mp4")
        var doc = PresetLoader.makeBuiltIn(.calibrationQuad)
        doc.play.slots[0].input = video
        doc.play.slots[0].fxStack = [FXItem.make(.invert)]
        let target = try makeRenderTarget(device: device, size: 32)
        let stencil = try makeStencilTarget(device: device, size: 32)
        let batches = RenderSceneBuilder.buildBatches(document: doc)
        XCTAssertEqual(batches.count, 1)
        XCTAssertTrue(renderer.renderOffscreen(batches: batches, targetTexture: target, stencilTexture: stencil))
        for y in 0..<32 {
            for x in 0..<32 {
                let px = readBGRA(from: target, x: x, y: y)
                XCTAssertEqual(max(px.r, px.g, px.b), 0)
            }
        }
        let request = ThumbnailRequest.source(video, elapsed: 0.25)
        let size = CGSize(width: 96, height: 64)
        let missing = await thumbnails.cgImage(for: request, size: size)
        XCTAssertNil(missing)
        _ = try media.ensureDemoLoopVideo()
        let recovered = await thumbnails.cgImage(for: request, size: size)
        XCTAssertTrue(hasNonBlackPixels(try XCTUnwrap(recovered)))
    }

    func testMetalShaderLibraryCompilesWhenGPUAvailable() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available in this environment")
        }
        let library = try ApexMetalRenderer.makeShaderLibrary(device: device)
        XCTAssertNotNil(library.makeFunction(name: "apex_fullscreen_vertex"))
        XCTAssertNotNil(library.makeFunction(name: "apex_procedural_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_crop_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_post_fx_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_quad_warp_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_quad_mask_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_test_pattern_fragment"))

        let renderer = ApexMetalRenderer(device: device, mode: .editor)
        XCTAssertNotNil(renderer)
    }

    func testSplitPreCropVsPostCropFXProducesDistinctExpectedGPUOutput() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        // Build a 64x64 4-quadrant BGRA source texture:
        // TL = Red (255,0,0), TR = Green (0,255,0), BL = Blue (0,0,255), BR = White (255,255,255)
        let size = 64
        let sourceTex = try makeFourQuadrantTexture(device: device, size: size)
        let targetPre = try makeRenderTarget(device: device, size: size)
        let targetPost = try makeRenderTarget(device: device, size: size)
        let stencilTex = try makeStencilTarget(device: device, size: size)

        let fullUnitQuad = WarpView(
            warpID: "Q-UNIT",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0, y: 0),
                NormalizedPoint(x: 1, y: 0),
                NormalizedPoint(x: 1, y: 1),
                NormalizedPoint(x: 0, y: 1)
            ]
        )

        // Slot cropped to the BR quadrant (White), with a 2x2 Tile effect
        func makeDoc(splitIndex: Int) -> MappingDocument {
            let slot = VisualSlot(
                slotID: "S-1",
                name: "Test",
                input: VisualInput(kind: .video, name: "synthetic", ext: "mp4"),
                cropRect: NormalizedRect(x: 0.5, y: 0.5, w: 0.5, h: 0.5),
                opacity: 1.0,
                selectedWarpIDs: ["Q-UNIT"],
                fxStack: [FXItem.make(.tile, isEnabled: true, intensity: 1.0, param1: 2.0)],
                fxCropSplitIndex: splitIndex
            )
            return MappingDocument(
                name: "FX Split Test",
                mapping: MappingSection(canvasRect: .unit, warpViews: [fullUnitQuad]),
                play: PlaySection(activeSlotIndex: 0, slots: [slot])
            )
        }

        // Case A: fxCropSplitIndex = 1 -> Tile(2x2) runs BEFORE cropping BR -> BR contains a full mini 4-quadrant copy,
        // so its top-left pixel (x=8, y=8) must be RED.
        let preBatches = RenderSceneBuilder.buildBatches(document: makeDoc(splitIndex: 1))
        XCTAssertTrue(renderer.renderOffscreen(
            batches: preBatches,
            targetTexture: targetPre,
            stencilTexture: stencilTex,
            elapsed: 0
        ) { _ in sourceTex })
        let prePixel = readBGRA(from: targetPre, x: 8, y: 8)
        XCTAssertGreaterThan(prePixel.r, 220, "Pre-crop 2x2 tile then BR crop should put RED at top-left")
        XCTAssertLessThan(prePixel.g, 35)
        XCTAssertLessThan(prePixel.b, 35)

        // Case B: fxCropSplitIndex = 0 -> Crop BR (pure WHITE) FIRST, then Tile(2x2) -> still pure WHITE everywhere!
        let postBatches = RenderSceneBuilder.buildBatches(document: makeDoc(splitIndex: 0))
        XCTAssertTrue(renderer.renderOffscreen(
            batches: postBatches,
            targetTexture: targetPost,
            stencilTexture: stencilTex,
            elapsed: 0
        ) { _ in sourceTex })
        let postPixel = readBGRA(from: targetPost, x: 8, y: 8)
        XCTAssertGreaterThan(postPixel.r, 220, "Post-crop 2x2 tile on pure WHITE BR crop should stay WHITE")
        XCTAssertGreaterThan(postPixel.g, 220)
        XCTAssertGreaterThan(postPixel.b, 220)
    }

    func testInvertPostFXInvertsRedSourceToCyanOnGPU() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let size = 32
        let sourceTex = try makeFourQuadrantTexture(device: device, size: size)
        let targetTex = try makeRenderTarget(device: device, size: size)
        let stencilTex = try makeStencilTarget(device: device, size: size)

        let fullUnitQuad = WarpView(
            warpID: "Q-UNIT",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0, y: 0),
                NormalizedPoint(x: 1, y: 0),
                NormalizedPoint(x: 1, y: 1),
                NormalizedPoint(x: 0, y: 1)
            ]
        )
        // Crop TL (Red) + post-crop Invert -> Cyan (0, 255, 255)
        let slot = VisualSlot(
            slotID: "S-INV",
            name: "Invert",
            input: VisualInput(kind: .video, name: "synthetic", ext: "mp4"),
            cropRect: NormalizedRect(x: 0.0, y: 0.0, w: 0.5, h: 0.5),
            opacity: 1.0,
            selectedWarpIDs: ["Q-UNIT"],
            fxStack: [FXItem.make(.invert, isEnabled: true, intensity: 1.0)],
            fxCropSplitIndex: 0
        )
        let doc = MappingDocument(
            name: "Invert Test",
            mapping: MappingSection(canvasRect: .unit, warpViews: [fullUnitQuad]),
            play: PlaySection(activeSlotIndex: 0, slots: [slot])
        )

        let batches = RenderSceneBuilder.buildBatches(document: doc)
        XCTAssertTrue(renderer.renderOffscreen(
            batches: batches,
            targetTexture: targetTex,
            stencilTexture: stencilTex,
            elapsed: 0
        ) { _ in sourceTex })

        let px = readBGRA(from: targetTex, x: 16, y: 16)
        XCTAssertLessThan(px.r, 25)
        XCTAssertGreaterThan(px.g, 230)
        XCTAssertGreaterThan(px.b, 230)
    }

    func testRotateAndSlideRespectIntensityContractAndZeroIsNoOp() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let size = 64
        let sourceTex = try makeFourQuadrantTexture(device: device, size: size)
        let targetTex = try makeRenderTarget(device: device, size: size)
        let stencilTex = try makeStencilTarget(device: device, size: size)

        let fullUnitQuad = WarpView(
            warpID: "Q-UNIT",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0, y: 0),
                NormalizedPoint(x: 1, y: 0),
                NormalizedPoint(x: 1, y: 1),
                NormalizedPoint(x: 0, y: 1)
            ]
        )

        func renderFX(_ item: FXItem, elapsed: Float) -> Bool {
            let slot = VisualSlot(
                slotID: "S-FX",
                name: "FX",
                input: VisualInput(kind: .video, name: "synthetic", ext: "mp4"),
                cropRect: .unit,
                opacity: 1.0,
                selectedWarpIDs: ["Q-UNIT"],
                fxStack: [item],
                fxCropSplitIndex: 0
            )
            let doc = MappingDocument(
                name: "FX Test",
                mapping: MappingSection(canvasRect: .unit, warpViews: [fullUnitQuad]),
                play: PlaySection(activeSlotIndex: 0, slots: [slot])
            )
            let batches = RenderSceneBuilder.buildBatches(document: doc)
            return renderer.renderOffscreen(
                batches: batches,
                targetTexture: targetTex,
                stencilTexture: stencilTex,
                elapsed: elapsed
            ) { _ in sourceTex }
        }

        // Slide at intensity 0 must be a pure no-op even at non-zero time and on the far-right edge
        XCTAssertTrue(renderFX(FXItem.make(.slide, isEnabled: true, intensity: 0.0, param1: 0.5), elapsed: 1.0))
        let slideZeroTL = readBGRA(from: targetTex, x: 8, y: 8)
        let slideZeroRightEdge = readBGRA(from: targetTex, x: size - 1, y: 8)
        XCTAssertGreaterThan(slideZeroTL.r, 230)
        XCTAssertLessThan(slideZeroTL.g, 20)
        XCTAssertGreaterThan(slideZeroRightEdge.g, 230, "Slide at intensity 0 must not wrap the right edge")
        XCTAssertLessThan(slideZeroRightEdge.r, 20)

        // Slide by half-frame (time=1.0, speed=0.5) at intensity 0.5 blends Red (TL) and Green (TR) 50/50
        XCTAssertTrue(renderFX(FXItem.make(.slide, isEnabled: true, intensity: 0.5, param1: 0.5), elapsed: 1.0))
        let slideHalfTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertTrue((110...145).contains(slideHalfTL.r), "Expected ~128 red at 50% slide mix, got \(slideHalfTL.r)")
        XCTAssertTrue((110...145).contains(slideHalfTL.g), "Expected ~128 green at 50% slide mix, got \(slideHalfTL.g)")
        XCTAssertLessThan(slideHalfTL.b, 20)

        // Slide with explicit speedY=0 must render identically to legacy Slide with no speedY key
        var explicitZeroY = FXItem.make(.slide, isEnabled: true, intensity: 0.5, param1: 0.5)
        explicitZeroY.params[PostFXKind.slideVerticalSpeedKey] = 0.0
        XCTAssertTrue(renderFX(explicitZeroY, elapsed: 1.0))
        let slideExplicitZeroTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertEqual(slideExplicitZeroTL.r, slideHalfTL.r)
        XCTAssertEqual(slideExplicitZeroTL.g, slideHalfTL.g)
        XCTAssertEqual(slideExplicitZeroTL.b, slideHalfTL.b)

        // Vertical slide by half-frame (time=1.0, speed=0, speedY=0.5) at intensity 0.5 blends Red (TL) and Blue (BL) 50/50
        var verticalSlide = FXItem.make(.slide, isEnabled: true, intensity: 0.5, param1: 0.0)
        verticalSlide.params[PostFXKind.slideVerticalSpeedKey] = 0.5
        XCTAssertTrue(renderFX(verticalSlide, elapsed: 1.0))
        let slideVertTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertTrue((110...145).contains(slideVertTL.r), "Expected ~128 red at 50% vertical slide mix, got \(slideVertTL.r)")
        XCTAssertLessThan(slideVertTL.g, 20)
        XCTAssertTrue((110...145).contains(slideVertTL.b), "Expected ~128 blue at 50% vertical slide mix, got \(slideVertTL.b)")

        // Diagonal slide by half-frame (time=1.0, speed=0.5, speedY=0.5) at intensity 0.5 blends Red (TL) and White (BR) -> ~(255, 128, 128)
        var diagonalSlide = FXItem.make(.slide, isEnabled: true, intensity: 0.5, param1: 0.5)
        diagonalSlide.params[PostFXKind.slideVerticalSpeedKey] = 0.5
        XCTAssertTrue(renderFX(diagonalSlide, elapsed: 1.0))
        let slideDiagTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertGreaterThan(slideDiagTL.r, 230)
        XCTAssertTrue((110...145).contains(slideDiagTL.g), "Expected ~128 green at 50% diagonal slide mix, got \(slideDiagTL.g)")
        XCTAssertTrue((110...145).contains(slideDiagTL.b), "Expected ~128 blue at 50% diagonal slide mix, got \(slideDiagTL.b)")

        // Rotate at intensity 0 must be a pure no-op even at elapsed = 1.0 (quarter turn)
        XCTAssertTrue(renderFX(FXItem.make(.rotate, isEnabled: true, intensity: 0.0, param1: 0.25), elapsed: 1.0))
        let rotZeroTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertGreaterThan(rotZeroTL.r, 230)
        XCTAssertLessThan(rotZeroTL.g, 20)
        XCTAssertLessThan(rotZeroTL.b, 20)

        // Rotate by 180° (time=2.0, speed=0.25) at intensity 0.5 blends Red (TL) with White (BR) -> ~(255, 128, 128)
        XCTAssertTrue(renderFX(FXItem.make(.rotate, isEnabled: true, intensity: 0.5, param1: 0.25), elapsed: 2.0))
        let rotHalfTL = readBGRA(from: targetTex, x: 8, y: 8)
        XCTAssertGreaterThan(rotHalfTL.r, 230)
        XCTAssertTrue((110...145).contains(rotHalfTL.g), "Expected ~128 green at 50% 180° rotate mix, got \(rotHalfTL.g)")
        XCTAssertTrue((110...145).contains(rotHalfTL.b), "Expected ~128 blue at 50% 180° rotate mix, got \(rotHalfTL.b)")

        // Tile (2x2) right/bottom border pixels must stay on BR quadrant (White), never wrapping to Red
        XCTAssertTrue(renderFX(FXItem.make(.tile, isEnabled: true, intensity: 1.0, param1: 2.0), elapsed: 0.0))
        let tileBRCorner = readBGRA(from: targetTex, x: size - 1, y: size - 1)
        XCTAssertGreaterThan(tileBRCorner.r, 220)
        XCTAssertGreaterThan(tileBRCorner.g, 220)
        XCTAssertGreaterThan(tileBRCorner.b, 220)
    }

    func testExternalOutputLetterboxAndPillarboxLeavePureBlackBars() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let solidRed = try makeSolidTexture(device: device, size: 16, r: 255, g: 0, b: 0)
        let fullUnitQuad = WarpView(
            warpID: "Q-FULL",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0, y: 0),
                NormalizedPoint(x: 1, y: 0),
                NormalizedPoint(x: 1, y: 1),
                NormalizedPoint(x: 0, y: 1)
            ]
        )
        let slot = VisualSlot(
            slotID: "S-RED",
            name: "Red",
            input: VisualInput(kind: .video, name: "synthetic", ext: "mp4"),
            cropRect: .unit,
            opacity: 1.0,
            selectedWarpIDs: ["Q-FULL"]
        )
        let doc = MappingDocument(
            name: "Letterbox Test",
            mapping: MappingSection(canvasRect: .unit, warpViews: [fullUnitQuad]),
            play: PlaySection(activeSlotIndex: 0, slots: [slot])
        )
        let batches = RenderSceneBuilder.buildBatches(document: doc)

        // 1. 16:9 content inside 128x96 (4:3) target -> 128x72 centered vertically (12px black bars top & bottom)
        let targetLetter = try makeRenderTarget(device: device, width: 128, height: 96)
        let stencilLetter = try makeStencilTarget(device: device, width: 128, height: 96)
        XCTAssertTrue(renderer.renderOffscreen(
            batches: batches,
            targetTexture: targetLetter,
            stencilTexture: stencilLetter,
            elapsed: 0,
            projection: RenderProjectionConfig(aspectRatio: 16.0 / 9.0, showsTestPattern: false)
        ) { _ in solidRed })

        let topBar = readBGRA(from: targetLetter, x: 64, y: 4)
        let bottomBar = readBGRA(from: targetLetter, x: 64, y: 91)
        let centerLetter = readBGRA(from: targetLetter, x: 64, y: 48)
        XCTAssertEqual(topBar.r, 0)
        XCTAssertEqual(topBar.g, 0)
        XCTAssertEqual(topBar.b, 0)
        XCTAssertEqual(bottomBar.r, 0)
        XCTAssertEqual(bottomBar.g, 0)
        XCTAssertEqual(bottomBar.b, 0)
        XCTAssertGreaterThan(centerLetter.r, 230)
        XCTAssertLessThan(centerLetter.g, 15)

        // 2. 4:3 content inside 128x72 (16:9) target -> 96x72 centered horizontally (16px black bars left & right)
        let targetPillar = try makeRenderTarget(device: device, width: 128, height: 72)
        let stencilPillar = try makeStencilTarget(device: device, width: 128, height: 72)
        XCTAssertTrue(renderer.renderOffscreen(
            batches: batches,
            targetTexture: targetPillar,
            stencilTexture: stencilPillar,
            elapsed: 0,
            projection: RenderProjectionConfig(aspectRatio: 4.0 / 3.0, showsTestPattern: false)
        ) { _ in solidRed })

        let leftBar = readBGRA(from: targetPillar, x: 4, y: 36)
        let rightBar = readBGRA(from: targetPillar, x: 123, y: 36)
        let centerPillar = readBGRA(from: targetPillar, x: 64, y: 36)
        XCTAssertEqual(leftBar.r, 0)
        XCTAssertEqual(leftBar.g, 0)
        XCTAssertEqual(leftBar.b, 0)
        XCTAssertEqual(rightBar.r, 0)
        XCTAssertEqual(rightBar.g, 0)
        XCTAssertEqual(rightBar.b, 0)
        XCTAssertGreaterThan(centerPillar.r, 230)
        XCTAssertLessThan(centerPillar.g, 15)
    }

    func testCalibrationTestPatternRendersInsideLetterboxedViewportOnly() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        // 4:3 test pattern inside 128x72 (16:9) target -> active viewport x in [16, 112), y in [0, 72)
        let target = try makeRenderTarget(device: device, width: 128, height: 72)
        XCTAssertTrue(renderer.renderOffscreen(
            batches: [],
            targetTexture: target,
            stencilTexture: nil,
            elapsed: 0,
            projection: RenderProjectionConfig(aspectRatio: 4.0 / 3.0, showsTestPattern: true)
        ))

        // Outside the pillarboxed viewport must remain pure black
        let leftBar = readBGRA(from: target, x: 4, y: 36)
        let rightBar = readBGRA(from: target, x: 123, y: 36)
        XCTAssertEqual(leftBar.r, 0)
        XCTAssertEqual(leftBar.g, 0)
        XCTAssertEqual(leftBar.b, 0)
        XCTAssertEqual(rightBar.r, 0)
        XCTAssertEqual(rightBar.g, 0)
        XCTAssertEqual(rightBar.b, 0)

        // Center crosshair inside the viewport must be bright white/neutral
        let center = readBGRA(from: target, x: 64, y: 36)
        XCTAssertGreaterThan(center.r, 180)
        XCTAssertGreaterThan(center.g, 180)
        XCTAssertGreaterThan(center.b, 180)

        // Left framing edge at x=16 must show the bright lime/beam framing border
        let border = readBGRA(from: target, x: 16, y: 36)
        XCTAssertGreaterThan(border.g, 200)
        XCTAssertGreaterThan(border.r, 160)
    }

    func testSharedRenderClockLiveTimelinePauseClampAndReset() {
        let clock = SharedRenderClock(epochHostTime: 100.0)
        XCTAssertFalse(clock.isTimelineMode)
        XCTAssertTrue(clock.isPlaying)

        // Live free-run mode
        XCTAssertEqual(clock.elapsedSeconds(at: 100.0), 0.0, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 102.5), 2.5, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 95.0), 0.0, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: .nan), 0.0, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: .infinity), 0.0, accuracy: 1e-4)

        // Timeline paused freeze
        clock.syncTimeline(mediaSeconds: 3.25, isPlaying: false, remainingClipSeconds: 5.0, hostTime: 200.0)
        XCTAssertTrue(clock.isTimelineMode)
        XCTAssertFalse(clock.isPlaying)
        XCTAssertEqual(clock.elapsedSeconds(at: 200.0), 3.25, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 215.0), 3.25, accuracy: 1e-4)

        // Negative and non-finite media offsets clamp safely to 0
        clock.syncTimeline(mediaSeconds: -4.0, isPlaying: false, hostTime: 200.0)
        XCTAssertEqual(clock.elapsedSeconds(at: 205.0), 0.0, accuracy: 1e-4)
        clock.syncTimeline(mediaSeconds: .nan, isPlaying: false, hostTime: 200.0)
        XCTAssertEqual(clock.elapsedSeconds(at: 205.0), 0.0, accuracy: 1e-4)

        // Timeline playing advance + clip-end clamp
        clock.syncTimeline(mediaSeconds: 1.5, isPlaying: true, remainingClipSeconds: 2.0, hostTime: 300.0)
        XCTAssertTrue(clock.isTimelineMode)
        XCTAssertTrue(clock.isPlaying)
        XCTAssertEqual(clock.elapsedSeconds(at: 299.0), 1.5, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 300.0), 1.5, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 301.25), 2.75, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 302.0), 3.5, accuracy: 1e-4)
        XCTAssertEqual(clock.elapsedSeconds(at: 310.0), 3.5, accuracy: 1e-4)

        // Switching back to live mode without epoch reset keeps original epoch (100.0)
        clock.setLiveMode(resetEpoch: false, hostTime: 400.0)
        XCTAssertFalse(clock.isTimelineMode)
        XCTAssertTrue(clock.isPlaying)
        XCTAssertEqual(clock.elapsedSeconds(at: 105.0), 5.0, accuracy: 1e-4)

        // Switching back to live mode with epoch reset anchors to new hostTime
        clock.setLiveMode(resetEpoch: true, hostTime: 400.0)
        XCTAssertEqual(clock.elapsedSeconds(at: 401.75), 1.75, accuracy: 1e-4)
    }

    func testApexMetalRendererAcceptsSharedClockAndOptionalVideoSync() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available in this environment")
        }
        let clock = SharedRenderClock(epochHostTime: 50.0)
        let pool = SlotVideoPlaybackPool(device: device)
        let renderer = try XCTUnwrap(ApexMetalRenderer(
            device: device,
            mode: .externalOutput,
            videoPool: pool,
            renderClock: clock
        ))
        XCTAssertTrue(renderer.renderClock === clock)

        let doc = PresetLoader.makeBuiltIn(.starterCube)
        renderer.update(document: doc, selectedWarpID: nil, showsTestPattern: false, syncVideoPool: false)
        XCTAssertEqual(pool.activeProviderCount, 0)
    }

    func testThumbnailRendererRendersNonBlankImagesForDocumentSlotSourceAndFXPreview() async throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let thumbRenderer = ThumbnailRenderer(device: device) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let doc = PresetLoader.makeBuiltIn(.starterCube)
        let docImage = await thumbRenderer.cgImage(for: .document(doc, elapsed: 0.5), size: CGSize(width: 96, height: 64))
        let unwrappedDoc = try XCTUnwrap(docImage)
        XCTAssertEqual(unwrappedDoc.width, 96)
        XCTAssertEqual(unwrappedDoc.height, 64)
        XCTAssertTrue(hasNonBlackPixels(unwrappedDoc), "Document thumbnail should be non-blank")

        let scene = ShowScene(
            id: "scene-1",
            name: "Main Look",
            color: "#D8FF3D",
            slots: doc.play.slots,
            activeSlotIndex: 0
        )
        let sceneImage = await thumbRenderer.cgImage(
            for: .scene(scene, mapping: doc.mapping, elapsed: 0.5),
            size: CGSize(width: 96, height: 64)
        )
        let unwrappedScene = try XCTUnwrap(sceneImage)
        XCTAssertEqual(unwrappedScene.width, 96)
        XCTAssertEqual(unwrappedScene.height, 64)
        XCTAssertTrue(hasNonBlackPixels(unwrappedScene), "Scene thumbnail should be non-blank")

        var fadedSlot = doc.play.slots[0]
        fadedSlot.opacity = 0.0
        let slotImage = await thumbRenderer.cgImage(for: .slot(fadedSlot, elapsed: 0.5), size: CGSize(width: 64, height: 64))
        let unwrappedSlot = try XCTUnwrap(slotImage)
        XCTAssertEqual(unwrappedSlot.width, 64)
        XCTAssertEqual(unwrappedSlot.height, 64)
        XCTAssertTrue(hasNonBlackPixels(unwrappedSlot), "Slot thumbnail should clamp opacity >= 0.25 and render non-blank")

        let sourceInput = VisualInput(kind: .shader, name: "flowGradient")
        let sourceImage = await thumbRenderer.cgImage(for: .source(sourceInput, elapsed: 0.5), size: CGSize(width: 64, height: 64))
        let unwrappedSource = try XCTUnwrap(sourceImage)
        XCTAssertEqual(unwrappedSource.width, 64)
        XCTAssertEqual(unwrappedSource.height, 64)
        XCTAssertTrue(hasNonBlackPixels(unwrappedSource), "Source thumbnail should be non-blank")

        let fxItem = FXItem.make(.invert, isEnabled: true, intensity: 1.0)
        let fxImage = await thumbRenderer.cgImage(
            for: .fxPreview(input: sourceInput, cropRect: .unit, fx: fxItem, elapsed: 0.5),
            size: CGSize(width: 64, height: 64)
        )
        let unwrappedFX = try XCTUnwrap(fxImage)
        XCTAssertEqual(unwrappedFX.width, 64)
        XCTAssertEqual(unwrappedFX.height, 64)
        XCTAssertTrue(hasNonBlackPixels(unwrappedFX), "FX preview thumbnail should be non-blank")
        XCTAssertNotEqual(
            readCGImageBytes(unwrappedSource),
            readCGImageBytes(unwrappedFX),
            "Inverted FX preview should differ from raw source thumbnail"
        )

        // Verify size clamping to 16...1024 per axis
        let clampedImage = await thumbRenderer.cgImage(for: .source(sourceInput, elapsed: 0.5), size: CGSize(width: 4, height: 2048))
        let unwrappedClamped = try XCTUnwrap(clampedImage)
        XCTAssertEqual(unwrappedClamped.width, 16)
        XCTAssertEqual(unwrappedClamped.height, 1024)
    }

    func testThumbnailRendererCacheHitMissAndInvalidation() async throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let thumbRenderer = ThumbnailRenderer(device: device) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let input = VisualInput(kind: .shader, name: "discoTexture")
        let sizeSmall = CGSize(width: 64, height: 64)
        let sizeLarge = CGSize(width: 96, height: 96)

        XCTAssertEqual(thumbRenderer.renderCount, 0)

        let first = await thumbRenderer.cgImage(for: .source(input, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(first)
        XCTAssertEqual(thumbRenderer.renderCount, 1)

        // Identical request + size -> cache hit, renderCount must NOT increment
        let second = await thumbRenderer.cgImage(for: .source(input, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(second)
        XCTAssertEqual(thumbRenderer.renderCount, 1)

        // Different size -> cache miss, renderCount MUST increment
        let resized = await thumbRenderer.cgImage(for: .source(input, elapsed: 0.5), size: sizeLarge)
        XCTAssertNotNil(resized)
        XCTAssertEqual(thumbRenderer.renderCount, 2)

        // Different FX -> cache miss, renderCount MUST increment
        let fxA = FXItem.make(.crt, isEnabled: true, intensity: 0.8, param1: 1.0)
        let fxB = FXItem.make(.invert, isEnabled: true, intensity: 1.0)
        let fxImgA = await thumbRenderer.cgImage(for: .fxPreview(input: input, fx: fxA, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(fxImgA)
        XCTAssertEqual(thumbRenderer.renderCount, 3)

        let fxImgB = await thumbRenderer.cgImage(for: .fxPreview(input: input, fx: fxB, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(fxImgB)
        XCTAssertEqual(thumbRenderer.renderCount, 4)

        // Repeating fxA hits cache
        let fxImgARepeat = await thumbRenderer.cgImage(for: .fxPreview(input: input, fx: fxA, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(fxImgARepeat)
        XCTAssertEqual(thumbRenderer.renderCount, 4)

        // Clearing cache forces a fresh GPU render
        thumbRenderer.clearCache()
        let afterClear = await thumbRenderer.cgImage(for: .source(input, elapsed: 0.5), size: sizeSmall)
        XCTAssertNotNil(afterClear)
        XCTAssertEqual(thumbRenderer.renderCount, 5)
    }

    func testThumbnailRendererConcurrentRequestsCompleteSafely() async throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let thumbRenderer = ThumbnailRenderer(device: device) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let docCube = PresetLoader.makeBuiltIn(.starterCube)
        let docDual = PresetLoader.makeBuiltIn(.dualPanels)
        let requests: [ThumbnailRequest] = [
            .document(docCube, elapsed: 0.5),
            .document(docDual, elapsed: 0.5),
            .slot(docCube.play.slots[0], elapsed: 0.25),
            .source(VisualInput(kind: .shader, name: "discoTexture"), elapsed: 0.5),
            .source(VisualInput(kind: .shader, name: "flowGradient"), elapsed: 0.5),
            .source(VisualInput(kind: .shader, name: "calibrationGrid"), elapsed: 0.5),
            .fxPreview(input: VisualInput(kind: .shader, name: "discoTexture"), fx: FXItem.make(.tile, intensity: 1.0, param1: 2.0), elapsed: 0.5),
            .fxPreview(input: VisualInput(kind: .shader, name: "flowGradient"), fx: FXItem.make(.invert, intensity: 1.0), elapsed: 0.5)
        ]

        let size = CGSize(width: 64, height: 48)
        let results: [CGImage?] = await withTaskGroup(of: CGImage?.self) { group in
            for i in 0..<16 {
                let req = requests[i % requests.count]
                group.addTask {
                    await thumbRenderer.cgImage(for: req, size: size)
                }
            }
            var collected: [CGImage?] = []
            for await img in group {
                collected.append(img)
            }
            return collected
        }

        XCTAssertEqual(results.count, 16)
        for image in results {
            let unwrapped = try XCTUnwrap(image)
            XCTAssertEqual(unwrapped.width, 64)
            XCTAssertEqual(unwrapped.height, 48)
            XCTAssertTrue(hasNonBlackPixels(unwrapped))
        }
    }

    func testHiddenSlotSkippedBySceneBuilderWhileThumbnailStillRenders() async throws {
        var doc = PresetLoader.makeBuiltIn(.calibrationQuad)
        doc.play.slots[0].isVisible = false

        let batches = RenderSceneBuilder.buildBatches(document: doc, selectedWarpID: nil)
        XCTAssertTrue(batches.isEmpty, "Hidden slots must not emit GPU render batches")

        guard let device = MTLCreateSystemDefaultDevice(),
              let thumbnails = ThumbnailRenderer(device: device) else {
            throw XCTSkip("No Metal GPU available")
        }

        let image = await thumbnails.cgImage(
            for: .slot(doc.play.slots[0], elapsed: 0.5),
            size: CGSize(width: 64, height: 64)
        )
        let unwrapped = try XCTUnwrap(image, "Hidden slots should still render recognizable rail thumbnails")
        XCTAssertTrue(hasNonBlackPixels(unwrapped))
    }

    func testSharedRenderClockDoublePrecisionAndAnchorHostTime() {
        let clock = SharedRenderClock(epochHostTime: 100.0)
        clock.syncTimeline(mediaSeconds: 1.25, isPlaying: true, remainingClipSeconds: 0.75, hostTime: 250.5)
        XCTAssertEqual(clock.anchorHostTime, 250.5, accuracy: 1e-9)
        XCTAssertEqual(clock.mediaSeconds(at: 250.75), 1.50, accuracy: 1e-9)
        XCTAssertEqual(clock.mediaSeconds(at: 255.0), 2.00, accuracy: 1e-9)
    }

    // MARK: - GPU Test Helpers

    private func readCGImageBytes(_ image: CGImage) -> [UInt8] {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        bytes.withUnsafeMutableBytes { rawBuffer in
            guard let baseAddress = rawBuffer.baseAddress,
                  let ctx = CGContext(
                    data: baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: bytesPerRow,
                    space: colorSpace,
                    bitmapInfo: bitmapInfo
                  ) else { return }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }

    private func hasNonBlackPixels(_ image: CGImage) -> Bool {
        let bytes = readCGImageBytes(image)
        var i = 0
        while i + 3 < bytes.count {
            if bytes[i] > 10 || bytes[i + 1] > 10 || bytes[i + 2] > 10 {
                return true
            }
            i += 4
        }
        return false
    }

    private func makeSolidTexture(device: MTLDevice, size: Int, r: UInt8, g: UInt8, b: UInt8) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: size,
            height: size,
            mipmapped: false
        )
        desc.usage = [.shaderRead]
        desc.storageMode = .shared
        let tex = try XCTUnwrap(device.makeTexture(descriptor: desc))
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        for i in 0..<(size * size) {
            pixels[i * 4 + 0] = b
            pixels[i * 4 + 1] = g
            pixels[i * 4 + 2] = r
            pixels[i * 4 + 3] = 255
        }
        tex.replace(
            region: MTLRegionMake2D(0, 0, size, size),
            mipmapLevel: 0,
            withBytes: pixels,
            bytesPerRow: size * 4
        )
        return tex
    }

    private func makeFourQuadrantTexture(device: MTLDevice, size: Int) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: size,
            height: size,
            mipmapped: false
        )
        desc.usage = [.shaderRead]
        desc.storageMode = .shared
        let tex = try XCTUnwrap(device.makeTexture(descriptor: desc))

        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        let half = size / 2
        for y in 0..<size {
            for x in 0..<size {
                let offset = (y * size + x) * 4
                let (b, g, r): (UInt8, UInt8, UInt8)
                switch (x < half, y < half) {
                case (true, true):   (b, g, r) = (0, 0, 255)     // TL = Red
                case (false, true):  (b, g, r) = (0, 255, 0)     // TR = Green
                case (true, false):  (b, g, r) = (255, 0, 0)     // BL = Blue
                case (false, false): (b, g, r) = (255, 255, 255) // BR = White
                }
                pixels[offset + 0] = b
                pixels[offset + 1] = g
                pixels[offset + 2] = r
                pixels[offset + 3] = 255
            }
        }
        tex.replace(
            region: MTLRegionMake2D(0, 0, size, size),
            mipmapLevel: 0,
            withBytes: pixels,
            bytesPerRow: size * 4
        )
        return tex
    }

    private func makeRenderTarget(device: MTLDevice, size: Int) throws -> MTLTexture {
        try makeRenderTarget(device: device, width: size, height: size)
    }

    private func makeRenderTarget(device: MTLDevice, width: Int, height: Int) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .shared
        return try XCTUnwrap(device.makeTexture(descriptor: desc))
    }

    private func makeStencilTarget(device: MTLDevice, size: Int) throws -> MTLTexture {
        try makeStencilTarget(device: device, width: size, height: size)
    }

    private func makeStencilTarget(device: MTLDevice, width: Int, height: Int) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .stencil8,
            width: width,
            height: height,
            mipmapped: false
        )
        desc.usage = [.renderTarget]
        desc.storageMode = .private
        return try XCTUnwrap(device.makeTexture(descriptor: desc))
    }

    func testCurvedCoonsPatchMeshRendersArchAboveFlatTopEdge() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("Metal device unavailable")
        }
        guard let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            XCTFail("Failed to initialize renderer")
            return
        }

        // Square from y=0.4..0.8 with a top Bend arch reaching y=0.1 at x=0.5
        var warp = WarpView(
            warpID: "curved",
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.25, y: 0.40),
                NormalizedPoint(x: 0.75, y: 0.40),
                NormalizedPoint(x: 0.75, y: 0.80),
                NormalizedPoint(x: 0.25, y: 0.80)
            ]
        )
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(
                id: "top-bend",
                side: 0,
                position: NormalizedPoint(x: 0.50, y: 0.10),
                curve: 0.80
            )
        ])

        let doc = MappingDocument(
            name: "BentMeshTest",
            mapping: MappingSection(warpViews: [warp]),
            play: PlaySection(
                activeSlotIndex: 0,
                slots: [VisualSlot(input: VisualSlot.solidColorInput(hex: "#00FF66"), selectedWarpIDs: ["curved"])]
            )
        )

        let batches = RenderSceneBuilder.buildBatches(document: doc)
        XCTAssertEqual(batches.count, 1)
        XCTAssertEqual(batches[0].quads.count, 1)
        XCTAssertFalse(batches[0].quads[0].meshVertices.isEmpty)

        let target = try makeRenderTarget(device: device, size: 128)
        let ok = renderer.renderOffscreen(batches: batches, targetTexture: target, elapsed: 0.0)
        XCTAssertTrue(ok)

        // Pixel inside the upward curved arch (x=0.5, y=0.22 -> pixel 64, 28) should be bright green!
        let archPx = readBGRA(from: target, x: 64, y: 28)
        XCTAssertGreaterThan(archPx.g, 200, "Curved arch should render visual above original flat top edge")
        XCTAssertLessThan(archPx.r, 30)

        // Pixel far outside the arch (x=0.5, y=0.03 -> pixel 64, 4) should stay pure black!
        let outsidePx = readBGRA(from: target, x: 64, y: 4)
        XCTAssertEqual(outsidePx.g, 0)
    }

    private func readBGRA(from texture: MTLTexture, x: Int, y: Int) -> (b: UInt8, g: UInt8, r: UInt8, a: UInt8) {
        var pixel = [UInt8](repeating: 0, count: 4)
        texture.getBytes(
            &pixel,
            bytesPerRow: 4,
            from: MTLRegionMake2D(x, y, 1, 1),
            mipmapLevel: 0
        )
        return (pixel[0], pixel[1], pixel[2], pixel[3])
    }

    func testImageInputsRenderThroughTheMediaTexturePath() {
        let slot = VisualSlot(slotID: "img", name: "img", input: VisualInput(kind: .image, name: "wall", ext: "jpg"),
                              cropRect: .unit, opacity: 1, selectedWarpIDs: [], maskWarpIDs: [], fxStack: [],
                              fxCropSplitIndex: 0)
        let batch = RenderSceneBuilder.buildSourcePreviewBatch(slot: slot)
        XCTAssertEqual(batch.source, .image(name: "wall", ext: "jpg", fallback: .calibrationGrid))
        XCTAssertTrue(batch.source.isMedia)
        XCTAssertTrue(RenderVisualSource.video(name: "v", ext: "mp4", fallback: .calibrationGrid).isMedia)
        XCTAssertFalse(RenderVisualSource.procedural(.aurora).isMedia)
    }
}
