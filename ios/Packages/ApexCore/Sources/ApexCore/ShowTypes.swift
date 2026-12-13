import Foundation

/// Tick-based show timeline timebase (600 ticks per second).
/// 600 divides cleanly by 24, 25, 30, 50, 60, and 100 fps/centiseconds without floating-point drift.
public enum ShowTime {
    public static let ticksPerSecond: Int64 = 600
    public static let defaultClipDurationTicks: Int64 = 1_800
    public static let minClipDurationTicks: Int64 = 60

    public static func seconds(for ticks: Int64) -> Double {
        Double(ticks) / Double(ticksPerSecond)
    }

    public static func ticks(for seconds: Double) -> Int64 {
        guard !seconds.isNaN else { return 0 }
        if seconds == .infinity { return Int64.max }
        if seconds == -.infinity { return Int64.min }

        let scaled = (seconds * Double(ticksPerSecond)).rounded()
        let maxSafe = Double(Int64.max).nextDown
        let minSafe = Double(Int64.min)
        if scaled >= maxSafe { return Int64.max }
        if scaled <= minSafe { return Int64.min }
        return Int64(scaled)
    }

    /// Formats ticks as `MM:SS.ff` (2-digit centiseconds), clamping negative values to `00:00.00`.
    public static func formatTimecode(ticks: Int64) -> String {
        let clamped = max(Int64(0), ticks)
        let totalSeconds = clamped / ticksPerSecond
        let remainderTicks = clamped % ticksPerSecond
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        let centiseconds = remainderTicks / 6
        return String(format: "%02lld:%02lld.%02lld", minutes, seconds, centiseconds)
    }
}

/// Curated scene color swatches for show timelines.
public enum ShowScenePalette {
    public static let defaultColorHex = "#8B5CF6"
    public static let swatchHexes: [String] = [
        "#8B5CF6",
        "#34D399",
        "#38BDF8",
        "#F59E0B",
        "#F43F5E",
        "#A78BFA",
        "#2DD4BF",
        "#FB7185"
    ]

    public static func colorHex(forIndex index: Int) -> String {
        guard !swatchHexes.isEmpty else { return defaultColorHex }
        let count = swatchHexes.count
        let normalized = ((index % count) + count) % count
        return swatchHexes[normalized]
    }
}

/// A named scene snapshot holding a full visual slot bank.
public struct ShowScene: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    public var name: String
    public var color: String
    public var slots: [VisualSlot]
    public var activeSlotIndex: Int
    public var extraFields: [String: JSONValue]

    public var clampedActiveSlotIndex: Int {
        guard !slots.isEmpty else { return 0 }
        return min(max(activeSlotIndex, 0), slots.count - 1)
    }

    public init(
        id: String = UUID().uuidString,
        name: String,
        color: String = ShowScenePalette.defaultColorHex,
        slots: [VisualSlot] = [],
        activeSlotIndex: Int = 0,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.slots = slots
        self.activeSlotIndex = activeSlotIndex
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "id", "name", "color", "slots", "activeSlotIndex"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.id = try container.decode(String.self, forKey: DynamicCodingKey("id"))
        self.name = try container.decode(String.self, forKey: DynamicCodingKey("name"))
        self.color = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("color")) ?? ShowScenePalette.defaultColorHex
        self.slots = try container.decodeIfPresent([VisualSlot].self, forKey: DynamicCodingKey("slots")) ?? []
        self.activeSlotIndex = try container.decodeIfPresent(Int.self, forKey: DynamicCodingKey("activeSlotIndex")) ?? 0
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(id, forKey: DynamicCodingKey("id"))
        try container.encode(name, forKey: DynamicCodingKey("name"))
        try container.encode(color, forKey: DynamicCodingKey("color"))
        try container.encode(slots, forKey: DynamicCodingKey("slots"))
        try container.encode(activeSlotIndex, forKey: DynamicCodingKey("activeSlotIndex"))
        try container.encodeUnknownFields(extraFields)
    }

    /// Returns a deep copy of this scene with fresh `UUID().uuidString` IDs on every duplicated `VisualSlot`.
    public func duplicated(
        newID: String = UUID().uuidString,
        name: String? = nil,
        color: String? = nil
    ) -> ShowScene {
        let clonedSlots = slots.map { slot -> VisualSlot in
            var copy = slot
            copy.slotID = UUID().uuidString
            return copy
        }
        return ShowScene(
            id: newID,
            name: name ?? "\(self.name) Copy",
            color: color ?? self.color,
            slots: clonedSlots,
            activeSlotIndex: clampedActiveSlotIndex,
            extraFields: extraFields
        )
    }
}

