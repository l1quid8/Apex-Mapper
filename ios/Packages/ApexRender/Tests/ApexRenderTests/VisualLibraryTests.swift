import XCTest
import CoreGraphics
import CoreText
import ImageIO
import Metal
import UniformTypeIdentifiers
import ApexCore
import ApexMedia
@testable import ApexRender

/// The visual library (`ApexVisualLibrary.metal`) compiles apart from the core shaders and is
/// drawn through its own pipeline. These tests cover that path end to end on a real GPU.
final class VisualLibraryTests: XCTestCase {
    private let libraryVisuals = StarterShaderID.allCases.filter(\.isLibraryVisual)

    func testVisualLibraryCompilesAndBuildsItsSharedPipeline() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let library = try VisualLibraryPipeline.makeLibrary(device: device)
        XCTAssertNotNil(library.makeFunction(name: "apex_library_vertex"))
        XCTAssertNotNil(library.makeFunction(name: "apex_library_fragment"))

        let shared = VisualLibraryPipeline.shared(for: device)
        XCTAssertTrue(shared === VisualLibraryPipeline.shared(for: device), "One pipeline per GPU")
        XCTAssertNotNil(shared.pipeline(wait: true))
        XCTAssertNil(shared.buildError)
    }

    func testLivePathNeverWaitsForTheLibraryBuild() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let finished = try XCTUnwrap(VisualLibraryPipeline.shared(for: device).pipeline(wait: true))

        // Hold the build open so the outcome does not depend on how fast the compiler is.
        let gate = DispatchSemaphore(value: 0)
        let builds = Counter()
        let held = VisualLibraryPipeline(device: device) {
            builds.increment()
            gate.wait()
            return finished
        }
        XCTAssertNil(held.pipeline(wait: false), "A live frame must not block on the compiler")
        XCTAssertNil(held.pipeline(wait: false), "It stays dark, without waiting, until the build ends")
        gate.signal()
        XCTAssertTrue(held.pipeline(wait: true) === finished, "Offscreen rendering waits for the pipeline")
        XCTAssertTrue(held.pipeline(wait: false) === finished, "Once built, live frames get it immediately")
        XCTAssertEqual(builds.value, 1, "The library is compiled once, however many frames ask for it")
        XCTAssertNil(held.buildError)
    }

    func testFailedLibraryBuildLeavesSlotsDarkWithoutRetrying() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let builds = Counter()
        let broken = VisualLibraryPipeline(device: device) {
            builds.increment()
            throw NSError(domain: "VisualLibraryTests", code: 7)
        }
        XCTAssertNil(broken.pipeline(wait: true), "Waiting returns instead of hanging when the build fails")
        XCTAssertNil(broken.pipeline(wait: true))
        XCTAssertNil(broken.pipeline(wait: false))
        XCTAssertEqual((broken.buildError as NSError?)?.code, 7)
        XCTAssertEqual(builds.value, 1)
    }

    func testEveryLibraryVisualSurvivesReverseTimePauseAndDensityExtremes() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let renderer = try XCTUnwrap(ThumbnailRenderer(device: device))
        XCTAssertEqual(libraryVisuals.count, 24)

        for shader in libraryVisuals {
            let forward = try await pixels(renderer, shader, elapsed: 0.5)
            let reversed = try await pixels(renderer, shader, elapsed: 0.5) { $0.speed = -1.0 }
            let pausedEarly = try await pixels(renderer, shader, elapsed: 0.5) { $0.speed = 0.0 }
            let pausedLate = try await pixels(renderer, shader, elapsed: 1.75) { $0.speed = 0.0 }
            let zoomedIn = try await pixels(renderer, shader, elapsed: 0.5) { $0.density = 0.0 }
            let zoomedOut = try await pixels(renderer, shader, elapsed: 0.5) { $0.density = 1.0 }
            let late = try await pixels(renderer, shader, elapsed: 20_000.5)

            for (label, frame) in [("forward", forward), ("reversed", reversed), ("paused", pausedEarly),
                                   ("zoomed in", zoomedIn), ("zoomed out", zoomedOut), ("late", late)] {
                XCTAssertGreaterThan(litFraction(frame), 0.002, "\(shader.rawValue) is dark when \(label)")
            }
            XCTAssertNotEqual(forward, reversed, "\(shader.rawValue) ignores the speed direction")
            XCTAssertEqual(pausedEarly, pausedLate, "\(shader.rawValue) moves while paused")
            XCTAssertNotEqual(forward, zoomedOut, "\(shader.rawValue) ignores density")
        }
    }

    func testLibraryVisualsHonourHueSaturationAndBrightness() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let renderer = try XCTUnwrap(ThumbnailRenderer(device: device))
        // Candy Cane is mostly saturated red and white, so each adjustment is easy to measure.
        let neutral = try await pixels(renderer, .candyCane, elapsed: 0.5)
        let grey = try await pixels(renderer, .candyCane, elapsed: 0.5) { $0.saturation = 0.0 }
        let turned = try await pixels(renderer, .candyCane, elapsed: 0.5) { $0.hue = 0.33 }
        let dim = try await pixels(renderer, .candyCane, elapsed: 0.5) { $0.brightness = 0.0 }

        XCTAssertGreaterThan(meanChroma(neutral), 40, "The neutral frame should be strongly coloured")
        XCTAssertLessThan(meanChroma(grey), 2, "Saturation at zero is greyscale")
        XCTAssertNotEqual(neutral, turned)
        XCTAssertGreaterThan(meanChannels(turned).g, meanChannels(turned).r, "A third of a turn moves red to green")
        XCTAssertGreaterThan(meanChannels(neutral).r, meanChannels(neutral).g)
        XCTAssertLessThan(meanLuma(dim), meanLuma(neutral) * 0.4, "Brightness at zero dims to a quarter")
        XCTAssertGreaterThan(meanLuma(dim), 4, "Brightness at zero is dim, not black")
    }

    /// Design aid, skipped in normal runs. Writes one labelled sheet of every catalog visual, drawn
    /// through the same thumbnail path the Visual Browser uses:
    ///
    ///     APEX_VISUAL_SHEET_DIR=/tmp/sheets swift test --package-path ios/Packages/ApexRender \
    ///         --filter VisualLibraryTests/testWriteContactSheetWhenRequested
    func testWriteContactSheetWhenRequested() async throws {
        guard let folder = ProcessInfo.processInfo.environment["APEX_VISUAL_SHEET_DIR"], !folder.isEmpty else {
            throw XCTSkip("Set APEX_VISUAL_SHEET_DIR to write a contact sheet")
        }
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("Requires Metal") }
        let renderer = try XCTUnwrap(ThumbnailRenderer(device: device))
        let shaders = StarterShaderID.allCases
        let columns = 7
        let tile = 220
        let label = 24
        let gap = 6
        let rows = (shaders.count + columns - 1) / columns
        let width = columns * tile + (columns + 1) * gap
        let height = rows * (tile + label) + (rows + 1) * gap
        let context = try XCTUnwrap(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.11, green: 0.11, blue: 0.14, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let font = CTFontCreateWithName("Helvetica" as CFString, 13, nil)
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.92, alpha: 1)
        ]
        for (index, shader) in shaders.enumerated() {
            let input = VisualInput(kind: .shader, name: shader.rawValue)
            let rendered = await renderer.cgImage(for: .source(input, elapsed: 0.5), size: CGSize(width: tile, height: tile))
            let image = try XCTUnwrap(rendered, shader.rawValue)
            let x = gap + (index % columns) * (tile + gap)
            let top = gap + (index / columns) * (tile + label + gap)
            // Core Graphics counts rows from the bottom.
            let y = height - top - tile
            context.draw(image, in: CGRect(x: x, y: y, width: tile, height: tile))
            let text = NSAttributedString(string: "\(shader.shaderIndex)  \(shader.displayName)", attributes: attributes)
            context.textPosition = CGPoint(x: x + 2, y: y - 17)
            CTLineDraw(CTLineCreateWithAttributedString(text), context)
        }
        let url = URL(fileURLWithPath: folder, isDirectory: true).appendingPathComponent("apex-visuals.png")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let destination = try XCTUnwrap(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, try XCTUnwrap(context.makeImage()), nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        print("Contact sheet: \(url.path)")
    }

    // MARK: - Helpers

    private final class Counter: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        func increment() {
            lock.lock()
            count += 1
            lock.unlock()
        }

        var value: Int {
            lock.lock()
            defer { lock.unlock() }
            return count
        }
    }

    private func pixels(
        _ renderer: ThumbnailRenderer,
        _ shader: StarterShaderID,
        elapsed: Float,
        adjust: ((inout SlotAdjustParams) -> Void)? = nil
    ) async throws -> [UInt8] {
        var slot = VisualSlot(input: VisualInput(kind: .shader, name: shader.rawValue))
        if let adjust {
            var params = slot.adjustParams
            adjust(&params)
            slot.adjustParams = params
        }
        let image = await renderer.cgImage(for: .slot(slot, elapsed: elapsed), size: CGSize(width: 96, height: 96))
        return readBGRA(try XCTUnwrap(image, shader.rawValue))
    }

    private func readBGRA(_ image: CGImage) -> [UInt8] {
        let width = image.width
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        bytes.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress,
                  let context = CGContext(
                    data: base,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: bitmapInfo
                  ) else { return }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }

    /// Share of pixels with any channel clearly above black.
    private func litFraction(_ bgra: [UInt8]) -> Double {
        var lit = 0
        for i in stride(from: 0, to: bgra.count - 3, by: 4) where max(bgra[i], bgra[i + 1], bgra[i + 2]) > 24 {
            lit += 1
        }
        return Double(lit) / Double(bgra.count / 4)
    }

    private func meanChannels(_ bgra: [UInt8]) -> (r: Double, g: Double, b: Double) {
        var sums = (r: 0.0, g: 0.0, b: 0.0)
        for i in stride(from: 0, to: bgra.count - 3, by: 4) {
            sums.b += Double(bgra[i])
            sums.g += Double(bgra[i + 1])
            sums.r += Double(bgra[i + 2])
        }
        let count = Double(bgra.count / 4)
        return (sums.r / count, sums.g / count, sums.b / count)
    }

    private func meanLuma(_ bgra: [UInt8]) -> Double {
        let mean = meanChannels(bgra)
        return 0.2126 * mean.r + 0.7152 * mean.g + 0.0722 * mean.b
    }

    /// Average spread between the strongest and weakest channel of each pixel.
    private func meanChroma(_ bgra: [UInt8]) -> Double {
        var total = 0.0
        for i in stride(from: 0, to: bgra.count - 3, by: 4) {
            let high = max(bgra[i], bgra[i + 1], bgra[i + 2])
            let low = min(bgra[i], bgra[i + 1], bgra[i + 2])
            total += Double(high - low)
        }
        return total / Double(bgra.count / 4)
    }
}
