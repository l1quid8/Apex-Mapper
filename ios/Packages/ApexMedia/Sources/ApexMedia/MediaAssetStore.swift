import Foundation
import ApexCore

/// Local sandbox media store for imported and generated video clips.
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

    /// Copies a user-selected video into the local media store and returns its portable `VisualInput`.
    public func importVideo(from sourceURL: URL) throws -> VisualInput {
        lock.lock()
        defer { lock.unlock() }

        try fileManager.createDirectory(at: mediaDirectory, withIntermediateDirectories: true)

        let rawExt = sourceURL.pathExtension.lowercased()
        let ext = rawExt.isEmpty ? "mp4" : rawExt
        let rawStem = sourceURL.deletingPathExtension().lastPathComponent
        let sanitizedStem = rawStem
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: ":", with: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let baseStem = sanitizedStem.isEmpty ? "video" : sanitizedStem

        var candidateStem = baseStem
        var destination = mediaDirectory.appendingPathComponent("\(candidateStem).\(ext)")
        var suffix = 1
        while fileManager.fileExists(atPath: destination.path) {
            if destination.standardizedFileURL == sourceURL.standardizedFileURL {
                return VisualInput(kind: .video, name: candidateStem, ext: ext)
            }
            candidateStem = "\(baseStem)-\(suffix)"
            destination = mediaDirectory.appendingPathComponent("\(candidateStem).\(ext)")
            suffix += 1
        }

        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }
        try fileManager.copyItem(at: sourceURL, to: destination)
        return VisualInput(kind: .video, name: candidateStem, ext: ext)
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
}
