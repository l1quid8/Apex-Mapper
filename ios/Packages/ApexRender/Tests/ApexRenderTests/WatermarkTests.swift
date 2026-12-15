import XCTest
import Metal
import simd
import ApexCore
@testable import ApexRender

final class WatermarkTests: XCTestCase {
    private let size = 512
    private let grey: UInt8 = 128
    private let solidHex = "#808080"

    func testUniformLayoutMatchesMetal() {
        XCTAssertEqual(MemoryLayout<WatermarkUniforms>.stride, 32)
        XCTAssertEqual(MemoryLayout<WarpUniforms>.stride, 128)
    }

    func testOffDrawsNoMark() throws {
        let doc = document(warps: [quad("a", 0.1, 0.1, 0.9, 0.9)])
        let plain = try render(doc, watermark: nil)
        let off = try render(doc, watermark: .off, time: 12)
        XCTAssertEqual(plain, off)
        XCTAssertEqual(markPixels(plain).count, 0)
    }

    func testStandardDrawsMarkInsideShape() throws {
        let doc = document(warps: [quad("a", 0.1, 0.1, 0.9, 0.9)])
        let pixels = try render(doc, watermark: .standard, time: 0)
        let c = WatermarkStyle.driftCenter(at: 0)
        let center = (SIMD2<Float>(0.1, 0.1) + c * 0.8) * Float(size)
        let half = 0.24 * 0.8 * Float(size) / 2 + 2
        let marked = markPixels(pixels)
        XCTAssertGreaterThan(marked.count, 300)
        for p in marked {
            XCTAssertLessThanOrEqual(abs(p.x - center.x), half, "mark pixel outside its rect")
            XCTAssertLessThanOrEqual(abs(p.y - center.y), half, "mark pixel outside its rect")
        }
        XCTAssertEqual(pixel(pixels, 5, 5), [0, 0, 0, 255], "outside the quad stays black")
        XCTAssertEqual(pixel(pixels, size - 5, size - 5), [0, 0, 0, 255])
    }

    func testMarkFollowsShapeUVOnWarpedQuad() throws {
        let warp = WarpView(warpID: "k", kind: .quad, points: [
            NormalizedPoint(x: 0.10, y: 0.05),
            NormalizedPoint(x: 0.95, y: 0.30),
            NormalizedPoint(x: 0.80, y: 0.70),
            NormalizedPoint(x: 0.25, y: 0.95)
        ])
        let doc = document(warps: [warp])
        let time = 9.0
        let pixels = try render(doc, watermark: .standard, time: time)
        let batch = try XCTUnwrap(RenderSceneBuilder.buildBatches(document: doc).first)
        let forward = batch.quads[0].homographyInverse.inverse
        let c = WatermarkStyle.driftCenter(at: time)
        let p = forward * SIMD3<Float>(c.x, c.y, 1)
        let expected = SIMD2<Float>(p.x, p.y) / p.z * Float(size)
        let marked = markPixels(pixels)
        XCTAssertGreaterThan(marked.count, 200)
        XCTAssertLessThan(simd_distance(centroid(marked), expected), 10)
    }

