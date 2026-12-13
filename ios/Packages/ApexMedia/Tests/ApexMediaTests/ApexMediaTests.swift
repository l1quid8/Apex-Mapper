import AVFoundation
import Metal
import XCTest
import ApexCore
@testable import ApexMedia

final class ApexMediaTests: XCTestCase {
    func testStarterShadersResolveAndHaveValidParameterBounds() {
        for shader in StarterShaderID.allCases {
            let input = VisualInput(kind: .shader, name: shader.rawValue)
            XCTAssertEqual(VisualCatalog.resolve(input), .starterShader(shader))

            for param in shader.parameters {
                XCTAssertLessThan(param.minValue, param.maxValue)
                XCTAssertGreaterThanOrEqual(param.defaultValue, param.minValue)
                XCTAssertLessThanOrEqual(param.defaultValue, param.maxValue)
            }
        }
    }

    func testVideoInputNamesArePreservedVerbatim() {
        let quirkyNames = [
            "xmas-illustrated-pattern-forest-down-12s-16x91",
            "xmas-illustrated-pattern-berry-left-12s-16xs9"
        ]
        for name in quirkyNames {
            let input = VisualInput(kind: .video, name: name, ext: "mp4")
            XCTAssertEqual(VisualCatalog.resolve(input), .videoAsset(name: name, ext: "mp4"))
        }
    }

    func testUnknownShaderResolvesGracefully() {
        let input = VisualInput(kind: .shader, name: "futureShader99")
        XCTAssertEqual(VisualCatalog.resolve(input), .unresolved(kind: .shader, name: "futureShader99"))
    }

    func testMediaAssetStoreImportsResolvesAndDeduplicatesFilenames() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexMediaTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot.appendingPathComponent("Media", isDirectory: true))
        let srcDir = tempRoot.appendingPathComponent("Source", isDirectory: true)
        try FileManager.default.createDirectory(at: srcDir, withIntermediateDirectories: true)

        let clipA = srcDir.appendingPathComponent("loop-16x91.mp4")
        try Data("fake-mp4-a".utf8).write(to: clipA)

        let input1 = try store.importVideo(from: clipA)
        XCTAssertEqual(input1.kind, .video)
        XCTAssertEqual(input1.name, "loop-16x91")
        XCTAssertEqual(input1.ext, "mp4")
        XCTAssertNotNil(store.resolveVideoURL(name: input1.name, ext: input1.ext ?? "mp4"))

        // Second import with same basename should suffix instead of overwriting
        let input2 = try store.importVideo(from: clipA)
        XCTAssertEqual(input2.name, "loop-16x91-1")
        XCTAssertNotNil(store.resolveVideoURL(name: input2.name, ext: input2.ext ?? "mp4"))
    }

    func testDemoLoopVideoGenerationAndSlotPlaybackPoolLifecycle() async throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexMediaDemo-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let demoInput = try store.ensureDemoLoopVideo()
        XCTAssertEqual(demoInput.kind, .video)

        let resolvedURL = try XCTUnwrap(store.resolveVideoURL(name: demoInput.name, ext: demoInput.ext ?? "mp4"))
        let asset = AVURLAsset(url: resolvedURL)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        XCTAssertFalse(tracks.isEmpty, "Generated demo video should have a valid video track")

        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available on this host")
        }

        let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
        let videoSlot = VisualSlot(slotID: "slot-video", name: "Demo", input: demoInput)
        let shaderSlot = VisualSlot(slotID: "slot-shader", name: "Shader", input: VisualInput(kind: .shader, name: "discoTexture"))

        pool.sync(slots: [videoSlot, shaderSlot])
        XCTAssertEqual(pool.activeProviderCount, 1)

        // Wait briefly for AVPlayer to decode at least one BGRA frame into CVMetalTextureCache
        var decodedTexture: MTLTexture?
        let deadline = Date().addingTimeInterval(3.0)
        while Date() < deadline {
            if let tex = pool.texture(forSlotID: videoSlot.slotID) {
                decodedTexture = tex
                break
            }
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        let tex = try XCTUnwrap(decodedTexture, "AVPlayer + CVMetalTextureCache should produce a live MTLTexture")
        XCTAssertEqual(tex.width, 256)
        XCTAssertEqual(tex.height, 256)
        XCTAssertEqual(tex.pixelFormat, .bgra8Unorm)

        // Switching slot back to shader should stop & release the video provider
        pool.sync(slots: [shaderSlot])
        XCTAssertEqual(pool.activeProviderCount, 0)
    }
}
