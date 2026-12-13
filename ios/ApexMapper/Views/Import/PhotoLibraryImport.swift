import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// A video picked from the Photos library, copied to a private temporary file.
///
/// `PhotosPicker` runs out of process, so the app needs no photo-library permission and sees only what
/// the person picks. The system's file is valid only inside the import closure, so it is copied to a
/// unique temporary folder first; the caller moves it into the media store and then calls `discard()`.
struct PickedMovie: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { received in
            try PickedMovie(url: copyToTemporaryFolder(received.file))
        }
    }

    static func copyToTemporaryFolder(_ source: URL, fileManager: FileManager = .default) throws -> URL {
        let folder = fileManager.temporaryDirectory
            .appendingPathComponent("PhotosImport", isDirectory: true)
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        var name = source.lastPathComponent
        if source.pathExtension.isEmpty { name += ".mov" }
        let destination = folder.appendingPathComponent(name)
        do {
            try fileManager.copyItem(at: source, to: destination)
        } catch {
            try? fileManager.removeItem(at: folder)
            throw error
        }
        return destination
    }

    /// Removes the temporary copy once the media store has its own copy.
    func discard(fileManager: FileManager = .default) {
        try? fileManager.removeItem(at: url.deletingLastPathComponent())
    }
}