/// A single contiguous timeline clip referencing a `ShowScene`.
public struct ShowClip: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    public var sceneID: String
    public var sourceStartTicks: Int64
    public var durationTicks: Int64
    public var extraFields: [String: JSONValue]

    public init(
        id: String = UUID().uuidString,
        sceneID: String,
        sourceStartTicks: Int64 = 0,
        durationTicks: Int64 = ShowTime.defaultClipDurationTicks,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.id = id
        self.sceneID = sceneID
        self.sourceStartTicks = sourceStartTicks
        self.durationTicks = durationTicks
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "id", "sceneID", "sourceStartTicks", "durationTicks"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.id = try container.decode(String.self, forKey: DynamicCodingKey("id"))
        self.sceneID = try container.decode(String.self, forKey: DynamicCodingKey("sceneID"))
        self.sourceStartTicks = try container.decodeIfPresent(Int64.self, forKey: DynamicCodingKey("sourceStartTicks")) ?? 0
        self.durationTicks = try container.decode(Int64.self, forKey: DynamicCodingKey("durationTicks"))
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(id, forKey: DynamicCodingKey("id"))
        try container.encode(sceneID, forKey: DynamicCodingKey("sceneID"))
        try container.encode(sourceStartTicks, forKey: DynamicCodingKey("sourceStartTicks"))
        try container.encode(durationTicks, forKey: DynamicCodingKey("durationTicks"))
        try container.encodeUnknownFields(extraFields)
    }
}

/// Persisted show model nested inside `play.show`.
public struct ShowSection: Equatable, Hashable, Sendable, Codable {
    public static let currentSchemaVersion: Int = 1

    public var version: Int
    public var activeSceneID: String
    public var scenes: [ShowScene]
    public var clips: [ShowClip]
    public var extraFields: [String: JSONValue]

    public init(
        version: Int = ShowSection.currentSchemaVersion,
        activeSceneID: String,
        scenes: [ShowScene],
        clips: [ShowClip] = [],
        extraFields: [String: JSONValue] = [:]
    ) {
        self.version = version
        self.activeSceneID = activeSceneID
        self.scenes = scenes
        self.clips = clips
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "version", "activeSceneID", "scenes", "clips"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.version = try container.decodeIfPresent(Int.self, forKey: DynamicCodingKey("version")) ?? Self.currentSchemaVersion
        self.activeSceneID = try container.decode(String.self, forKey: DynamicCodingKey("activeSceneID"))
        self.scenes = try container.decodeIfPresent([ShowScene].self, forKey: DynamicCodingKey("scenes")) ?? []
        self.clips = try container.decodeIfPresent([ShowClip].self, forKey: DynamicCodingKey("clips")) ?? []
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(version, forKey: DynamicCodingKey("version"))
        try container.encode(activeSceneID, forKey: DynamicCodingKey("activeSceneID"))
        try container.encode(scenes, forKey: DynamicCodingKey("scenes"))
        try container.encode(clips, forKey: DynamicCodingKey("clips"))
        try container.encodeUnknownFields(extraFields)
    }

    public func scene(id: String) -> ShowScene? {
        scenes.first(where: { $0.id == id })
    }

    public var activeScene: ShowScene? {
        scene(id: activeSceneID)
    }
}

