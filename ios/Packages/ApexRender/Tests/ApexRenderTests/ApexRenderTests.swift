import XCTest
import Metal
import ApexCore
import ApexMedia
@testable import ApexRender

final class ApexRenderTests: XCTestCase {
    func testUniformMemoryLayoutsMatchMetalSpec() {
        XCTAssertEqual(MemoryLayout<WarpUniforms>.stride, 96)
        XCTAssertEqual(MemoryLayout<ProceduralUniforms>.stride, 48)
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

    func testMetalShaderLibraryCompilesWhenGPUAvailable() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available in this environment")
        }
        let library = try ApexMetalRenderer.makeShaderLibrary(device: device)
        XCTAssertNotNil(library.makeFunction(name: "apex_fullscreen_vertex"))
        XCTAssertNotNil(library.makeFunction(name: "apex_procedural_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_quad_warp_fragment"))
        XCTAssertNotNil(library.makeFunction(name: "apex_quad_mask_fragment"))

        let renderer = ApexMetalRenderer(device: device, mode: .editor)
        XCTAssertNotNil(renderer)
    }
}
