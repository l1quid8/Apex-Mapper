import XCTest
@testable import ApexCore

final class ProjectRecoveryStoreTests: XCTestCase {
    private var tempDirectoryURL: URL!
    private var store: ProjectRecoveryStore!

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ApexRecoveryTests-\(UUID().uuidString)", isDirectory: true)
        store = ProjectRecoveryStore(directoryURL: tempDirectoryURL)
    }

    override func tearDownWithError() throws {
        if let tempDirectoryURL, FileManager.default.fileExists(atPath: tempDirectoryURL.path) {
            try? FileManager.default.removeItem(at: tempDirectoryURL)
        }
        store = nil
        tempDirectoryURL = nil
        try super.tearDownWithError()
    }

    func testEmptyDirectoryReturnsEmpty() throws {
        // Directory does not exist yet
        XCTAssertEqual(store.loadLatest(), .empty)

        // Existing empty directory
        try FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        XCTAssertEqual(store.loadLatest(), .empty)
    }

    func testSharedStorePathConfiguration() {
        let shared = ProjectRecoveryStore.shared
        XCTAssertEqual(shared.recoveryFileURL.lastPathComponent, "latest.mapping.json")
        XCTAssertEqual(shared.backupFileURL.lastPathComponent, "latest.mapping.json.bak")
        XCTAssertEqual(shared.directoryURL.lastPathComponent, "Recovery")
        XCTAssertEqual(shared.directoryURL.deletingLastPathComponent().lastPathComponent, "ApexMapper")
    }

    func testSaveAndReloadRoundTripsDocumentWithExtraFieldsAndPresets() throws {
        var document = PresetLoader.makeBuiltIn(.starterCube)
        document.name = "Carbon Studio Recovery"
        document.extraFields["studioSession"] = .object([
            "revision": .number(7),
            "autosave": .bool(true),
            "tags": .array([.string("stage-a"), .string("live")])
        ])
        document.mapping.extraFields["gridSubdivisions"] = .number(16)
        document.mapping.warpViews[0].extraFields["bezierHandle"] = .array([.number(0.25), .number(0.75)])
        document.play.slots[0].extraFields["cueIndex"] = .number(3)

        try store.save(document)

        XCTAssertTrue(FileManager.default.fileExists(atPath: store.recoveryFileURL.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.backupFileURL.path))

        // Verify compact JSON (no pretty-printed newlines)
        let rawData = try Data(contentsOf: store.recoveryFileURL)
        let rawString = try XCTUnwrap(String(data: rawData, encoding: .utf8))
        XCTAssertFalse(rawString.contains("\n"))

        XCTAssertEqual(store.loadLatest(), .loaded(document))

        // Round-trip every built-in preset
        for preset in PresetLoader.BuiltInPreset.allCases {
            let presetDoc = PresetLoader.makeBuiltIn(preset)
            try store.save(presetDoc)
            XCTAssertEqual(store.loadLatest(), .loaded(presetDoc))
        }
    }

    func testSecondSaveRotatesPreviousValidDocumentToBackup() throws {
        let firstDoc = PresetLoader.makeBuiltIn(.starterCube)
        let secondDoc = PresetLoader.makeBuiltIn(.dualPanels)
        let thirdDoc = PresetLoader.makeBuiltIn(.calibrationQuad)

        try store.save(firstDoc)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.backupFileURL.path))

        try store.save(secondDoc)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.backupFileURL.path))

        let backupDataAfterSecond = try Data(contentsOf: store.backupFileURL)
        let backupDocAfterSecond = try PresetLoader.decode(from: backupDataAfterSecond)
        XCTAssertEqual(backupDocAfterSecond, firstDoc)
        XCTAssertEqual(store.loadLatest(), .loaded(secondDoc))

        try store.save(thirdDoc)
        let backupDataAfterThird = try Data(contentsOf: store.backupFileURL)
        let backupDocAfterThird = try PresetLoader.decode(from: backupDataAfterThird)
        XCTAssertEqual(backupDocAfterThird, secondDoc)
        XCTAssertEqual(store.loadLatest(), .loaded(thirdDoc))
    }

    func testCorruptedPrimaryRecoversFromBackup() throws {
        let lastKnownGood = PresetLoader.makeBuiltIn(.starterCube)
        let newerDoc = PresetLoader.makeBuiltIn(.dualPanels)

        try store.save(lastKnownGood)
        try store.save(newerDoc)

        // Simulate an interrupted/truncated primary write
        let truncatedJSON = Data(#"{"name":"Broken"#.utf8)
        try truncatedJSON.write(to: store.recoveryFileURL, options: [])

        // Should automatically recover the last known good document from backupFileURL
        XCTAssertEqual(store.loadLatest(), .loaded(lastKnownGood))

        // Missing primary file with intact backup also recovers cleanly
        try FileManager.default.removeItem(at: store.recoveryFileURL)
        XCTAssertEqual(store.loadLatest(), .loaded(lastKnownGood))
    }

    func testSavingOverCorruptedPrimaryPreservesValidBackup() throws {
        let goodBackup = PresetLoader.makeBuiltIn(.starterCube)
        let secondDoc = PresetLoader.makeBuiltIn(.dualPanels)
        let replacementDoc = PresetLoader.makeBuiltIn(.calibrationQuad)

        try store.save(goodBackup)
        try store.save(secondDoc)

        // Corrupt the primary file
        try Data(#"{"name":"Broken"#.utf8).write(to: store.recoveryFileURL, options: [])

        // Saving a new document should not overwrite the valid backup with the corrupt primary
        try store.save(replacementDoc)
        XCTAssertEqual(store.loadLatest(), .loaded(replacementDoc))

        let backupData = try Data(contentsOf: store.backupFileURL)
        let decodedBackup = try PresetLoader.decode(from: backupData)
        XCTAssertEqual(decodedBackup, goodBackup)
    }

    func testCorruptedPrimaryAndBackupReturnsCorruptedResult() throws {
        try FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)

        // Only primary exists and is corrupted
        try Data(#"{"name":"Broken"#.utf8).write(to: store.recoveryFileURL, options: [])
        switch store.loadLatest() {
        case .corrupted(let message):
            XCTAssertFalse(message.isEmpty)
        default:
            XCTFail("Expected .corrupted when only primary exists and is invalid JSON")
        }

        // Both primary and backup exist and are corrupted
        try Data("not-json-at-all".utf8).write(to: store.backupFileURL, options: [])
        switch store.loadLatest() {
        case .corrupted(let message):
            XCTAssertFalse(message.isEmpty)
        default:
            XCTFail("Expected .corrupted when both primary and backup are invalid JSON")
        }
    }

    func testLeftoverStagingFilesDoNotInterfereAndClearRemovesAllArtifacts() throws {
        let docV1 = PresetLoader.makeBuiltIn(.starterCube)
        let docV2 = PresetLoader.makeBuiltIn(.dualPanels)
        try store.save(docV1)
        try store.save(docV2)

        // Simulate leftover aborted staging files
        let strayTemp1 = tempDirectoryURL.appendingPathComponent(".tmp-\(UUID().uuidString).mapping.json")
        let strayTemp2 = tempDirectoryURL.appendingPathComponent(".tmp-\(UUID().uuidString).mapping.json")
        try Data(#"{"partial":true"#.utf8).write(to: strayTemp1, options: [])
        try Data(#"{"partial":false"#.utf8).write(to: strayTemp2, options: [])

        // Stray staging files must not interfere with loading
        XCTAssertEqual(store.loadLatest(), .loaded(docV2))

        // Clear removes primary, backup, and all leftover staging files
        try store.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.recoveryFileURL.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.backupFileURL.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: strayTemp1.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: strayTemp2.path))
        XCTAssertEqual(store.loadLatest(), .empty)

        // Calling clear again on an already-empty store succeeds cleanly
        try store.clear()
    }

    func testConcurrentSavesRemainValidAndDecodable() async throws {
        let baseDoc = PresetLoader.makeBuiltIn(.starterCube)
        let store = self.store!
        let iterations = 40

        var expectedNames = Set<String>()
        for i in 0..<iterations {
            expectedNames.insert("Concurrent-\(i)")
        }

        try await withThrowingTaskGroup(of: Void.self) { group in
            for i in 0..<iterations {
                var doc = baseDoc
                doc.name = "Concurrent-\(i)"
                doc.updatedAt = "2026-12-13T00:00:\(String(format: "%02d", i % 60))Z"
                group.addTask {
                    try store.save(doc)
                    let loaded = store.loadLatest()
                    switch loaded {
                    case .loaded(let recovered):
                        XCTAssertTrue(recovered.name.hasPrefix("Concurrent-"))
                    case .empty, .corrupted:
                        XCTFail("Concurrent load returned invalid state: \(loaded)")
                    }
                }
            }
            try await group.waitForAll()
        }

        // Final state must be a completely valid document from the concurrent batch
        switch store.loadLatest() {
        case .loaded(let finalDoc):
            XCTAssertTrue(expectedNames.contains(finalDoc.name))
        default:
            XCTFail("Expected valid loaded document after concurrent saves")
        }

        // Backup must also be valid and decodable
        let backupData = try Data(contentsOf: store.backupFileURL)
        let backupDoc = try PresetLoader.decode(from: backupData)
        XCTAssertTrue(expectedNames.contains(backupDoc.name))

        // No leftover staging temp files should remain
        let contents = try FileManager.default.contentsOfDirectory(
            at: tempDirectoryURL,
            includingPropertiesForKeys: nil,
            options: []
        )
        let leftoverTemps = contents.filter {
            $0.lastPathComponent.hasPrefix(".tmp-") && $0.lastPathComponent.hasSuffix(".mapping.json")
        }
        XCTAssertTrue(leftoverTemps.isEmpty, "Unexpected leftover staging files: \(leftoverTemps)")
    }
}