/// Derived contiguous timeline span `[startTicks, endTicks)` for a clip.
public struct ClipInterval: Equatable, Hashable, Sendable {
    public let index: Int
    public let clip: ShowClip
    public let startTicks: Int64
    public let endTicks: Int64

    public init(index: Int, clip: ShowClip, startTicks: Int64, endTicks: Int64) {
        self.index = index
        self.clip = clip
        self.startTicks = startTicks
        self.endTicks = endTicks
    }
}

/// Resolved playback state at a specific timeline tick.
public struct ResolvedTimelinePosition: Equatable, Hashable, Sendable {
    public let clipIndex: Int
    public let clip: ShowClip
    public let scene: ShowScene
    public let clipStartTicks: Int64
    public let clipEndTicks: Int64
    public let clipLocalTicks: Int64
    public let mediaSourceTicks: Int64
    public let isHoldingLastFrame: Bool

    public init(
        clipIndex: Int,
        clip: ShowClip,
        scene: ShowScene,
        clipStartTicks: Int64,
        clipEndTicks: Int64,
        clipLocalTicks: Int64,
        mediaSourceTicks: Int64,
        isHoldingLastFrame: Bool
    ) {
        self.clipIndex = clipIndex
        self.clip = clip
        self.scene = scene
        self.clipStartTicks = clipStartTicks
        self.clipEndTicks = clipEndTicks
        self.clipLocalTicks = clipLocalTicks
        self.mediaSourceTicks = mediaSourceTicks
        self.isHoldingLastFrame = isHoldingLastFrame
    }

    public var mediaSourceSeconds: Double {
        ShowTime.seconds(for: mediaSourceTicks)
    }

    public var remainingClipSeconds: Double {
        let remainingTicks = max(Int64(0), clip.durationTicks - clipLocalTicks)
        return ShowTime.seconds(for: remainingTicks)
    }
}

/// Structural integrity errors reported when decoding or validating a `ShowSection` or `MappingDocument`.
public enum ShowValidationError: Error, Equatable, LocalizedError, Sendable {
    case unsupportedSchemaVersion(Int)
    case emptyWarpID
    case duplicateWarpID(String)
    case noScenes
    case emptySceneID
    case duplicateSceneID(String)
    case emptySlotID(sceneID: String)
    case duplicateSlotID(sceneID: String, slotID: String)
    case missingActiveScene(String)
    case emptyClipID
    case duplicateClipID(String)
    case danglingClipSceneReference(clipID: String, sceneID: String)
    case nonPositiveClipDuration(clipID: String, durationTicks: Int64)
    case negativeSourceStart(clipID: String, sourceStartTicks: Int64)
    case clipTimeOverflow(clipID: String)
    case timelineDurationOverflow

    public var errorDescription: String? {
        switch self {
        case .unsupportedSchemaVersion(let version):
            return "Unsupported show schema version: \(version)."
        case .emptyWarpID:
            return "Mapping contains a warp with an empty ID."
        case .duplicateWarpID(let warpID):
            return "Mapping contains duplicate warp ID '\(warpID)'."
        case .noScenes:
            return "Show must contain at least one scene."
        case .emptySceneID:
            return "Show scene ID must not be empty."
        case .duplicateSceneID(let sceneID):
            return "Duplicate show scene ID: '\(sceneID)'."
        case .emptySlotID(let sceneID):
            return "Scene '\(sceneID)' contains a slot with an empty ID."
        case .duplicateSlotID(let sceneID, let slotID):
            return "Scene '\(sceneID)' contains duplicate slot ID '\(slotID)'."
        case .missingActiveScene(let activeSceneID):
            return "Active scene ID '\(activeSceneID)' does not match any scene in the show."
        case .emptyClipID:
            return "Show clip ID must not be empty."
        case .duplicateClipID(let clipID):
            return "Duplicate show clip ID: '\(clipID)'."
        case .danglingClipSceneReference(let clipID, let sceneID):
            return "Clip '\(clipID)' references missing scene '\(sceneID)'."
        case .nonPositiveClipDuration(let clipID, let durationTicks):
            return "Clip '\(clipID)' has non-positive duration (\(durationTicks) ticks)."
        case .negativeSourceStart(let clipID, let sourceStartTicks):
            return "Clip '\(clipID)' has negative source start (\(sourceStartTicks) ticks)."
        case .clipTimeOverflow(let clipID):
            return "Clip '\(clipID)' source start plus duration overflows 64-bit ticks."
        case .timelineDurationOverflow:
            return "Total timeline duration overflows 64-bit ticks."
        }
    }
}

