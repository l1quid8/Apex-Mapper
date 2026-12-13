import XCTest
import CoreGraphics
import Metal
import ApexCore
import ApexMedia
@testable import ApexRender

/// Acceptance Gate 3 & Dual-Surface Synchronization tests:
/// - Verifies ONE `SharedRenderClock` + ONE `SlotVideoPlaybackPool` driving TWO `ApexMetalRenderer`
///   instances (`mode: .editor` and `mode: .externalOutput`) produce byte-for-byte identical pixels
///   inside the mapped quad across timeline transitions (`1799 -> A`, `1800 -> B`, `3000 -> A`,
///   and looped `4800 -> 0 -> A`).
/// - Verifies M3 calibration test pattern (`showsTestPattern = true`) renders independently without
///   mutating `document.play.show` or `SharedRenderClock`.
/// - Verifies `ThumbnailRenderer` renders distinct, cached `CGImage` thumbnails for Scene A vs Scene B.
final class DualSurfaceSyncTests: XCTestCase {
    private let targetWidth = 160
    private let targetHeight = 90 // Exact 16:9 target

    func testDualSurfaceEditorAndExternalOutputMatchByteForByteAcrossTimelineSequence() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let fixedHostTime: CFTimeInterval = 1_000.0
        let sharedClock = SharedRenderClock(epochHostTime: fixedHostTime)
        let sharedPool = SlotVideoPlaybackPool(device: device)

        guard let editorRenderer = ApexMetalRenderer(
            device: device,
            mode: .editor,
            videoPool: sharedPool,
            renderClock: sharedClock
        ),
        let externalRenderer = ApexMetalRenderer(
            device: device,
            mode: .externalOutput,
            videoPool: sharedPool,
            renderClock: sharedClock
        ) else {
            throw XCTSkip("Unable to initialize Metal renderers on this device")
        }

        XCTAssertTrue(editorRenderer.videoPool === externalRenderer.videoPool)
        XCTAssertTrue(editorRenderer.renderClock === externalRenderer.renderClock)

        let (doc, sceneAID, sceneBID) = makeTwoSceneShowDocument()
        let show = try XCTUnwrap(doc.play.show)
        let totalDuration = try ShowTimelineEngine.totalDurationTicks(for: show.clips)
        XCTAssertEqual(totalDuration, 4_800)

        let editorTarget = try makeRenderTarget(device: device, width: targetWidth, height: targetHeight)
        let editorStencil = try makeStencilTarget(device: device, width: targetWidth, height: targetHeight)
        let externalTarget = try makeRenderTarget(device: device, width: targetWidth, height: targetHeight)
        let externalStencil = try makeStencilTarget(device: device, width: targetWidth, height: targetHeight)

        let projection = RenderProjectionConfig(aspectRatio: 16.0 / 9.0, showsTestPattern: false)

        // Interior rectangle strictly inside the mapped quad [0.15..0.85] x [0.15..0.85]
        // At 160x90, quad spans x in [24, 136], y in [13.5, 76.5] -> sample [32..<128, 18..<72]
        let interiorRegion = MTLRegionMake2D(32, 18, 96, 54)

        // Compute looped 4800 -> 0 tick deterministically via engine
        let loopedResult = ShowTimelineEngine.advancePlayhead(
            currentTicks: 4_500,
            deltaTicks: 300,
            totalDurationTicks: totalDuration,
            isLooping: true
        )
        XCTAssertEqual(loopedResult.ticks, 0)
        XCTAssertFalse(loopedResult.reachedEnd)

        let checkpoints: [(label: String, ticks: Int64, expectedSceneID: String)] = [
            ("tick-1799-A", 1_799, sceneAID),
            ("tick-1800-B", 1_800, sceneBID),
            ("tick-3000-A", 3_000, sceneAID),
            ("loop-4800-to-0-A", loopedResult.ticks, sceneAID)
        ]

        var capturedQuadBytesByLabel: [String: [UInt8]] = [:]

