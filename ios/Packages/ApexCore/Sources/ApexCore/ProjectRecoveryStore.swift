import Foundation

/// Outcome of loading the latest persisted recovery document from `ProjectRecoveryStore`.
public enum ProjectRecoveryLoadResult: Equatable, Sendable {
    case loaded(MappingDocument)
    case empty
    case corrupted(message: String)
}

/// Atomic, crash-safe local persistence for the active `MappingDocument`.
///
/// Writes compact JSON to a unique staging file inside `directoryURL`, flushes it via
/// `FileHandle.synchronize()`, promotes any existing valid primary file to `backupFileURL`,
/// and atomically swaps the staged file into `recoveryFileURL`.
public final class ProjectRecoveryStore: @unchecked Sendable {
    private static let recoveryFileName = "latest.mapping.json"
    private static let backupFileName = "latest.mapping.json.bak"
    private static let tempFilePrefix = ".tmp-"
    private static let tempFileSuffix = ".mapping.json"

    public static let shared: ProjectRecoveryStore = {
        let fileManager = FileManager.default
        let baseDirectory =
            fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let recoveryDirectory = baseDirectory
            .appendingPathComponent("ApexMapper", isDirectory: true)
            .appendingPathComponent("Recovery", isDirectory: true)
        return ProjectRecoveryStore(directoryURL: recoveryDirectory, fileManager: fileManager)
    }()

    public let directoryURL: URL
    public let recoveryFileURL: URL
    public let backupFileURL: URL

    private let fileManager: FileManager
    private let lock = NSLock()

    public init(directoryURL: URL, fileManager: FileManager = .default) {
        self.directoryURL = directoryURL
        self.recoveryFileURL = directoryURL.appendingPathComponent(Self.recoveryFileName, isDirectory: false)
        self.backupFileURL = directoryURL.appendingPathComponent(Self.backupFileName, isDirectory: false)
        self.fileManager = fileManager
    }

    /// Atomically persists `document` as compact JSON, rotating the previous valid snapshot to `backupFileURL`.
    public func save(_ document: MappingDocument) throws {
        lock.lock()
        defer { lock.unlock() }

        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let encoded = try PresetLoader.encode(document, prettyPrinted: false)
        let primaryTempURL = try writeStagingFile(data: encoded)
        defer {
            if fileManager.fileExists(atPath: primaryTempURL.path) {
                try? fileManager.removeItem(at: primaryTempURL)
            }
        }

        if fileManager.fileExists(atPath: recoveryFileURL.path),
           let existingData = try? Data(contentsOf: recoveryFileURL),
           (try? PresetLoader.decode(from: existingData)) != nil {
            let backupTempURL = try writeStagingFile(data: existingData)
            defer {
                if fileManager.fileExists(atPath: backupTempURL.path) {
                    try? fileManager.removeItem(at: backupTempURL)
                }
            }
            try atomicallyInstall(stagedURL: backupTempURL, to: backupFileURL)
        }

        try atomicallyInstall(stagedURL: primaryTempURL, to: recoveryFileURL)
    }

    /// Loads the latest valid `MappingDocument`, automatically falling back to `backupFileURL`
    /// if `recoveryFileURL` is missing or corrupted.
    public func loadLatest() -> ProjectRecoveryLoadResult {
        lock.lock()
        defer { lock.unlock() }

        let primaryExists = fileManager.fileExists(atPath: recoveryFileURL.path)
        let backupExists = fileManager.fileExists(atPath: backupFileURL.path)

        if !primaryExists && !backupExists {
            return .empty
        }

        var lastError: Error?

        if primaryExists {
            do {
                let data = try Data(contentsOf: recoveryFileURL)
                let document = try PresetLoader.decode(from: data)
                return .loaded(document)
            } catch {
                lastError = error
            }
        }

        if backupExists {
            do {
                let data = try Data(contentsOf: backupFileURL)
                let document = try PresetLoader.decode(from: data)
                return .loaded(document)
            } catch {
                lastError = error
            }
        }

        return .corrupted(message: lastError?.localizedDescription ?? "Recovery files could not be decoded.")
    }

    /// Removes `recoveryFileURL`, `backupFileURL`, and any leftover `.tmp-*.mapping.json` staging files.
    public func clear() throws {
        lock.lock()
        defer { lock.unlock() }

        guard fileManager.fileExists(atPath: directoryURL.path) else {
            return
        }

        if fileManager.fileExists(atPath: recoveryFileURL.path) {
            try fileManager.removeItem(at: recoveryFileURL)
        }

        if fileManager.fileExists(atPath: backupFileURL.path) {
            try fileManager.removeItem(at: backupFileURL)
        }

        let contents = try fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: []
        )
        for itemURL in contents {
            let name = itemURL.lastPathComponent
            if name.hasPrefix(Self.tempFilePrefix) && name.hasSuffix(Self.tempFileSuffix) {
                try fileManager.removeItem(at: itemURL)
            }
        }
    }

    private func writeStagingFile(data: Data) throws -> URL {
        let tempURL = directoryURL.appendingPathComponent(
            "\(Self.tempFilePrefix)\(UUID().uuidString)\(Self.tempFileSuffix)",
            isDirectory: false
        )
        do {
            try data.write(to: tempURL, options: [])
            if let handle = try? FileHandle(forUpdating: tempURL) {
                defer { try? handle.close() }
                try? handle.synchronize()
            }
            return tempURL
        } catch {
            try? fileManager.removeItem(at: tempURL)
            throw error
        }
    }

    private func atomicallyInstall(stagedURL: URL, to destinationURL: URL) throws {
        if fileManager.fileExists(atPath: destinationURL.path) {
            _ = try fileManager.replaceItemAt(
                destinationURL,
                withItemAt: stagedURL,
                backupItemName: nil,
                options: [.usingNewMetadataOnly]
            )
        } else {
            try fileManager.moveItem(at: stagedURL, to: destinationURL)
        }
    }
}
