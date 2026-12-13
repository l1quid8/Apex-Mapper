import SwiftUI
import UniformTypeIdentifiers
import ApexCore

/// `FileDocument` wrapper for exporting `.mapping.json` projects via iOS Files.
struct MappingFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    static var writableContentTypes: [UTType] { [.json] }

    var data: Data

    init(document: MappingDocument) {
        var synced = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: document)
        ShowTimelineEngine.synchronizeShowFromActiveBank(&synced.play)
        self.data = (try? PresetLoader.encode(synced, prettyPrinted: true)) ?? Data("{}".utf8)
    }

    init(configuration: ReadConfiguration) throws {
        guard let fileData = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = fileData
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