        for checkpoint in checkpoints {
            let resolved = try XCTUnwrap(
                ShowTimelineEngine.resolve(ticks: checkpoint.ticks, in: show),
                "Expected resolved position for \(checkpoint.label)"
            )
            XCTAssertEqual(resolved.scene.id, checkpoint.expectedSceneID, "Wrong scene at \(checkpoint.label)")

            let presentationDoc = ShowTimelineEngine.presentationDocument(
                from: doc,
                at: checkpoint.ticks,
                useTimeline: true
            )
            XCTAssertEqual(presentationDoc.play.slots, resolved.scene.slots)

            // Sync the single shared clock to the resolved clip's local media offset
            sharedClock.syncTimeline(
                mediaSeconds: resolved.mediaSourceSeconds,
                isPlaying: true,
                remainingClipSeconds: resolved.remainingClipSeconds,
                hostTime: fixedHostTime
            )
            let elapsed = sharedClock.elapsedSeconds(at: fixedHostTime)
            XCTAssertEqual(elapsed, Float(resolved.mediaSourceSeconds), accuracy: 1e-5)

            // Both surfaces derive batches from the exact same presentationDocument
            let editorBatches = RenderSceneBuilder.buildBatches(document: presentationDoc, selectedWarpID: nil)
            let externalBatches = RenderSceneBuilder.buildBatches(document: presentationDoc, selectedWarpID: nil)
            XCTAssertEqual(editorBatches, externalBatches)

            XCTAssertTrue(
                editorRenderer.renderOffscreen(
                    batches: editorBatches,
                    targetTexture: editorTarget,
                    stencilTexture: editorStencil,
                    elapsed: elapsed,
                    projection: projection
                ),
                "Editor offscreen render failed at \(checkpoint.label)"
            )
            XCTAssertTrue(
                externalRenderer.renderOffscreen(
                    batches: externalBatches,
                    targetTexture: externalTarget,
                    stencilTexture: externalStencil,
                    elapsed: elapsed,
                    projection: projection
                ),
                "External offscreen render failed at \(checkpoint.label)"
            )

            let editorInterior = readBGRA(from: editorTarget, region: interiorRegion)
            let externalInterior = readBGRA(from: externalTarget, region: interiorRegion)

            // Pixels inside the mapped quad must match BYTE-FOR-BYTE between phone and external output
            XCTAssertEqual(
                editorInterior,
                externalInterior,
                "Phone editor and external output pixels diverged inside mapped quad at \(checkpoint.label)"
            )
            XCTAssertTrue(hasVisibleColor(editorInterior), "Expected rendered visual pixels inside quad at \(checkpoint.label)")

            // Outside the quad, external output stays pure black while editor uses its dark canvas backdrop
            let externalOutside = readPixel(from: externalTarget, x: 4, y: 4)
            XCTAssertEqual(externalOutside.r, 0)
            XCTAssertEqual(externalOutside.g, 0)
            XCTAssertEqual(externalOutside.b, 0)

            capturedQuadBytesByLabel[checkpoint.label] = externalInterior
        }

        // Scene A frames must differ cleanly from Scene B frame
        let bytesA1799 = try XCTUnwrap(capturedQuadBytesByLabel["tick-1799-A"])
        let bytesB1800 = try XCTUnwrap(capturedQuadBytesByLabel["tick-1800-B"])
        let bytesA3000 = try XCTUnwrap(capturedQuadBytesByLabel["tick-3000-A"])
        let bytesALoop0 = try XCTUnwrap(capturedQuadBytesByLabel["loop-4800-to-0-A"])

        XCTAssertNotEqual(bytesA1799, bytesB1800, "Scene A (discoTexture) at 1799 must differ from Scene B (flowGradient) at 1800")
        XCTAssertNotEqual(bytesA3000, bytesB1800, "Scene A at 3000 must differ from Scene B at 1800")
        XCTAssertNotEqual(bytesALoop0, bytesB1800, "Looped Scene A at 0 must differ from Scene B at 1800")

