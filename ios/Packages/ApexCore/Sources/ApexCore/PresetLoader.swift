import Foundation

/// Loads, saves, and provides built-in starter `MappingDocument` presets.
public enum PresetLoader {
    public enum BuiltInPreset: String, CaseIterable, Identifiable, Sendable {
        case starterCube = "Starter Cube"
        case dualPanels = "Dual Panels"
        case calibrationQuad = "Calibration Quad"

        public var id: String { rawValue }
    }

    public static func decode(from data: Data) throws -> MappingDocument {
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(MappingDocument.self, from: data)
        try ShowTimelineEngine.validate(document: decoded)
        return decoded
    }

    /// Decodes a document, validates any embedded show section, and migrates legacy files
    /// (without `play.show`) into a synchronized single-scene show ready for editing.
    public static func decodeForEditing(from data: Data) throws -> MappingDocument {
        let decoded = try decode(from: data)
        return ShowTimelineEngine.migratingLegacyShowIfNeeded(in: decoded)
    }

    /// Decodes, validates, and migrates a `.mapping.json` payload into a typed import outcome.
    public static func importDocument(from data: Data) -> Result<MappingImportSuccess, MappingImportError> {
        let decoded: MappingDocument
        do {
            decoded = try JSONDecoder().decode(MappingDocument.self, from: data)
        } catch {
            return .failure(.invalidJSON(error.localizedDescription))
        }

        do {
            try ShowTimelineEngine.validate(document: decoded)
        } catch let validationError as ShowValidationError {
            return .failure(.validationFailed(validationError))
        } catch {
            return .failure(.invalidJSON(error.localizedDescription))
        }

        let wasLegacy = (decoded.play.show == nil)
        let migrated = ShowTimelineEngine.migratingLegacyShowIfNeeded(in: decoded)
        return .success(
            MappingImportSuccess(
                document: migrated,
                migratedLegacyShow: wasLegacy,
                warpCount: migrated.mapping.warpViews.count,
                sceneCount: migrated.play.show?.scenes.count ?? 1,
                clipCount: migrated.play.show?.clips.count ?? 0
            )
        )
    }

    public static func encode(_ document: MappingDocument, prettyPrinted: Bool = true) throws -> Data {
        var documentToEncode = document
        if documentToEncode.play.show != nil {
            ShowTimelineEngine.synchronizeActiveBankFromShow(&documentToEncode.play)
        }
        let encoder = JSONEncoder()
        if prettyPrinted {
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        } else {
            encoder.outputFormatting = [.sortedKeys]
        }
        return try encoder.encode(documentToEncode)
    }

    /// Three rhombi with equal projected edge lengths, sharing exact seam vertices.
    public static func isometricCube(in canvas: NormalizedRect, aspect: Double, height: Double)
        -> (top: [NormalizedPoint], left: [NormalizedPoint], right: [NormalizedPoint]) {
        let halfWidth = 3.0.squareRoot() / 2
        let edge = min(height / 2, canvas.h / 2, canvas.w * aspect / (2 * halfWidth))
        let dx = edge * halfWidth / aspect
        let x = canvas.midX, y = canvas.midY
        let top = NormalizedPoint(x: x, y: y - edge)
        let center = NormalizedPoint(x: x, y: y)
        let bottom = NormalizedPoint(x: x, y: y + edge)
        let tl = NormalizedPoint(x: x - dx, y: y - edge / 2)
        let tr = NormalizedPoint(x: x + dx, y: y - edge / 2)
        let bl = NormalizedPoint(x: x - dx, y: y + edge / 2)
        let br = NormalizedPoint(x: x + dx, y: y + edge / 2)
        return ([top, tr, center, tl], [tl, center, bottom, bl], [center, tr, br, bottom])
    }

