import CoreGraphics
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers
import XCTest
import ApexCore
@testable import ApexMedia

final class ImageMediaTests: XCTestCase {
    private var root: URL!
    private var store: MediaAssetStore!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ImageMediaTests-\(UUID().uuidString)", isDirectory: true)
        store = MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media", isDirectory: true))
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    /// Encodes a solid image, optionally with transparency and an EXIF orientation.
    private func imageData(width: Int, height: Int, alpha: Bool = false, orientation: Int? = nil,
                           type: UTType = .png) throws -> Data {
        let info = alpha ? CGImageAlphaInfo.premultipliedLast.rawValue : CGImageAlphaInfo.noneSkipLast.rawValue
        let context = try XCTUnwrap(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info
        ))
        context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: alpha ? 0.5 : 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try XCTUnwrap(context.makeImage())
        let data = NSMutableData()
        let dest = try XCTUnwrap(CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil))
        var props: [CFString: Any] = [:]
        if let orientation { props[kCGImagePropertyOrientation] = orientation }
        CGImageDestinationAddImage(dest, image, props as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(dest))
        return data as Data
    }

    private func pixelSize(of input: VisualInput) throws -> (Int, Int) {
        let image = try XCTUnwrap(store.loadImage(for: input))
        return (image.width, image.height)
    }

    func testImportAppliesOrientationAndStoresJPEG() throws {
        // EXIF 6 = rotate 90° clockwise, so a 40×20 sensor image displays as 20×40.
        let input = try store.importImage(data: imageData(width: 40, height: 20, orientation: 6, type: .jpeg),
                                          suggestedName: "Photo 1")
        XCTAssertEqual(input, VisualInput(kind: .image, name: "Photo 1", ext: "jpg"))
        XCTAssertEqual(VisualCatalog.resolve(input), .imageAsset(name: "Photo 1", ext: "jpg"))
        let (w, h) = try pixelSize(of: input)
        XCTAssertEqual(w, 20)
        XCTAssertEqual(h, 40)

        let second = try store.importImage(data: imageData(width: 4, height: 4), suggestedName: "Photo 1")
        XCTAssertEqual(second.name, "Photo 1-1", "never overwrites an earlier import")
    }

    func testImportKeepsTransparencyAsPNGAndScalesLargeImages() throws {
        let transparent = try store.importImage(data: imageData(width: 8, height: 8, alpha: true), suggestedName: "logo")
        XCTAssertEqual(transparent.ext, "png")

        let wide = try store.importImage(data: imageData(width: 5000, height: 100), suggestedName: nil)
        XCTAssertEqual(wide.name, "image")
        let (w, _) = try pixelSize(of: wide)
        XCTAssertEqual(w, MediaAssetStore.maxImagePixelSize)
    }

    func testImportRejectsDataThatIsNotAnImage() {
        XCTAssertThrowsError(try store.importImage(data: Data("nope".utf8), suggestedName: "x")) { error in
            XCTAssertEqual(error as? MediaAssetError, .unreadableImage)
        }
        XCTAssertTrue(store.importedMedia().isEmpty)
    }

    func testImportFromFileReusesStoredCopy() throws {
        let source = root.appendingPathComponent("pic.png")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try imageData(width: 6, height: 6).write(to: source)
        let first = try store.importImage(from: source)
        XCTAssertEqual(first.name, "pic")
        let stored = try XCTUnwrap(store.resolveImageURL(for: first))
        XCTAssertEqual(try store.importImage(from: stored), first, "re-applying a stored image does not copy it")
        XCTAssertEqual(store.importedMedia().count, 1)
    }

    func testListingDeletingAndMissingMedia() throws {
        let image = try store.importImage(data: imageData(width: 4, height: 4), suggestedName: "still")
        let videoSource = root.appendingPathComponent("clip.mov")
        try Data("fake".utf8).write(to: videoSource)
        let video = try store.importVideo(from: videoSource)
        let demo = try store.ensureDemoLoopVideo()

        let listed = store.importedMedia().map(\.lastPathComponent)
        XCTAssertEqual(Set(listed), ["still.jpg", "clip.mov"], "the demo loop is not listed")

        let slots = [image, video].enumerated().map { index, input in
            VisualSlot(slotID: "s\(index)", name: "s\(index)", input: input, cropRect: .unit, opacity: 1,
                       selectedWarpIDs: [], maskWarpIDs: [], fxStack: [], fxCropSplitIndex: 0)
        }
        XCTAssertTrue(store.missingVideoInputs(in: slots).isEmpty)

        try store.deleteMedia(at: XCTUnwrap(store.resolveImageURL(for: image)))
        XCTAssertEqual(store.missingVideoInputs(in: slots), [image])
        XCTAssertFalse(store.isVideoAvailable(for: image))
        XCTAssertEqual(store.importedMedia().map(\.lastPathComponent), ["clip.mov"])

        // Only files directly inside the store may be deleted, and never the demo loop.
        let demoURL = try XCTUnwrap(store.resolveVideoURL(name: demo.name, ext: demo.ext ?? "mp4"))
        XCTAssertThrowsError(try store.deleteMedia(at: demoURL))
        XCTAssertThrowsError(try store.deleteMedia(at: videoSource))
        XCTAssertTrue(FileManager.default.fileExists(atPath: videoSource.path))
    }

    func testPoolLoadsImageTexturesAndReleasesThem() throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("No Metal device") }
        let pool = SlotVideoPlaybackPool(device: device, mediaStore: store)
        let input = try store.importImage(data: imageData(width: 30, height: 10), suggestedName: "wall")
        let slot = VisualSlot(slotID: "a", name: "a", input: input, cropRect: .unit, opacity: 1,
                              selectedWarpIDs: [], maskWarpIDs: [], fxStack: [], fxCropSplitIndex: 0)
        var twin = slot
        twin.slotID = "b"

        pool.syncImages(slots: [slot, twin])
        let deadline = Date().addingTimeInterval(5)
        while !(pool.hasImageTexture(forSlotID: "a") && pool.hasImageTexture(forSlotID: "b")), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.01))
        }
        let texture = try XCTUnwrap(pool.texture(forSlotID: "a"))
        XCTAssertEqual(texture.width, 30)
        XCTAssertEqual(texture.height, 10)
        XCTAssertEqual(texture.pixelFormat, .bgra8Unorm)
        XCTAssertTrue(pool.texture(forSlotID: "b") === texture, "slots showing the same file share one texture")
        XCTAssertEqual(pool.activeProviderCount, 0, "images never start a video player")

        pool.syncImages(slots: [])
        XCTAssertNil(pool.texture(forSlotID: "a"))
        XCTAssertEqual(pool.imageTextureCount, 0)
    }
}