        // Tick 3000 (start of second A clip, sourceStart=0) and looped tick 0 (start of first A clip, sourceStart=0)
        // both render Scene A at mediaSeconds=0.0, so they must match byte-for-byte!
        XCTAssertEqual(bytesA3000, bytesALoop0, "Scene A at clip-local t=0 should render deterministically at tick 3000 and looped tick 0")
    }

    func testCalibrationGridIndependenceLeavesShowAndSharedClockUntouched() throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let fixedHostTime: CFTimeInterval = 2_500.0
        let sharedClock = SharedRenderClock(epochHostTime: fixedHostTime)
        let sharedPool = SlotVideoPlaybackPool(device: device)
        guard let externalRenderer = ApexMetalRenderer(
            device: device,
            mode: .externalOutput,
            videoPool: sharedPool,
            renderClock: sharedClock
        ) else {
            throw XCTSkip("Unable to initialize external Metal renderer")
        }

        let (doc, _, _) = makeTwoSceneShowDocument()
        let originalShow = try XCTUnwrap(doc.play.show)

        // Lock shared clock to a paused timeline offset
        sharedClock.syncTimeline(mediaSeconds: 1.25, isPlaying: false, remainingClipSeconds: 1.75, hostTime: fixedHostTime)
        let expectedElapsed = sharedClock.elapsedSeconds(at: fixedHostTime)
        XCTAssertEqual(expectedElapsed, 1.25, accuracy: 1e-5)

        let presentationDoc = ShowTimelineEngine.presentationDocument(from: doc, at: 750, useTimeline: true)
        let batches = RenderSceneBuilder.buildBatches(document: presentationDoc, selectedWarpID: nil)

        let normalTarget = try makeRenderTarget(device: device, width: targetWidth, height: targetHeight)
        let normalStencil = try makeStencilTarget(device: device, width: targetWidth, height: targetHeight)
        let gridTarget = try makeRenderTarget(device: device, width: targetWidth, height: targetHeight)
        let resumedTarget = try makeRenderTarget(device: device, width: targetWidth, height: targetHeight)
        let resumedStencil = try makeStencilTarget(device: device, width: targetWidth, height: targetHeight)

        // 1. Render normal show frame
        XCTAssertTrue(externalRenderer.renderOffscreen(
            batches: batches,
            targetTexture: normalTarget,
            stencilTexture: normalStencil,
            elapsed: expectedElapsed,
            projection: RenderProjectionConfig(aspectRatio: 16.0 / 9.0, showsTestPattern: false)
        ))

        // 2. Enable M3 calibration test pattern
        externalRenderer.update(document: presentationDoc, selectedWarpID: nil, showsTestPattern: true)
        XCTAssertTrue(externalRenderer.renderOffscreen(
            batches: batches,
            targetTexture: gridTarget,
            stencilTexture: nil,
            elapsed: expectedElapsed,
            projection: RenderProjectionConfig(aspectRatio: 16.0 / 9.0, showsTestPattern: true)
        ))

        // Verify calibration grid actually drew (bright center crosshair + border, distinct from show art)
        let centerPixel = readPixel(from: gridTarget, x: targetWidth / 2, y: targetHeight / 2)
        XCTAssertGreaterThan(centerPixel.r, 180)
        XCTAssertGreaterThan(centerPixel.g, 180)
        XCTAssertGreaterThan(centerPixel.b, 180)

        let fullRegion = MTLRegionMake2D(0, 0, targetWidth, targetHeight)
        let normalBytes = readBGRA(from: normalTarget, region: fullRegion)
        let gridBytes = readBGRA(from: gridTarget, region: fullRegion)
        XCTAssertNotEqual(normalBytes, gridBytes, "Calibration test pattern must replace show content when enabled")

        // Verify document.play.show and SharedRenderClock are completely untouched
        XCTAssertEqual(doc.play.show, originalShow)
        XCTAssertTrue(sharedClock.isTimelineMode)
        XCTAssertFalse(sharedClock.isPlaying)
        XCTAssertEqual(sharedClock.elapsedSeconds(at: fixedHostTime + 5.0), expectedElapsed, accuracy: 1e-6)

        // 3. Disabling test pattern immediately resumes exact byte-for-byte show rendering
        externalRenderer.update(document: presentationDoc, selectedWarpID: nil, showsTestPattern: false)
        XCTAssertTrue(externalRenderer.renderOffscreen(
            batches: batches,
            targetTexture: resumedTarget,
            stencilTexture: resumedStencil,
            elapsed: sharedClock.elapsedSeconds(at: fixedHostTime + 5.0),
            projection: RenderProjectionConfig(aspectRatio: 16.0 / 9.0, showsTestPattern: false)
        ))
        let resumedBytes = readBGRA(from: resumedTarget, region: fullRegion)
        XCTAssertEqual(normalBytes, resumedBytes, "Disabling calibration test pattern must restore exact show output")
    }

    func testBrowserSourcesAreVisibleDistinctAndAnimated() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let renderer = try XCTUnwrap(ThumbnailRenderer(device: device))
        var stills = Set<Data>()
        for shader in StarterShaderID.allCases {
            let input = VisualInput(kind: .shader, name: shader.rawValue)
            let size = CGSize(width: 128, height: 128)
            let a = await renderer.cgImage(for: .source(input, elapsed: 0.5), size: size)
            let b = await renderer.cgImage(for: .source(input, elapsed: 1.75), size: size)
            let pixels = readCGImageBytes(try XCTUnwrap(a))
            XCTAssertTrue(hasVisibleColor(pixels), shader.rawValue)
            XCTAssertTrue(stills.insert(Data(pixels)).inserted, "Duplicate preview for \(shader.rawValue)")
            if shader.shaderIndex >= 3 {
                XCTAssertNotEqual(Data(pixels), Data(readCGImageBytes(try XCTUnwrap(b))), shader.rawValue)
            }
        }
    }

    func testExplicitClearDoesNotFallBackToLegacyAllWarps() throws {
        var doc = PresetLoader.makeBuiltIn(.starterCube)
        doc.play.slots = [VisualSlot(input: VisualInput(kind: .shader, name: "flowGradient"))]
        XCTAssertEqual(RenderSceneBuilder.buildBatches(document: doc).first?.quads.count, 3)
        doc.play.slots[0].assignShapes([])
        let cleared = try JSONDecoder().decode(MappingDocument.self, from: JSONEncoder().encode(doc))
        XCTAssertTrue(RenderSceneBuilder.buildBatches(document: cleared).flatMap(\.quads).isEmpty)
        let first = doc.mapping.warpViews[0].warpID
        doc.play.slots[0].assignShapes([first])
        ShowTimelineEngine.removeWarpReferences(warpID: first, in: &doc)
        XCTAssertTrue(RenderSceneBuilder.buildBatches(document: doc).flatMap(\.quads).isEmpty)
    }

    func testThumbnailRendererRendersDistinctCachedCGImagesForSceneAVsSceneB() async throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let thumbnailRenderer = ThumbnailRenderer(device: device) else {
            throw XCTSkip("No Metal device available in this environment")
        }

        let (doc, sceneAID, sceneBID) = makeTwoSceneShowDocument()
        let show = try XCTUnwrap(doc.play.show)
        let sceneA = try XCTUnwrap(show.scene(id: sceneAID))
        let sceneB = try XCTUnwrap(show.scene(id: sceneBID))

        let thumbSize = CGSize(width: 96, height: 54)
        XCTAssertEqual(thumbnailRenderer.renderCount, 0)

        let rawImageA = await thumbnailRenderer.cgImage(
            for: .scene(sceneA, mapping: doc.mapping, elapsed: 0.5),
            size: thumbSize
        )
        let imageA = try XCTUnwrap(rawImageA)
        XCTAssertEqual(imageA.width, 96)
        XCTAssertEqual(imageA.height, 54)
        XCTAssertEqual(thumbnailRenderer.renderCount, 1)

        let rawImageB = await thumbnailRenderer.cgImage(
            for: .scene(sceneB, mapping: doc.mapping, elapsed: 0.5),
            size: thumbSize
        )
        let imageB = try XCTUnwrap(rawImageB)
        XCTAssertEqual(imageB.width, 96)
        XCTAssertEqual(imageB.height, 54)
        XCTAssertEqual(thumbnailRenderer.renderCount, 2)

        let bytesA = readCGImageBytes(imageA)
        let bytesB = readCGImageBytes(imageB)
        XCTAssertTrue(hasVisibleColor(bytesA), "Scene A thumbnail should have rendered non-black pixels")
        XCTAssertTrue(hasVisibleColor(bytesB), "Scene B thumbnail should have rendered non-black pixels")
        XCTAssertNotEqual(bytesA, bytesB, "Scene A (discoTexture) and Scene B (flowGradient) thumbnails must differ")

        // Second lookup for both scenes must hit the in-memory cache without re-rendering
        let rawCachedA = await thumbnailRenderer.cgImage(
            for: .scene(sceneA, mapping: doc.mapping, elapsed: 0.5),
            size: thumbSize
        )
        let cachedA = try XCTUnwrap(rawCachedA)
        let rawCachedB = await thumbnailRenderer.cgImage(
            for: .scene(sceneB, mapping: doc.mapping, elapsed: 0.5),
            size: thumbSize
        )
        let cachedB = try XCTUnwrap(rawCachedB)
        XCTAssertEqual(thumbnailRenderer.renderCount, 2, "Cached scene thumbnails must not trigger redundant GPU renders")
        XCTAssertEqual(readCGImageBytes(cachedA), bytesA)
        XCTAssertEqual(readCGImageBytes(cachedB), bytesB)

        // Mutating Scene A invalidates its cache key and renders a fresh, distinct thumbnail
        var editedSceneA = sceneA
        editedSceneA.slots[0].fxStack = [FXItem.make(.invert, isEnabled: true, intensity: 1.0)]
        let rawEditedImageA = await thumbnailRenderer.cgImage(
            for: .scene(editedSceneA, mapping: doc.mapping, elapsed: 0.5),
            size: thumbSize
        )
        let editedImageA = try XCTUnwrap(rawEditedImageA)
        XCTAssertEqual(thumbnailRenderer.renderCount, 3)
        XCTAssertNotEqual(readCGImageBytes(editedImageA), bytesA)
    }

    // MARK: - Fixtures & GPU Helpers

    private func makeTwoSceneShowDocument() -> (document: MappingDocument, sceneAID: String, sceneBID: String) {
        let quadID = "quad-sync-main"
        let quad = WarpView(
            warpID: quadID,
            kind: .quad,
            points: [
                NormalizedPoint(x: 0.15, y: 0.15),
                NormalizedPoint(x: 0.85, y: 0.15),
                NormalizedPoint(x: 0.85, y: 0.85),
                NormalizedPoint(x: 0.15, y: 0.85)
            ],
            isVisible: true,
            isSelected: false
        )

        let slotA = VisualSlot(
            slotID: "slot-sync-a",
            name: "Scene A Disco",
            input: VisualInput(kind: .shader, name: "discoTexture"),
            cropRect: .unit,
            opacity: 1.0,
            selectedWarpIDs: [quadID],
            borderGlowEnabled: false
        )
        let slotB = VisualSlot(
            slotID: "slot-sync-b",
            name: "Scene B Flow",
            input: VisualInput(kind: .shader, name: "flowGradient"),
            cropRect: .unit,
            opacity: 1.0,
            selectedWarpIDs: [quadID],
            borderGlowEnabled: false
        )

        let sceneAID = "scene-sync-a"
        let sceneBID = "scene-sync-b"
        let sceneA = ShowScene(id: sceneAID, name: "Scene A", color: "#8B5CF6", slots: [slotA], activeSlotIndex: 0)
        let sceneB = ShowScene(id: sceneBID, name: "Scene B", color: "#34D399", slots: [slotB], activeSlotIndex: 0)

        let clips = [
            ShowClip(id: "clip-sync-a1", sceneID: sceneAID, sourceStartTicks: 0, durationTicks: 1_800),
            ShowClip(id: "clip-sync-b", sceneID: sceneBID, sourceStartTicks: 0, durationTicks: 1_200),
            ShowClip(id: "clip-sync-a2", sceneID: sceneAID, sourceStartTicks: 0, durationTicks: 1_800)
        ]

        let show = ShowSection(
            version: ShowSection.currentSchemaVersion,
            activeSceneID: sceneAID,
            scenes: [sceneA, sceneB],
            clips: clips
        )

        let doc = MappingDocument(
            name: "Dual Surface Sync Show",
            mapping: MappingSection(
                canvasRect: .unit,
                warpViews: [quad],
                projection: ProjectionSettings(aspect: .widescreen)
            ),
            play: PlaySection(activeSlotIndex: 0, slots: [slotA], show: show)
        )
        return (doc, sceneAID, sceneBID)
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

    private func readBGRA(from texture: MTLTexture, region: MTLRegion) -> [UInt8] {
        let bytesPerRow = region.size.width * 4
        var buffer = [UInt8](repeating: 0, count: bytesPerRow * region.size.height)
        texture.getBytes(
            &buffer,
            bytesPerRow: bytesPerRow,
            from: region,
            mipmapLevel: 0
        )
        return buffer
    }

    private func readPixel(from texture: MTLTexture, x: Int, y: Int) -> (b: UInt8, g: UInt8, r: UInt8, a: UInt8) {
        let px = readBGRA(from: texture, region: MTLRegionMake2D(x, y, 1, 1))
        return (px[0], px[1], px[2], px[3])
    }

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

    private func hasVisibleColor(_ bgraBytes: [UInt8]) -> Bool {
        var i = 0
        while i + 3 < bgraBytes.count {
            if bgraBytes[i] > 15 || bgraBytes[i + 1] > 15 || bgraBytes[i + 2] > 15 {
                return true
            }
            i += 4
        }
        return false
    }
}
