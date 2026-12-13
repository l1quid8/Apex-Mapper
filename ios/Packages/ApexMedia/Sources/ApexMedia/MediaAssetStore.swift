import AVFoundation
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import ApexCore

/// Errors raised while importing or deleting local media.
public enum MediaAssetError: LocalizedError, Equatable {
    case unreadableImage
    case notDeletable

    public var errorDescription: String? {
        switch self {
        case .unreadableImage: return "That image could not be read."
        case .notDeletable: return "That item can't be deleted."
        }
    }
}

/// Local sandbox media store for imported and generated video clips and still images.
/// Resolves `.mapping.json` `VisualInput(kind: .video, name: ..., ext: ...)` entries cleanly
/// while preserving exact filenames (including quirks like `16x91`/`16xs9`).
public final class MediaAssetStore: @unchecked Sendable {
    public static let demoLoopName = "apex-demo-pulse"
    public static let demoLoopExt = "mp4"

    public let mediaDirectory: URL
    private let fileManager: FileManager
    private let lock = NSLock()

    public static let shared: MediaAssetStore = {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let dir = appSupport.appendingPathComponent("ApexMapper/Media", isDirectory: true)
        return MediaAssetStore(mediaDirectory: dir)
    }()

    public init(mediaDirectory: URL, fileManager: FileManager = .default) {
        self.mediaDirectory = mediaDirectory
        self.fileManager = fileManager
    }

    /// File extensions the store lists as videos.
    public static let videoExtensions: Set<String> = ["mp4", "mov", "m4v"]
    /// File extensions the store lists as still images. Imports are always re-encoded to JPEG or PNG.
    public static let imageExtensions: Set<String> = ["jpg", "jpeg", "png", "heic"]
    /// Longest side, in pixels, an imported image is scaled down to. Covers a 4K projector.
    public static let maxImagePixelSize = 3840

