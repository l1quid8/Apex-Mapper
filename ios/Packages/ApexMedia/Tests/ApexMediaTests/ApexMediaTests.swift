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

    func testVisualLibraryNamesAndShaderSlotsStayStable() {
        // The raw name is written into .mapping.json and the slot is compiled into the Metal
        // dispatcher, so neither can change once a visual has shipped.
        let library: [(StarterShaderID, String, UInt32)] = [
            (.firstSnow, "firstSnow", 25), (.candyCane, "candyCane", 26),
            (.peppermintSwirl, "peppermintSwirl", 27), (.twinkleLights, "twinkleLights", 28),
            (.frostCrystals, "frostCrystals", 29), (.holidayPlaid, "holidayPlaid", 30),
            (.baubles, "baubles", 31), (.tinselTree, "tinselTree", 32),
            (.northStar, "northStar", 33), (.giftWrap, "giftWrap", 34),
            (.nordicKnit, "nordicKnit", 35), (.icicleDrip, "icicleDrip", 36),
            (.emberFire, "emberFire", 37), (.lavaLamp, "lavaLamp", 38),
            (.poolLight, "poolLight", 39), (.nebula, "nebula", 40),
            (.warpStars, "warpStars", 41), (.dataRain, "dataRain", 42),
            (.mosaic, "mosaic", 43), (.neonMaze, "neonMaze", 44),
            (.retroGrid, "retroGrid", 45), (.sunburst, "sunburst", 46),
            (.pulseBars, "pulseBars", 47), (.fireworks, "fireworks", 48)
        ]
        for (shader, name, slot) in library {
            XCTAssertEqual(shader.rawValue, name)
            XCTAssertEqual(shader.shaderIndex, slot, name)
            XCTAssertTrue(shader.isLibraryVisual, name)
        }
        XCTAssertEqual(Set(library.map(\.0)), Set(StarterShaderID.allCases.filter(\.isLibraryVisual)))
        XCTAssertEqual(StarterShaderID.firstLibraryShaderIndex, 25)
        XCTAssertFalse(StarterShaderID.aurora.isLibraryVisual)
        XCTAssertFalse(StarterShaderID.discoTexture.isLibraryVisual)

        let all = StarterShaderID.allCases
        XCTAssertEqual(all.map(\.shaderIndex).sorted(), Array(0..<UInt32(all.count)), "Every slot is used exactly once")
        XCTAssertEqual(Set(all.map(\.displayName)).count, all.count, "Display names are unique")
        for shader in all {
            for term in shader.searchTerms {
                XCTAssertEqual(term, term.lowercased(), shader.rawValue)
                XCTAssertFalse(term.isEmpty, shader.rawValue)
            }
        }
        XCTAssertTrue(StarterShaderID.firstSnow.searchTerms.contains("christmas"))
        XCTAssertTrue(StarterShaderID.aurora.searchTerms.isEmpty)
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

    func testVideoFrameProviderLoadPausedSeekAndResume() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available on this host")
        }

        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexProviderSeek-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let demoInput = try store.ensureDemoLoopVideo()
        let url = try XCTUnwrap(store.resolveVideoURL(name: demoInput.name, ext: demoInput.ext ?? "mp4"))

        let provider = try XCTUnwrap(VideoFrameProvider(device: device))
        provider.load(url: url, loop: true, autoplay: false)

        XCTAssertTrue(provider.isPaused)
        XCTAssertEqual(provider.allowsExternalPlayback, false)
        XCTAssertEqual(provider.lastSeekTargetSeconds, 0)

        // Wait briefly for asset duration to become available (demo loop is 2.0s @ 30fps)
        let durationDeadline = Date().addingTimeInterval(2.0)
        while provider.durationSeconds == nil && Date() < durationDeadline {
            try await Task.sleep(nanoseconds: 25_000_000)
        }
        let duration = try XCTUnwrap(provider.durationSeconds, "Demo clip duration should load")
        XCTAssertEqual(duration, 2.0, accuracy: 0.1)

        // Forward seek while paused
        let forwardDone = expectation(description: "forward seek")
        provider.seek(toSeconds: 0.75) { _ in
            forwardDone.fulfill()
        }
        await fulfillment(of: [forwardDone], timeout: 3.0)
        XCTAssertTrue(provider.isPaused)
        XCTAssertEqual(provider.lastSeekTargetSeconds ?? -1, 0.75, accuracy: 0.001)

        // Verify paused scrub decodes a Metal texture via preferredItemTime / currentTime
        var scrubbedTexture: MTLTexture?
        let seekTime = CMTime(seconds: 0.75, preferredTimescale: 600)
        let texDeadline = Date().addingTimeInterval(3.0)
        while Date() < texDeadline {
            if let tex = provider.currentMetalTexture(preferredItemTime: seekTime) {
                scrubbedTexture = tex
                break
            }
            try await Task.sleep(nanoseconds: 40_000_000)
        }
        let tex = try XCTUnwrap(scrubbedTexture, "Paused seek should decode a Metal texture")
        XCTAssertEqual(tex.width, 256)
        XCTAssertEqual(tex.height, 256)

        // Backward scrub
        let backwardDone = expectation(description: "backward seek")
        provider.seek(toSeconds: 0.25) { _ in
            backwardDone.fulfill()
        }
        await fulfillment(of: [backwardDone], timeout: 3.0)
        XCTAssertEqual(provider.lastSeekTargetSeconds ?? -1, 0.25, accuracy: 0.001)

        // Looping wrap past duration
        provider.seek(toSeconds: duration + 0.5)
        XCTAssertEqual(provider.lastSeekTargetSeconds ?? -1, 0.5, accuracy: 0.02)

        // Negative & non-finite clamp to 0
        provider.seek(toSeconds: -3.0)
        XCTAssertEqual(provider.lastSeekTargetSeconds, 0)
        provider.seek(toSeconds: .nan)
        XCTAssertEqual(provider.lastSeekTargetSeconds, 0)

        // Resume and pause via setPlaying
        provider.setPlaying(true)
        XCTAssertFalse(provider.isPaused)
        provider.setPlaying(false)
        XCTAssertTrue(provider.isPaused)

        // Non-looping load clamps seek to duration
        provider.load(url: url, loop: false, autoplay: false)
        let nonLoopDeadline = Date().addingTimeInterval(2.0)
        while provider.durationSeconds == nil && Date() < nonLoopDeadline {
            try await Task.sleep(nanoseconds: 25_000_000)
        }
        let nonLoopDuration = try XCTUnwrap(provider.durationSeconds)
        provider.seek(toSeconds: nonLoopDuration + 5.0)
        XCTAssertEqual(provider.lastSeekTargetSeconds ?? -1, nonLoopDuration, accuracy: 0.02)
        XCTAssertEqual(provider.allowsExternalPlayback, false)

        provider.stop()
    }

    func testSlotVideoPlaybackPoolTransportAndSeekPropagation() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available on this host")
        }

        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexPoolTransport-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let clip = try store.ensureDemoLoopVideo()
        let slot1 = VisualSlot(slotID: "slot-1", name: "Slot 1", input: clip)
        let slot2 = VisualSlot(slotID: "slot-2", name: "Slot 2", input: clip)
        let slot3 = VisualSlot(slotID: "slot-3", name: "Slot 3", input: clip)

        let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
        XCTAssertTrue(pool.isPlaying)

        // Initial sync starts playing by default
        pool.sync(slots: [slot1])
        let p1 = try XCTUnwrap(pool.provider(forSlotID: "slot-1"))
        XCTAssertFalse(p1.isPaused)
        XCTAssertEqual(p1.allowsExternalPlayback, false)

        // Pause pool and seek all to 0.9s
        pool.setPlaying(false)
        XCTAssertFalse(pool.isPlaying)
        XCTAssertTrue(p1.isPaused)

        pool.seekAll(toSeconds: 0.9)
        XCTAssertEqual(p1.lastSeekTargetSeconds ?? -1, 0.9, accuracy: 0.01)

        // Wait briefly for p1's AVPlayer currentTime to settle near 0.9s
        let settleDeadline = Date().addingTimeInterval(2.0)
        while abs(p1.currentPlaybackSeconds - 0.9) > 0.15 && Date() < settleDeadline {
            try await Task.sleep(nanoseconds: 25_000_000)
        }

        // Seeking within drift threshold should skip re-seeking p1
        pool.seekAll(toSeconds: 0.92, onlyIfDriftExceeds: 0.3)
        XCTAssertEqual(p1.lastSeekTargetSeconds ?? -1, 0.9, accuracy: 0.01)

        // Geometry or selection updates must not send the remembered 0.92 target
        // to an already synchronized player, even with an explicit autoplay argument.
        pool.sync(slots: [slot1], autoplay: false)
        XCTAssertEqual(p1.lastSeekTargetSeconds ?? -1, 0.9, accuracy: 0.001)
        pool.sync(slots: [slot1], autoplay: true)
        XCTAssertEqual(p1.lastSeekTargetSeconds ?? -1, 0.9, accuracy: 0.001)
        pool.setPlaying(false)

        // Adding a new slot while paused & in timeline mode should start paused at pending seek target (0.92)
        pool.sync(slots: [slot1, slot2])
        let p2 = try XCTUnwrap(pool.provider(forSlotID: "slot-2"))
        XCTAssertTrue(p2.isPaused)
        XCTAssertEqual(p2.allowsExternalPlayback, false)
        XCTAssertEqual(p2.lastSeekTargetSeconds ?? -1, 0.92, accuracy: 0.01)

        // Resume propagates to all active providers
        pool.setPlaying(true)
        XCTAssertTrue(pool.isPlaying)
        XCTAssertFalse(p1.isPaused)
        XCTAssertFalse(p2.isPaused)

        // Clearing timeline seek target prevents newly synced slots from auto-seeking
        pool.clearTimelineSeekTarget()
        pool.sync(slots: [slot1, slot2, slot3], autoplay: false)
        let p3 = try XCTUnwrap(pool.provider(forSlotID: "slot-3"))
        XCTAssertTrue(p3.isPaused)
        XCTAssertEqual(p3.lastSeekTargetSeconds, 0)

        pool.stopAll()
    }

    func testMediaAssetStoreMissingMediaDiagnosticsAndAvailability() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexMissingMedia-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let demoInput = try store.ensureDemoLoopVideo()
        let shaderInput = VisualInput(kind: .shader, name: "discoTexture")
        let missingA = VisualInput(kind: .video, name: "missing-clip-16x91", ext: "mp4")
        let missingB = VisualInput(kind: .video, name: "missing-clip-berry", ext: "mov")

        XCTAssertTrue(store.isVideoAvailable(for: demoInput, bundles: []))
        XCTAssertTrue(store.isVideoAvailable(for: shaderInput, bundles: []))
        XCTAssertFalse(store.isVideoAvailable(for: missingA, bundles: []))
        XCTAssertFalse(store.isVideoAvailable(for: missingB, bundles: []))

        let slots = [
            VisualSlot(slotID: "s1", name: "Valid", input: demoInput),
            VisualSlot(slotID: "s2", name: "Shader", input: shaderInput),
            VisualSlot(slotID: "s3", name: "Missing A1", input: missingA),
            VisualSlot(slotID: "s4", name: "Missing B", input: missingB),
            VisualSlot(slotID: "s5", name: "Missing A Duplicate", input: missingA)
        ]

        let missing = store.missingVideoInputs(in: slots, bundles: [])
        XCTAssertEqual(missing, [missingA, missingB])

        if let device = MTLCreateSystemDefaultDevice() {
            let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
            XCTAssertEqual(pool.missingMedia(for: slots), [missingA, missingB])
        }
    }

    func testMediaAssetStoreExtractsVideoStillFrame() throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexStillFrame-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        let store = MediaAssetStore(mediaDirectory: tempRoot)
        let demoInput = try store.ensureDemoLoopVideo()
        let missingInput = VisualInput(kind: .video, name: "no-such-video", ext: "mp4")
        let shaderInput = VisualInput(kind: .shader, name: "discoTexture")

        let still = store.extractVideoStillFrame(
            for: demoInput,
            atSeconds: 0.5,
            maximumSize: CGSize(width: 128, height: 128),
            bundles: []
        )
        let cgImage = try XCTUnwrap(still, "Should extract a real CGImage from the generated demo loop")
        XCTAssertGreaterThan(cgImage.width, 0)
        XCTAssertGreaterThan(cgImage.height, 0)
        XCTAssertLessThanOrEqual(cgImage.width, 128)
        XCTAssertLessThanOrEqual(cgImage.height, 128)

        XCTAssertNil(store.extractVideoStillFrame(for: missingInput, bundles: []))
        XCTAssertNil(store.extractVideoStillFrame(for: shaderInput, bundles: []))
    }

    func testVideoFrameProviderDeferredSeekWrapsAfterDurationLoads() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal GPU available")
        }

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexDeferredSeek-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = MediaAssetStore(mediaDirectory: tempDir)
        let demoInput = try store.ensureDemoLoopVideo()
        let url = try XCTUnwrap(store.resolveVideoURL(name: demoInput.name, ext: demoInput.ext ?? "mp4"))

        let provider = try XCTUnwrap(VideoFrameProvider(device: device))
        defer { provider.stop() }

        // Load paused and immediately seek past the ~2s clip duration before async duration finishes loading.
        provider.load(url: url, loop: true, autoplay: false)
        provider.seek(toSeconds: 5.5, toleranceSeconds: 0.01)

        var resolvedDuration: Double?
        for _ in 0..<60 {
            if let dur = provider.durationSeconds,
               let target = provider.lastSeekTargetSeconds,
               target < dur {
                resolvedDuration = dur
                break
            }
            try await Task.sleep(nanoseconds: 50_000_000)
        }

        let duration = try XCTUnwrap(resolvedDuration, "Expected duration and wrapped seek target")
        let expectedWrapped = 5.5.truncatingRemainder(dividingBy: duration)
        let actualTarget = try XCTUnwrap(provider.lastSeekTargetSeconds)
        XCTAssertEqual(actualTarget, expectedWrapped, accuracy: 0.05)
    }

    func testSlotVideoPlaybackPoolPreloadPromotionEvictionAndClear() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal GPU available")
        }

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexPreloadPool-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let store = MediaAssetStore(mediaDirectory: tempDir)
        let demoInput = try store.ensureDemoLoopVideo()
        let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
        defer { pool.stopAll() }

        let slotA = VisualSlot(slotID: "slot-a", name: "A", input: demoInput)
        let slotB = VisualSlot(slotID: "slot-b", name: "B", input: demoInput)
        let slotC = VisualSlot(slotID: "slot-c", name: "C", input: demoInput)
        let slotD = VisualSlot(slotID: "slot-d", name: "D", input: demoInput)

        // Start active playback on slotA
        pool.sync(slots: [slotA], autoplay: true)
        XCTAssertEqual(pool.activeProviderCount, 1)
        XCTAssertEqual(pool.preloadedProviderCount, 0)

        // Preload upcoming slotB at clip offset 0.5s
        pool.preload(slots: [slotB], targetSeconds: 0.5, maxPreloaded: 2)
        XCTAssertEqual(pool.preloadedProviderCount, 1)
        let preloadedB = try XCTUnwrap(pool.preloadedProvider(forSlotID: "slot-b"))
        XCTAssertTrue(preloadedB.isPaused)
        XCTAssertEqual(preloadedB.loadCount, 1)

        // Cut to slotB: must promote exact preloaded provider instance with zero reload
        pool.sync(slots: [slotB], autoplay: true)
        XCTAssertEqual(pool.activeProviderCount, 1)
        XCTAssertEqual(pool.preloadedProviderCount, 0)
        let promotedB = try XCTUnwrap(pool.provider(forSlotID: "slot-b"))
        XCTAssertTrue(preloadedB === promotedB, "Expected preload promotion without cold AVPlayer recreation")
        XCTAssertEqual(promotedB.loadCount, 1)
        XCTAssertFalse(promotedB.isPaused)

        // Bounded preload eviction when cap is exceeded
        pool.preload(slots: [slotA, slotC, slotD], targetSeconds: 0.25, maxPreloaded: 2)
        XCTAssertEqual(pool.preloadedProviderCount, 2)
        XCTAssertNil(pool.preloadedProvider(forSlotID: "slot-a"))
        XCTAssertNotNil(pool.preloadedProvider(forSlotID: "slot-c"))
        XCTAssertNotNil(pool.preloadedProvider(forSlotID: "slot-d"))

        pool.clearPreloaded()
        XCTAssertEqual(pool.preloadedProviderCount, 0)
        XCTAssertEqual(pool.activeProviderCount, 1)
    }
}
