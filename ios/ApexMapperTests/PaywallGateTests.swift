import XCTest
import ApexCore
import ApexMedia
@testable import ApexMapper

/// Every path that adds shapes asks the shape gate first. Rules: `docs/paywall.md` rules 1 and 2.
@MainActor
final class PaywallGateTests: XCTestCase {
    /// A free store whose project holds `shapes` shapes.
    private func store(shapes: Int, entitlement: Entitlement = .free) -> ProjectStore {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        let store = ProjectStore(document: Self.document(shapes: shapes),
                                 mediaStore: MediaAssetStore(mediaDirectory: root.appendingPathComponent("Media")),
                                 recoveryStore: ProjectRecoveryStore(directoryURL: root))
        store.entitlement = entitlement
        XCTAssertEqual(store.document.mapping.warpViews.count, shapes)
        XCTAssertNil(store.paywallReason)
        return store
    }

    private static func document(shapes: Int) -> MappingDocument {
        var doc = PresetLoader.makeBuiltIn(.starterCube)
        while doc.mapping.warpViews.count > shapes, let last = doc.mapping.warpViews.last {
            ShowTimelineEngine.removeWarpReferences(warpID: last.warpID, in: &doc)
            doc.mapping.warpViews.removeAll { $0.warpID == last.warpID }
        }
        while doc.mapping.warpViews.count < shapes {
            let inset = 0.1 + Double(doc.mapping.warpViews.count) * 0.02
            doc.mapping.warpViews.append(WarpView(kind: .quad, points: [
                .init(x: inset, y: inset), .init(x: inset + 0.2, y: inset),
                .init(x: inset + 0.2, y: inset + 0.2), .init(x: inset, y: inset + 0.2)
            ]))
        }
        return doc
    }

    private func count(_ store: ProjectStore) -> Int { store.document.mapping.warpViews.count }

    func testAddQuadAtCapIsBlocked() {
        let store = store(shapes: FreeTier.shapeCap)
        let before = store.document
        store.addQuad()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertEqual(store.paywallReason, .shapeCap)
        XCTAssertFalse(store.canUndo)
        XCTAssertEqual(store.document, before)
    }

    func testPendingIsTreatedAsFree() {
        let store = store(shapes: FreeTier.shapeCap, entitlement: .pending)
        store.addQuad()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertEqual(store.paywallReason, .shapeCap)
    }

    func testDuplicateAtCapIsBlocked() throws {
        let store = store(shapes: FreeTier.shapeCap)
        let id = try XCTUnwrap(store.document.mapping.warpViews.first?.warpID)
        store.duplicateWarp(id: id)
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertEqual(store.paywallReason, .shapeCap)
        XCTAssertFalse(store.canUndo)

        store.paywallReason = nil
        store.selectWarp(id)
        store.duplicateSelectedQuad()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertEqual(store.paywallReason, .shapeCap)
    }

    func testStudioTemplatesRespectCap() {
        for template in ProjectStore.StudioShapeTemplate.allCases {
            let store = store(shapes: 2)
            let created = store.addStudioShape(template)
            if 2 + template.shapeCount > FreeTier.shapeCap {
                XCTAssertTrue(created.isEmpty, template.rawValue)
                XCTAssertEqual(count(store), 2, template.rawValue)
                XCTAssertEqual(store.paywallReason, .shapeCap, template.rawValue)
                XCTAssertFalse(store.canUndo, template.rawValue)
            } else {
                XCTAssertEqual(created.count, template.shapeCount, template.rawValue)
                XCTAssertEqual(count(store), 2 + template.shapeCount, template.rawValue)
                XCTAssertNil(store.paywallReason, template.rawValue)
            }
        }
        XCTAssertEqual(ProjectStore.StudioShapeTemplate.cube.shapeCount, 3)
        XCTAssertEqual(ProjectStore.StudioShapeTemplate.box.shapeCount, 3)
    }

    func testShapeCountMatchesWhatEachTemplateAdds() {
        for template in ProjectStore.StudioShapeTemplate.allCases {
            let store = store(shapes: 1, entitlement: .unlocked)
            XCTAssertEqual(store.addStudioShape(template).count, template.shapeCount, template.rawValue)
        }
    }

    func testAddWithinCapIsAllowed() {
        let store = store(shapes: FreeTier.shapeCap - 1)
        store.addQuad()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertNil(store.paywallReason)
    }

    func testUnlockedIgnoresCap() throws {
        let store = store(shapes: 10, entitlement: .unlocked)
        store.addQuad()
        XCTAssertEqual(count(store), 11)
        store.duplicateWarp(id: try XCTUnwrap(store.document.mapping.warpViews.first?.warpID))
        XCTAssertEqual(count(store), 12)
        XCTAssertEqual(store.addStudioShape(.box).count, 3)
        XCTAssertEqual(count(store), 15)
        XCTAssertNil(store.paywallReason)
    }

    func testPresetLoadIsAllowed() {
        for preset in PresetLoader.BuiltInPreset.allCases {
            // A bigger preset would need a gate in loadBuiltInPreset.
            XCTAssertLessThanOrEqual(PresetLoader.makeBuiltIn(preset).mapping.warpViews.count,
                                     FreeTier.shapeCap, preset.rawValue)
            let store = store(shapes: FreeTier.shapeCap)
            store.loadBuiltInPreset(preset)
            XCTAssertEqual(count(store), PresetLoader.makeBuiltIn(preset).mapping.warpViews.count)
            XCTAssertNil(store.paywallReason, preset.rawValue)
        }
    }

    func testImportOverCapProjectOpensWithNotice() throws {
        let store = store(shapes: 2)
        let data = try PresetLoader.encode(Self.document(shapes: 7))
        guard case .success = store.importMappingDocument(from: data) else {
            return XCTFail("import failed")
        }
        XCTAssertEqual(count(store), 7)
        XCTAssertEqual(store.paywallReason, .overCapProject)
        XCTAssertTrue(store.isProjectOverCap)
    }

    func testImportWithinCapHasNoNotice() throws {
        let store = store(shapes: 2)
        let data = try PresetLoader.encode(Self.document(shapes: FreeTier.shapeCap))
        guard case .success = store.importMappingDocument(from: data) else {
            return XCTFail("import failed")
        }
        XCTAssertNil(store.paywallReason)
    }

    func testImportOverCapWhenUnlockedHasNoNotice() throws {
        let store = store(shapes: 2, entitlement: .unlocked)
        let data = try PresetLoader.encode(Self.document(shapes: 7))
        guard case .success = store.importMappingDocument(from: data) else {
            return XCTFail("import failed")
        }
        XCTAssertEqual(count(store), 7)
        XCTAssertNil(store.paywallReason)
        XCTAssertFalse(store.isProjectOverCap)
    }

    func testOverCapProjectCannotGrow() throws {
        let store = store(shapes: 7)
        store.addQuad()
        store.duplicateWarp(id: try XCTUnwrap(store.document.mapping.warpViews.first?.warpID))
        XCTAssertTrue(store.addStudioShape(.square).isEmpty)
        XCTAssertEqual(count(store), 7)
        XCTAssertEqual(store.paywallReason, .shapeCap)
    }

    func testUndoRedoAreNotGated() throws {
        let store = store(shapes: FreeTier.shapeCap)
        store.deleteWarp(id: try XCTUnwrap(store.document.mapping.warpViews.last?.warpID))
        XCTAssertEqual(count(store), FreeTier.shapeCap - 1)
        store.undo()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        store.redo()
        store.undo()
        XCTAssertEqual(count(store), FreeTier.shapeCap)
        XCTAssertNil(store.paywallReason)
    }
}
