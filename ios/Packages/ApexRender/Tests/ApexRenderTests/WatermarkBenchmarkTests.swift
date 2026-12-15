import XCTest
import Metal
import ApexCore
@testable import ApexRender

/// GPU throughput with the watermark off and on: 3 shapes at 4096x4096, many frames in flight.
/// Skipped unless APEX_BENCH=1, because it takes a while and the numbers depend on the Mac.
final class WatermarkBenchmarkTests: XCTestCase {
    func testWatermarkThroughputAt4096() throws {
        guard ProcessInfo.processInfo.environment["APEX_BENCH"] == "1" else {
            throw XCTSkip("Set APEX_BENCH=1 to run")
        }
        guard let device = MTLCreateSystemDefaultDevice(),
              let renderer = ApexMetalRenderer(device: device, mode: .externalOutput) else {
            throw XCTSkip("Metal unavailable")
        }
        let size = 4096
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: size, height: size, mipmapped: false)
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .private
        let target = try XCTUnwrap(device.makeTexture(descriptor: desc))
        let stencilDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .stencil8, width: size, height: size, mipmapped: false)
        stencilDesc.usage = [.renderTarget]
        stencilDesc.storageMode = .private
        let stencil = try XCTUnwrap(device.makeTexture(descriptor: stencilDesc))

        var curved = WarpView(warpID: "c", kind: .quad, points: [
            NormalizedPoint(x: 0.05, y: 0.55), NormalizedPoint(x: 0.95, y: 0.55),
            NormalizedPoint(x: 0.95, y: 0.98), NormalizedPoint(x: 0.05, y: 0.98)
        ])
        curved.shapeGeometry = WarpShapeGeometry(edgePoints: [
            WarpEdgeControlPoint(id: "bend", side: 0, position: NormalizedPoint(x: 0.5, y: 0.45), curve: 0.8)
        ])
        let warps = [
            WarpView(warpID: "a", kind: .quad, points: [
                NormalizedPoint(x: 0.02, y: 0.02), NormalizedPoint(x: 0.48, y: 0.08),
                NormalizedPoint(x: 0.46, y: 0.50), NormalizedPoint(x: 0.04, y: 0.45)
            ]),
            WarpView(warpID: "b", kind: .quad, points: [
                NormalizedPoint(x: 0.52, y: 0.02), NormalizedPoint(x: 0.98, y: 0.02),
                NormalizedPoint(x: 0.98, y: 0.50), NormalizedPoint(x: 0.52, y: 0.50)
            ]),
            curved
        ]
        let doc = MappingDocument(
            name: "Bench",
            mapping: MappingSection(warpViews: warps),
            play: PlaySection(activeSlotIndex: 0, slots: [
                VisualSlot(input: VisualInput(kind: .shader, name: "flowGradient"), selectedWarpIDs: ["a", "b", "c"])
            ])
        )
        let batches = RenderSceneBuilder.buildBatches(document: doc)
        XCTAssertEqual(batches.first?.quads.count, 3)

        func framesPerSecond(_ watermark: WatermarkStyle, frames: Int) -> Double {
            let start = CACurrentMediaTime()
            var last: MTLCommandBuffer?
            for i in 0..<frames {
                guard let cb = renderer.makeOffscreenCommandBuffer(
                    batches: batches, targetTexture: target, stencilTexture: stencil,
                    elapsed: Float(i) / 60, projection: RenderProjectionConfig(),
                    externalTextureForSlot: nil, watermark: watermark, watermarkTime: Double(i) / 60
                ) else { continue }
                cb.commit()
                last = cb
            }
            last?.waitUntilCompleted()
            XCTAssertEqual(last?.status, .completed)
            return Double(frames) / (CACurrentMediaTime() - start)
        }

        _ = framesPerSecond(.standard, frames: 30)
        var off: [Double] = []
        var on: [Double] = []
        for _ in 0..<5 {
            off.append(framesPerSecond(.off, frames: 300))
            on.append(framesPerSecond(.standard, frames: 300))
        }
        let offFPS = off.sorted()[2]
        let onFPS = on.sorted()[2]
        print(String(format: "WATERMARK_BENCH 4096x4096 3 shapes: off %.1f fps, on %.1f fps, cost %.2f%%",
                     offFPS, onFPS, (offFPS - onFPS) / offFPS * 100))
    }
}