    func testMeshShapeGetsMark() throws {
        var warp = quad("curved", 0.2, 0.4, 0.8, 0.85)
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "top-bend", side: 0, position: NormalizedPoint(x: 0.5, y: 0.1), curve: 0.8)
        ])
        let doc = document(warps: [warp])
        let batch = try XCTUnwrap(RenderSceneBuilder.buildBatches(document: doc).first)
        XCTAssertFalse(batch.quads[0].meshVertices.isEmpty, "expected the mesh path")
        let pixels = try render(doc, watermark: .standard, time: 3)
        let marked = markPixels(pixels)
        XCTAssertGreaterThan(marked.count, 200)
        XCTAssertEqual(pixel(pixels, size / 2, 10), [0, 0, 0, 255])
    }

    func testFillViewBatchGetsMark() throws {
        var slot = VisualSlot(input: VisualSlot.solidColorInput(hex: solidHex), selectedWarpIDs: [])
        slot.assignShapes([])
        slot.fillViewEnabled = true
        let doc = MappingDocument(
            name: "Fill",
            mapping: MappingSection(warpViews: [quad("a", 0.1, 0.1, 0.3, 0.3)]),
            play: PlaySection(activeSlotIndex: 0, slots: [slot])
        )
        let batch = try XCTUnwrap(RenderSceneBuilder.buildBatches(document: doc).first)
        XCTAssertEqual(batch.quads.map(\.warpID), ["__background_fill__"])
        let time = 20.0
        let pixels = try render(doc, watermark: .standard, time: time)
        let expected = WatermarkStyle.driftCenter(at: time) * Float(size)
        let marked = markPixels(pixels)
        XCTAssertGreaterThan(marked.count, 300)
        XCTAssertLessThan(simd_distance(centroid(marked), expected), 8)
    }

    func testEveryShapeGetsMark() throws {
        let warps = [
            quad("a", 0.02, 0.2, 0.32, 0.8),
            quad("b", 0.35, 0.2, 0.65, 0.8),
            quad("c", 0.68, 0.2, 0.98, 0.8)
        ]
        let time = 40.0
        let pixels = try render(document(warps: warps), watermark: .standard, time: time)
        let c = WatermarkStyle.driftCenter(at: time)
        let marked = markPixels(pixels)
        for (x0, x1) in [(0.02, 0.32), (0.35, 0.65), (0.68, 0.98)] {
            let lo = Float(x0) * Float(size)
            let hi = Float(x1) * Float(size)
            let inShape = marked.filter { $0.x >= lo && $0.x <= hi }
            XCTAssertGreaterThan(inShape.count, 100, "shape \(x0) has no mark")
            let expected = SIMD2<Float>(Float(x0) + Float(x1 - x0) * c.x, 0.2 + 0.6 * c.y) * Float(size)
            XCTAssertLessThan(simd_distance(centroid(inShape), expected), 8)
        }
    }

    func testDoorFrameShapeGetsMarkOnTheFrame() throws {
        // A ⊓ frame: 0.15-wide legs and a 0.2-high top bar around an open middle.
        var warp = quad("frame", 0.1, 0.1, 0.9, 0.9)
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "p1", side: 2, position: NormalizedPoint(x: 0.75, y: 0.9)),
            WarpEdgeControlPoint(id: "p2", side: 2, position: NormalizedPoint(x: 0.75, y: 0.3)),
            WarpEdgeControlPoint(id: "p3", side: 2, position: NormalizedPoint(x: 0.25, y: 0.3)),
            WarpEdgeControlPoint(id: "p4", side: 2, position: NormalizedPoint(x: 0.25, y: 0.9))
        ])
        try assertMarkLandsOnContent(warp)
    }

    func testLShapeGetsMarkOnTheContent() throws {
        var warp = WarpView(warpID: "ell", kind: .quad, points: [
            NormalizedPoint(x: 0.1, y: 0.1), NormalizedPoint(x: 0.35, y: 0.1),
            NormalizedPoint(x: 0.9, y: 0.9), NormalizedPoint(x: 0.1, y: 0.9)
        ])
        warp.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "p1", side: 1, position: NormalizedPoint(x: 0.35, y: 0.65)),
            WarpEdgeControlPoint(id: "p2", side: 1, position: NormalizedPoint(x: 0.9, y: 0.65))
        ])
        try assertMarkLandsOnContent(warp)
    }

    /// Over 20 drift steps the mark shows on the shape's content in at least 18.
    private func assertMarkLandsOnContent(_ warp: WarpView, file: StaticString = #filePath, line: UInt = #line) throws {
        let doc = document(warps: [warp])
        let batch = try XCTUnwrap(RenderSceneBuilder.buildBatches(document: doc).first)
        XCTAssertEqual(batch.quads[0].meshVertices.first?.shape.y, 1, "expected a planar cutout", file: file, line: line)
        let device = try metalDevice()
        let renderer = try XCTUnwrap(ApexMetalRenderer(device: device, mode: .externalOutput))
        var hits = 0
        var centres = Set<SIMD2<Int>>()
        for step in 0..<20 {
            let time = Double(step) * CutoutWatermarkPlan.stepSeconds + 1
            let marked = markPixels(try render(doc, watermark: .standard, time: time, renderer: renderer))
            if marked.count > 150 {
                hits += 1
                let c = centroid(marked)
                centres.insert(SIMD2(Int(c.x / 32), Int(c.y / 32)))
            }
        }
        XCTAssertGreaterThanOrEqual(hits, 18, "mark missed the content too often", file: file, line: line)
        XCTAssertGreaterThanOrEqual(centres.count, 5, "mark should move around the shape", file: file, line: line)
    }

    func testDriftStaysInBounds() {
        var t = 0.0
        while t <= 600 {
            let c = WatermarkStyle.driftCenter(at: t)
            XCTAssert((0.22...0.78).contains(c.x) && (0.22...0.78).contains(c.y), "out of bounds at \(t)")
            t += 0.25
        }
    }

    func testRenderOffscreenIgnoresStoredWatermark() throws {
        let device = try metalDevice()
        let renderer = try XCTUnwrap(ApexMetalRenderer(device: device, mode: .externalOutput))
        let doc = document(warps: [quad("a", 0.1, 0.1, 0.9, 0.9)])
        renderer.update(document: doc, syncVideoPool: false, watermark: .standard)
        XCTAssertEqual(renderer.currentWatermark, .standard)
        let pixels = try render(doc, watermark: nil, renderer: renderer)
        XCTAssertEqual(markPixels(pixels).count, 0)
    }

    func testThumbnailRendererNeverWatermarks() async throws {
        let device = try metalDevice()
        let thumbnails = try XCTUnwrap(ThumbnailRenderer(device: device))
        let doc = document(warps: [quad("a", 0.0, 0.0, 1.0, 1.0)])
        for request in [ThumbnailRequest.document(doc, elapsed: 0.5), .slot(doc.play.slots[0], elapsed: 3)] {
            let rendered = await thumbnails.cgImage(for: request, size: CGSize(width: 256, height: 256))
            let image = try XCTUnwrap(rendered)
            let data = try XCTUnwrap(image.dataProvider?.data as Data?)
            let bpr = image.bytesPerRow
            let bpp = image.bitsPerPixel / 8
            var greyCount = 0
            var otherCount = 0
            for y in 0..<image.height {
                for x in 0..<image.width {
                    let i = y * bpr + x * bpp
                    let rgb = (0..<3).map { Int(data[i + $0]) }
                    if rgb.allSatisfy({ $0 == 0 }) { continue }
                    if rgb.allSatisfy({ abs($0 - Int(grey)) <= 2 }) { greyCount += 1 } else { otherCount += 1 }
                }
            }
            XCTAssertGreaterThan(greyCount, 10_000)
            XCTAssertEqual(otherCount, 0, "thumbnail has pixels that are neither content nor background")
        }
    }

    // MARK: - Helpers

    private func metalDevice() throws -> MTLDevice {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Metal unavailable") }
        return device
    }

    private func quad(_ id: String, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> WarpView {
        WarpView(warpID: id, kind: .quad, points: [
            NormalizedPoint(x: x0, y: y0),
            NormalizedPoint(x: x1, y: y0),
            NormalizedPoint(x: x1, y: y1),
            NormalizedPoint(x: x0, y: y1)
        ])
    }

    private func document(warps: [WarpView]) -> MappingDocument {
        MappingDocument(
            name: "Watermark",
            mapping: MappingSection(warpViews: warps),
            play: PlaySection(
                activeSlotIndex: 0,
                slots: [VisualSlot(input: VisualSlot.solidColorInput(hex: solidHex), selectedWarpIDs: warps.map(\.warpID))]
            )
        )
    }

    /// Renders `doc` at 512x512 and returns BGRA bytes. `watermark == nil` omits the new parameters.
    private func render(
        _ doc: MappingDocument,
        watermark: WatermarkStyle?,
        time: Double = 0,
        renderer existing: ApexMetalRenderer? = nil
    ) throws -> [UInt8] {
        let device = try metalDevice()
        let renderer = try existing ?? XCTUnwrap(ApexMetalRenderer(device: device, mode: .externalOutput))
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: size, height: size, mipmapped: false)
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .shared
        let target = try XCTUnwrap(device.makeTexture(descriptor: desc))
        let stencilDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .stencil8, width: size, height: size, mipmapped: false)
        stencilDesc.usage = [.renderTarget]
        stencilDesc.storageMode = .private
        let stencil = try XCTUnwrap(device.makeTexture(descriptor: stencilDesc))
        let batches = RenderSceneBuilder.buildBatches(document: doc)
        let ok: Bool
        if let watermark {
            ok = renderer.renderOffscreen(
                batches: batches, targetTexture: target, stencilTexture: stencil,
                watermark: watermark, watermarkTime: time
            )
        } else {
            ok = renderer.renderOffscreen(batches: batches, targetTexture: target, stencilTexture: stencil)
        }
        XCTAssertTrue(ok)
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        target.getBytes(&bytes, bytesPerRow: size * 4, from: MTLRegionMake2D(0, 0, size, size), mipmapLevel: 0)
        return bytes
    }

    private func pixel(_ bytes: [UInt8], _ x: Int, _ y: Int) -> [UInt8] {
        let i = (y * size + x) * 4
        return Array(bytes[i..<i + 4])
    }

    /// Pixel centres that are neither the solid grey nor the black background.
    private func markPixels(_ bytes: [UInt8]) -> [SIMD2<Float>] {
        var out: [SIMD2<Float>] = []
        for y in 0..<size {
            for x in 0..<size {
                let i = (y * size + x) * 4
                let b = bytes[i], g = bytes[i + 1], r = bytes[i + 2]
                if b == 0 && g == 0 && r == 0 { continue }
                let diff = max(abs(Int(b) - Int(grey)), abs(Int(g) - Int(grey)), abs(Int(r) - Int(grey)))
                if diff > 12 { out.append(SIMD2(Float(x) + 0.5, Float(y) + 0.5)) }
            }
        }
        return out
    }

    private func centroid(_ points: [SIMD2<Float>]) -> SIMD2<Float> {
        guard !points.isEmpty else { return SIMD2(-1000, -1000) }
        return points.reduce(SIMD2<Float>.zero, +) / Float(points.count)
    }
}