    /// Clean-room starter documents built directly in ApexCore.
    public static func makeBuiltIn(_ preset: BuiltInPreset) -> MappingDocument {
        let timestamp = "2026-12-12T00:00:00Z"
        switch preset {
        case .starterCube:
            let topID = "11111111-1111-4111-8111-111111111101"
            let leftID = "11111111-1111-4111-8111-111111111102"
            let rightID = "11111111-1111-4111-8111-111111111103"

            let faces = isometricCube(in: .unit, aspect: 16.0 / 9.0, height: 0.62)
            let top = WarpView(warpID: topID, kind: .quad, points: faces.top, isSelected: true)
            let left = WarpView(warpID: leftID, kind: .quad, points: faces.left)
            let right = WarpView(warpID: rightID, kind: .quad, points: faces.right)

            let slot = VisualSlot(
                slotID: "22222222-2222-4222-8222-222222222201",
                name: "Prism Surface",
                input: VisualInput(kind: .shader, name: "discoTexture"),
                cropRect: .unit,
                opacity: 1.0,
                selectedWarpIDs: [topID, leftID, rightID],
                borderGlowEnabled: true
            )

            return MappingDocument(
                name: preset.rawValue,
                createdAt: timestamp,
                updatedAt: timestamp,
                lastMode: "mapping",
                mapping: MappingSection(canvasRect: .unit, warpViews: [top, left, right]),
                play: PlaySection(activeSlotIndex: 0, slots: [slot])
            )

        case .dualPanels:
            let leftID = "11111111-1111-4111-8111-111111111201"
            let rightID = "11111111-1111-4111-8111-111111111202"

            let left = WarpView(
                warpID: leftID,
                kind: .quad,
                points: [
                    NormalizedPoint(x: 0.10, y: 0.22),
                    NormalizedPoint(x: 0.47, y: 0.28),
                    NormalizedPoint(x: 0.47, y: 0.76),
                    NormalizedPoint(x: 0.10, y: 0.82)
                ],
                isSelected: true
            )
            let right = WarpView(
                warpID: rightID,
                kind: .quad,
                points: [
                    NormalizedPoint(x: 0.53, y: 0.28),
                    NormalizedPoint(x: 0.90, y: 0.22),
                    NormalizedPoint(x: 0.90, y: 0.82),
                    NormalizedPoint(x: 0.53, y: 0.76)
                ]
            )

            let slotA = VisualSlot(
                slotID: "22222222-2222-4222-8222-222222222301",
                name: "Left Flow",
                input: VisualInput(kind: .shader, name: "flowGradient"),
                selectedWarpIDs: [leftID],
                borderGlowEnabled: true
            )
            let slotB = VisualSlot(
                slotID: "22222222-2222-4222-8222-222222222302",
                name: "Right Prism",
                input: VisualInput(kind: .shader, name: "discoTexture"),
                selectedWarpIDs: [rightID],
                borderGlowEnabled: true
            )

            return MappingDocument(
                name: preset.rawValue,
                createdAt: timestamp,
                updatedAt: timestamp,
                lastMode: "mapping",
                mapping: MappingSection(canvasRect: .unit, warpViews: [left, right]),
                play: PlaySection(activeSlotIndex: 0, slots: [slotA, slotB])
            )

        case .calibrationQuad:
            let quadID = "11111111-1111-4111-8111-111111111301"
            let quad = WarpView(
                warpID: quadID,
                kind: .quad,
                points: [
                    NormalizedPoint(x: 0.15, y: 0.15),
                    NormalizedPoint(x: 0.85, y: 0.15),
                    NormalizedPoint(x: 0.85, y: 0.85),
                    NormalizedPoint(x: 0.15, y: 0.85)
                ],
                isSelected: true
            )
            let slot = VisualSlot(
                slotID: "22222222-2222-4222-8222-222222222401",
                name: "Calibration Grid",
                input: VisualInput(kind: .shader, name: "calibrationGrid"),
                selectedWarpIDs: [quadID],
                borderGlowEnabled: true
            )
            return MappingDocument(
                name: preset.rawValue,
                createdAt: timestamp,
                updatedAt: timestamp,
                lastMode: "mapping",
                mapping: MappingSection(canvasRect: .unit, warpViews: [quad]),
                play: PlaySection(activeSlotIndex: 0, slots: [slot])
            )
        }
    }
}