    /// Copies a user-selected video into the local media store and returns its portable `VisualInput`.
    public func importVideo(from sourceURL: URL) throws -> VisualInput {
        lock.lock()
        defer { lock.unlock() }

        try fileManager.createDirectory(at: mediaDirectory, withIntermediateDirectories: true)

        let rawExt = sourceURL.pathExtension.lowercased()
        let ext = rawExt.isEmpty ? "mp4" : rawExt
        let stem = sourceURL.deletingPathExtension().lastPathComponent
        // Re-applying a file that already lives in the store reuses it instead of copying again.
        let existing = mediaDirectory.appendingPathComponent(sourceURL.lastPathComponent)
        if existing.standardizedFileURL == sourceURL.standardizedFileURL,
           fileManager.fileExists(atPath: existing.path) {
            return VisualInput(kind: .video, name: stem, ext: ext)
        }
        let candidateStem = uniqueStem(for: stem, ext: ext, fallback: "video")
        let destination = mediaDirectory.appendingPathComponent("\(candidateStem).\(ext)")

        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }
        try fileManager.copyItem(at: sourceURL, to: destination)
        return VisualInput(kind: .video, name: candidateStem, ext: ext)
    }

    /// Imports a still image from a file (Files app) into the media store.
    /// Already-stored images are reused as they are.
    public func importImage(from sourceURL: URL) throws -> VisualInput {
        let existing = mediaDirectory.appendingPathComponent(sourceURL.lastPathComponent)
        if existing.standardizedFileURL == sourceURL.standardizedFileURL,
           fileManager.fileExists(atPath: existing.path) {
            return VisualInput(
                kind: .image,
                name: sourceURL.deletingPathExtension().lastPathComponent,
                ext: sourceURL.pathExtension.lowercased()
            )
        }
        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }
        let data = try Data(contentsOf: sourceURL)
        return try importImage(data: data, suggestedName: sourceURL.deletingPathExtension().lastPathComponent)
    }

    /// Decodes image data (HEIC, JPEG, PNG, RAW previews…), applies its EXIF orientation, scales it so the
    /// longest side is at most `maxImagePixelSize`, and stores it as PNG when it has transparency, JPEG otherwise.
    /// Normalising here means the renderer never has to handle orientation or huge camera files.
    public func importImage(data: Data, suggestedName: String?) throws -> VisualInput {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0 else {
            throw MediaAssetError.unreadableImage
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxImagePixelSize,
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw MediaAssetError.unreadableImage
        }
        let hasAlpha: Bool
        switch image.alphaInfo {
        case .none, .noneSkipFirst, .noneSkipLast: hasAlpha = false
        default: hasAlpha = true
        }
        let ext = hasAlpha ? "png" : "jpg"
        let type = hasAlpha ? UTType.png : UTType.jpeg

        lock.lock()
        defer { lock.unlock() }
        try fileManager.createDirectory(at: mediaDirectory, withIntermediateDirectories: true)
        let stem = uniqueStem(for: suggestedName ?? "", ext: ext, fallback: "image")
        let destination = mediaDirectory.appendingPathComponent("\(stem).\(ext)")
        guard let dest = CGImageDestinationCreateWithURL(destination as CFURL, type.identifier as CFString, 1, nil) else {
            throw MediaAssetError.unreadableImage
        }
        let properties: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: 0.92]
        CGImageDestinationAddImage(dest, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(dest) else {
            try? fileManager.removeItem(at: destination)
            throw MediaAssetError.unreadableImage
        }
        return VisualInput(kind: .image, name: stem, ext: ext)
    }

    /// Lists imported videos and images, newest first. The generated demo loop is not included.
    public func importedMedia() -> [URL] {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .isRegularFileKey]
        let contents = (try? fileManager.contentsOfDirectory(
            at: mediaDirectory, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]
        )) ?? []
        let listed = Self.videoExtensions.union(Self.imageExtensions)
        return contents
            .filter { listed.contains($0.pathExtension.lowercased()) }
            .filter { $0.deletingPathExtension().lastPathComponent != Self.demoLoopName }
            .map { url -> (URL, Date) in
                let date = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
                // Rebuild from the store directory so re-applying resolves to the existing copy.
                return (mediaDirectory.appendingPathComponent(url.lastPathComponent), date ?? .distantPast)
            }
            .sorted { $0.1 > $1.1 }
            .map(\.0)
    }

    /// Deletes an imported file from the media store. Only files directly inside the store can be deleted,
    /// and the generated demo loop is refused. Slots that used the file show the missing-media banner.
    public func deleteMedia(at url: URL) throws {
        let file = url.standardizedFileURL
        guard file.deletingLastPathComponent().path == mediaDirectory.standardizedFileURL.path,
              file.deletingPathExtension().lastPathComponent != Self.demoLoopName else {
            throw MediaAssetError.notDeletable
        }
        lock.lock()
        defer { lock.unlock() }
        try fileManager.removeItem(at: file)
    }

    /// Returns a stem whose `<stem>.<ext>` does not exist yet, appending `-1`, `-2`… when needed.
    /// Call with `lock` held.
    private func uniqueStem(for rawStem: String, ext: String, fallback: String) -> String {
        let sanitizedStem = rawStem
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: ":", with: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let baseStem = sanitizedStem.isEmpty ? fallback : sanitizedStem
        var candidate = baseStem
        var suffix = 1
        while fileManager.fileExists(atPath: mediaDirectory.appendingPathComponent("\(candidate).\(ext)").path) {
            candidate = "\(baseStem)-\(suffix)"
            suffix += 1
        }
        return candidate
    }

    /// Ensures the built-in clean-room procedural demo video clip exists on disk and returns its `VisualInput`.
    public func ensureDemoLoopVideo() throws -> VisualInput {
        lock.lock()
        defer { lock.unlock() }

        try fileManager.createDirectory(at: mediaDirectory, withIntermediateDirectories: true)
        let destination = mediaDirectory.appendingPathComponent("\(Self.demoLoopName).\(Self.demoLoopExt)")
        if !fileManager.fileExists(atPath: destination.path) {
            try SampleVideoGenerator.generateLoopClip(at: destination)
        }
        return VisualInput(kind: .video, name: Self.demoLoopName, ext: Self.demoLoopExt)
    }

    /// Resolves a video `(name, ext)` pair from the media directory, direct file path, or app bundles.
    public func resolveVideoURL(
        name: String,
        ext: String,
        bundles: [Bundle] = [.main]
    ) -> URL? {
        let normalizedExt = ext.isEmpty ? "mp4" : ext
        let exactFile = mediaDirectory.appendingPathComponent("\(name).\(normalizedExt)")
        if fileManager.fileExists(atPath: exactFile.path) {
            return exactFile
        }

        // Also check if `name` already includes its extension in the media directory
        let literalFile = mediaDirectory.appendingPathComponent(name)
        if fileManager.fileExists(atPath: literalFile.path) {
            return literalFile
        }

        // Check absolute path if supplied directly
        if name.hasPrefix("/") {
            let directURL = URL(fileURLWithPath: name)
            if fileManager.fileExists(atPath: directURL.path) {
                return directURL
            }
        }

        // Fall back to app bundle lookup (preserving exact verbatim name)
        for bundle in bundles {
            if let bundled = bundle.url(forResource: name, withExtension: normalizedExt) {
                return bundled
            }
        }

        return nil
    }

    /// Returns `true` when `input` is not file-backed or its video or image file resolves to a readable URL.
    public func isVideoAvailable(for input: VisualInput, bundles: [Bundle] = [.main]) -> Bool {
        guard let (name, ext) = Self.fileReference(for: input) else {
            return true
        }
        return resolveVideoURL(name: name, ext: ext, bundles: bundles) != nil
    }

    /// The `(name, ext)` file reference for a video or image input, or `nil` for shaders and other kinds.
    public static func fileReference(for input: VisualInput) -> (name: String, ext: String)? {
        switch VisualCatalog.resolve(input) {
        case .videoAsset(let name, let ext):
            return (name, ext)
        case .imageAsset(let name, let ext):
            return (name, (ext?.isEmpty == false) ? ext! : "jpg")
        default:
            return nil
        }
    }

    /// Resolves the file URL of a stored image input.
    public func resolveImageURL(for input: VisualInput, bundles: [Bundle] = [.main]) -> URL? {
        guard case .imageAsset = VisualCatalog.resolve(input),
              let (name, ext) = Self.fileReference(for: input) else {
            return nil
        }
        return resolveVideoURL(name: name, ext: ext, bundles: bundles)
    }

    /// Decodes a stored image input, scaled so its longest side is at most `maxPixelSize`.
    public func loadImage(for input: VisualInput, maxPixelSize: Int? = nil, bundles: [Bundle] = [.main]) -> CGImage? {
        guard let url = resolveImageURL(for: input, bundles: bundles),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }
        var options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true
        ]
        options[kCGImageSourceThumbnailMaxPixelSize] = maxPixelSize ?? Self.maxImagePixelSize
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    /// Returns deduplicated video and image `VisualInput`s from `slots` whose files cannot be resolved,
    /// preserving order.
    public func missingVideoInputs(in slots: [VisualSlot], bundles: [Bundle] = [.main]) -> [VisualInput] {
        var missing: [VisualInput] = []
        var seen: Set<VisualInput> = []
        for slot in slots {
            guard let (name, ext) = Self.fileReference(for: slot.input) else {
                continue
            }
            if resolveVideoURL(name: name, ext: ext, bundles: bundles) == nil {
                if seen.insert(slot.input).inserted {
                    missing.append(slot.input)
                }
            }
        }
        return missing
    }

    /// Synchronously extracts a single still-frame `CGImage` from a resolved video input using `AVAssetImageGenerator`
    /// without spawning an `AVPlayer`.
    public func extractVideoStillFrame(
        for input: VisualInput,
        atSeconds seconds: Double = 0,
        maximumSize: CGSize = CGSize(width: 320, height: 320),
        bundles: [Bundle] = [.main]
    ) -> CGImage? {
        guard case .videoAsset(let name, let ext) = VisualCatalog.resolve(input),
              let url = resolveVideoURL(name: name, ext: ext, bundles: bundles) else {
            return nil
        }

        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = maximumSize
        let tolerance = CMTime(seconds: 0.1, preferredTimescale: 600)
        generator.requestedTimeToleranceBefore = tolerance
        generator.requestedTimeToleranceAfter = tolerance

        let safeSeconds = seconds.isFinite ? max(0, seconds) : 0
        let requestedTime = CMTime(seconds: safeSeconds, preferredTimescale: 600)
        if let image = try? generator.copyCGImage(at: requestedTime, actualTime: nil) {
            return image
        }
        if safeSeconds > 0 {
            return try? generator.copyCGImage(at: .zero, actualTime: nil)
        }
        return nil
    }
}
