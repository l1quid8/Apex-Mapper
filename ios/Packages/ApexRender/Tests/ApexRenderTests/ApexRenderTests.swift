import XCTest
import Metal
import ApexCore
import ApexMedia
@testable import ApexRender

final class ApexRenderTests: XCTestCase {
    func testUniformMemoryLayoutsMatchMetalSpec() {
        XCTAssertEqual(MemoryLayout<WarpUniforms>.stride, 96)
        XCTAssertEqual(MemoryLayout<ProceduralUniforms>.stride, 48)
        XCTAssertEqual(MemoryLayout<CropUniforms>.stride, 16)
        XCTAssertEqual(MemoryLayout<FXUniforms>.stride, 32)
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

    // MARK: - GPU Test Helpers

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
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: size,
            height: size,
            mipmapped: false
        )
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .shared
        return try XCTUnwrap(device.makeTexture(descriptor: desc))
    }

    private func makeStencilTarget(device: MTLDevice, size: Int) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .stencil8,
            width: size,
            height: size,
            mipmapped: false
        )
        desc.usage = [.renderTarget]
        desc.storageMode = .private
        return try XCTUnwrap(device.makeTexture(descriptor: desc))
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
}