/// Domain errors thrown by editing operations on scenes and timeline clips.
public enum ShowOperationError: Error, Equatable, LocalizedError, Sendable {
    case sceneNotFound(String)
    case cannotDeleteLastScene
    case sceneReferencedByTimeline(sceneID: String, clipCount: Int)
    case clipNotFound(String)
    case invalidClipDuration(Int64)
    case invalidSourceStart(Int64)
    case splitAtBoundary(ticks: Int64)
    case splitOutOfBounds(ticks: Int64)
    case invalidDestinationIndex(Int)
    case timelineOverflow
    case emptySceneName
    case emptyIdentifier(kind: String)
    case duplicateIdentifier(kind: String, id: String)

    public var errorDescription: String? {
        switch self {
        case .sceneNotFound(let sceneID):
            return "Scene '\(sceneID)' was not found."
        case .cannotDeleteLastScene:
            return "Cannot delete the last remaining scene."
        case .sceneReferencedByTimeline(let sceneID, let clipCount):
            let noun = clipCount == 1 ? "clip" : "clips"
            return "Scene '\(sceneID)' is still referenced by \(clipCount) timeline \(noun)."
        case .clipNotFound(let clipID):
            return "Clip '\(clipID)' was not found."
        case .invalidClipDuration(let durationTicks):
            return "Clip duration must be positive (got \(durationTicks) ticks)."
        case .invalidSourceStart(let sourceStartTicks):
            return "Clip source start must be non-negative (got \(sourceStartTicks) ticks)."
        case .splitAtBoundary(let ticks):
            return "Cannot split clip at boundary tick \(ticks)."
        case .splitOutOfBounds(let ticks):
            return "Cannot split clip at out-of-bounds tick \(ticks)."
        case .invalidDestinationIndex(let index):
            return "Destination index \(index) is out of bounds."
        case .timelineOverflow:
            return "Operation would overflow 64-bit timeline ticks."
        case .emptySceneName:
            return "Scene name must not be empty."
        case .emptyIdentifier(let kind):
            return "\(kind.capitalized) identifier must not be empty."
        case .duplicateIdentifier(let kind, let id):
            return "Duplicate \(kind) identifier '\(id)'."
        }
    }
}

/// Typed success payload returned when importing a `.mapping.json` document.
public struct MappingImportSuccess: Equatable, Sendable {
    public let document: MappingDocument
    public let migratedLegacyShow: Bool
    public let warpCount: Int
    public let sceneCount: Int
    public let clipCount: Int

    public init(
        document: MappingDocument,
        migratedLegacyShow: Bool,
        warpCount: Int,
        sceneCount: Int,
        clipCount: Int
    ) {
        self.document = document
        self.migratedLegacyShow = migratedLegacyShow
        self.warpCount = warpCount
        self.sceneCount = sceneCount
        self.clipCount = clipCount
    }
}

/// Typed failure reported when reading, decoding, or validating an imported `.mapping.json` document.
public enum MappingImportError: Error, Equatable, LocalizedError, Sendable {
    case unreadableFile(String)
    case invalidJSON(String)
    case validationFailed(ShowValidationError)

    public var errorDescription: String? {
        switch self {
        case .unreadableFile(let detail):
            return "Could not read mapping file: \(detail)"
        case .invalidJSON(let detail):
            return "Invalid mapping JSON: \(detail)"
        case .validationFailed(let validationError):
            return validationError.localizedDescription
        }
    }
}
