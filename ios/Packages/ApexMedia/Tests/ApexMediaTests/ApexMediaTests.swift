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

    func testSlotVideoPlaybackPoolReuseReloadRemovalAndStopAll() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available on this host")
        }

        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexPoolLifecycle-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let clipA = try store.ensureDemoLoopVideo()
        let urlA = try XCTUnwrap(store.resolveVideoURL(name: clipA.name, ext: clipA.ext ?? "mp4")).standardizedFileURL

        // Create a second distinct video file in the store
        let copySource = tempRoot.appendingPathComponent("source-clip-b.mp4")
        try FileManager.default.copyItem(at: urlA, to: copySource)
        let clipB = try store.importVideo(from: copySource)
        let urlB = try XCTUnwrap(store.resolveVideoURL(name: clipB.name, ext: clipB.ext ?? "mp4")).standardizedFileURL
        XCTAssertNotEqual(urlA, urlB)

        let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
        let slot1A = VisualSlot(slotID: "slot-1", name: "Slot 1", input: clipA)
        let slot1B = VisualSlot(slotID: "slot-1", name: "Slot 1", input: clipB)
        let slot2A = VisualSlot(slotID: "slot-2", name: "Slot 2", input: clipA)
        let missingSlot = VisualSlot(slotID: "slot-missing", name: "Missing", input: VisualInput(kind: .video, name: "does-not-exist", ext: "mp4"))

        // 1. Create single provider (unresolved video slot is ignored)
        pool.sync(slots: [slot1A, missingSlot])
        XCTAssertEqual(pool.activeProviderCount, 1)
        let provider1 = try XCTUnwrap(pool.provider(forSlotID: "slot-1"))
        XCTAssertEqual(provider1.loadedURL?.standardizedFileURL, urlA)
        XCTAssertEqual(provider1.loadCount, 1)
        XCTAssertEqual(provider1.allowsExternalPlayback, false)

        // 2. Re-syncing identical slot reuses provider without double-loading
        pool.sync(slots: [slot1A])
        XCTAssertEqual(pool.activeProviderCount, 1)
        XCTAssertTrue(pool.provider(forSlotID: "slot-1") === provider1)
        XCTAssertEqual(provider1.loadCount, 1)

        // 3. Reloading same slot with a new URL reuses provider instance and loads once
        pool.sync(slots: [slot1B])
        XCTAssertEqual(pool.activeProviderCount, 1)
        XCTAssertTrue(pool.provider(forSlotID: "slot-1") === provider1)
        XCTAssertEqual(provider1.loadedURL?.standardizedFileURL, urlB)
        XCTAssertEqual(provider1.loadCount, 2)

        // 4. Adding a second video slot creates a second provider without reloading the first
        pool.sync(slots: [slot1B, slot2A])
        XCTAssertEqual(pool.activeProviderCount, 2)
        let provider2 = try XCTUnwrap(pool.provider(forSlotID: "slot-2"))
        XCTAssertFalse(provider1 === provider2)
        XCTAssertEqual(provider1.loadCount, 2)
        XCTAssertEqual(provider2.loadCount, 1)
        XCTAssertEqual(provider2.loadedURL?.standardizedFileURL, urlA)

        // 5. Removing slot-1 stops only provider1 and keeps provider2 untouched
        pool.sync(slots: [slot2A])
        XCTAssertEqual(pool.activeProviderCount, 1)
        XCTAssertNil(pool.provider(forSlotID: "slot-1"))
        XCTAssertNil(provider1.loadedURL)
        XCTAssertTrue(pool.provider(forSlotID: "slot-2") === provider2)
        XCTAssertEqual(provider2.loadedURL?.standardizedFileURL, urlA)
        XCTAssertEqual(provider2.loadCount, 1)

        // 6. stopAll stops remaining providers and clears pool state
        pool.stopAll()
        XCTAssertEqual(pool.activeProviderCount, 0)
        XCTAssertNil(pool.provider(forSlotID: "slot-2"))
        XCTAssertNil(provider2.loadedURL)
        XCTAssertNil(pool.texture(forSlotID: "slot-2"))
    }
}
