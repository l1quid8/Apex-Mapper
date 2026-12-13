import Foundation

/// A normalized 2D point in `[0, 1]` projector canvas coordinates.
/// Origin `(0, 0)` is top-left; `(1, 1)` is bottom-right.
public struct NormalizedPoint: Equatable, Hashable, Sendable, Codable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public func distance(to other: NormalizedPoint) -> Double {
        let dx = x - other.x
        let dy = y - other.y
        return (dx * dx + dy * dy).squareRoot()
    }
}

/// A normalized rectangle in `[0, 1]` coordinates matching `.mapping.json`'s `{x, y, w, h}` layout.
public struct NormalizedRect: Equatable, Hashable, Sendable, Codable {
    public var x: Double
    public var y: Double
    public var w: Double
    public var h: Double

    public init(x: Double, y: Double, w: Double, h: Double) {
        self.x = x
        self.y = y
        self.w = w
        self.h = h
    }

    public static let unit = NormalizedRect(x: 0, y: 0, w: 1, h: 1)

    public var minX: Double { x }
    public var maxX: Double { x + w }
    public var minY: Double { y }
    public var maxY: Double { y + h }
    public var midX: Double { x + w * 0.5 }
    public var midY: Double { y + h * 0.5 }
}

/// Shape kind stored on `mapping.warpViews[].kind`.
public enum WarpKind: Equatable, Hashable, Sendable, Codable {
    case quad
    case polygon
    case sphere
    case cube
    case text
    case image
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .quad: return "quad"
        case .polygon: return "polygon"
        case .sphere: return "sphere"
        case .cube: return "cube"
        case .text: return "text"
        case .image: return "image"
        case .unknown(let value): return value
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "quad": self = .quad
        case "polygon": self = .polygon
        case "sphere": self = .sphere
        case "cube": self = .cube
        case "text": self = .text
        case "image": self = .image
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        self.init(rawValue: raw)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// A single mapped output surface (`mapping.warpViews[]`).
/// Quads store 4 points clockwise: `[TL, TR, BR, BL]`.
public struct WarpView: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var warpID: String
    public var kind: WarpKind
    /// Clockwise corner points `[TL, TR, BR, BL]` for quads.
    public var points: [NormalizedPoint]
    public var cornerRadius: Double
    public var isSphere: Bool
    public var isVisible: Bool
    public var isSelected: Bool
    public var extraFields: [String: JSONValue]

    public var id: String { warpID }

    public init(
        warpID: String = UUID().uuidString,
        kind: WarpKind = .quad,
        points: [NormalizedPoint],
        cornerRadius: Double = 0,
        isSphere: Bool = false,
        isVisible: Bool = true,
        isSelected: Bool = false,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.warpID = warpID
        self.kind = kind
        self.points = points
        self.cornerRadius = cornerRadius
        self.isSphere = isSphere
        self.isVisible = isVisible
        self.isSelected = isSelected
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "warpID", "kind", "points", "cornerRadius", "isSphere", "isVisible", "isSelected"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.warpID = try container.decode(String.self, forKey: DynamicCodingKey("warpID"))
        self.kind = try container.decodeIfPresent(WarpKind.self, forKey: DynamicCodingKey("kind")) ?? .quad
        self.points = try container.decode([NormalizedPoint].self, forKey: DynamicCodingKey("points"))
        self.cornerRadius = try container.decodeIfPresent(Double.self, forKey: DynamicCodingKey("cornerRadius")) ?? 0
        self.isSphere = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("isSphere")) ?? false
        self.isVisible = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("isVisible")) ?? true
        self.isSelected = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("isSelected")) ?? false
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(warpID, forKey: DynamicCodingKey("warpID"))
        try container.encode(kind, forKey: DynamicCodingKey("kind"))
        try container.encode(points, forKey: DynamicCodingKey("points"))
        try container.encode(cornerRadius, forKey: DynamicCodingKey("cornerRadius"))
        try container.encode(isSphere, forKey: DynamicCodingKey("isSphere"))
        try container.encode(isVisible, forKey: DynamicCodingKey("isVisible"))
        try container.encode(isSelected, forKey: DynamicCodingKey("isSelected"))
        try container.encodeUnknownFields(extraFields)
    }

    /// Axis-aligned bounding box of this warp's points, if non-empty.
    public var boundingBox: NormalizedRect? {
        guard let first = points.first else { return nil }
        var minX = first.x
        var maxX = first.x
        var minY = first.y
        var maxY = first.y
        for p in points.dropFirst() {
            minX = min(minX, p.x)
            maxX = max(maxX, p.x)
            minY = min(minY, p.y)
            maxY = max(maxY, p.y)
        }
        return NormalizedRect(x: minX, y: minY, w: maxX - minX, h: maxY - minY)
    }

    /// Centroid of the shape's vertices.
    public var centroid: NormalizedPoint? {
        guard !points.isEmpty else { return nil }
        let count = Double(points.count)
        let sx = points.reduce(0.0) { $0 + $1.x }
        let sy = points.reduce(0.0) { $0 + $1.y }
        return NormalizedPoint(x: sx / count, y: sy / count)
    }
}

/// The mapping section containing canvas placement and mapped surfaces.
public struct MappingSection: Equatable, Hashable, Sendable, Codable {
    public var canvasRect: NormalizedRect
    public var warpViews: [WarpView]
    /// Projector output shape and calibration state. Defaults keep older `.mapping.json` files decoding unchanged.
    public var projection: ProjectionSettings
    public var extraFields: [String: JSONValue]

    public init(
        canvasRect: NormalizedRect = .unit,
        warpViews: [WarpView] = [],
        projection: ProjectionSettings = ProjectionSettings(),
        extraFields: [String: JSONValue] = [:]
    ) {
        self.canvasRect = canvasRect
        self.warpViews = warpViews
        self.projection = projection
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = ["canvasRect", "warpViews", "projection"]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.canvasRect = try container.decodeIfPresent(NormalizedRect.self, forKey: DynamicCodingKey("canvasRect")) ?? .unit
        self.warpViews = try container.decodeIfPresent([WarpView].self, forKey: DynamicCodingKey("warpViews")) ?? []
        self.projection = try container.decodeIfPresent(ProjectionSettings.self, forKey: DynamicCodingKey("projection")) ?? ProjectionSettings()
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(canvasRect, forKey: DynamicCodingKey("canvasRect"))
        try container.encode(warpViews, forKey: DynamicCodingKey("warpViews"))
        try container.encode(projection, forKey: DynamicCodingKey("projection"))
        try container.encodeUnknownFields(extraFields)
    }
}

/// Visual input kind (`play.slots[].input.kind`).
public enum VisualInputKind: Equatable, Hashable, Sendable, Codable {
    case shader
    case video
    case image
    case camera
    case sketch
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .shader: return "shader"
        case .video: return "video"
        case .image: return "image"
        case .camera: return "camera"
        case .sketch: return "sketch"
        case .unknown(let value): return value
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "shader": self = .shader
        case "video": self = .video
        case "image": self = .image
        case "camera": self = .camera
        case "sketch": self = .sketch
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        self.init(rawValue: raw)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// Visual source descriptor (`play.slots[].input`).
/// Preserves `name` verbatim (including literal quirks such as `...16x91` or `...16xs9`).
public struct VisualInput: Equatable, Hashable, Sendable, Codable {
    public var kind: VisualInputKind
    public var name: String
    public var ext: String?
    public var extraFields: [String: JSONValue]

    public init(
        kind: VisualInputKind,
        name: String,
        ext: String? = nil,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.kind = kind
        self.name = name
        self.ext = ext
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = ["kind", "name", "ext"]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.kind = try container.decode(VisualInputKind.self, forKey: DynamicCodingKey("kind"))
        self.name = try container.decode(String.self, forKey: DynamicCodingKey("name"))
        self.ext = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("ext"))
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(kind, forKey: DynamicCodingKey("kind"))
        try container.encode(name, forKey: DynamicCodingKey("name"))
        if let ext {
            try container.encode(ext, forKey: DynamicCodingKey("ext"))
        }
        try container.encodeUnknownFields(extraFields)
    }
}

/// Permissive post-FX entry in `play.slots[].fxStack`.
/// Accepts either a plain string wire name (e.g. `"kaleidoscope"`) or an object with `kind`/`type`/`name`/`id` and `params`.
public struct FXItem: Equatable, Hashable, Sendable, Codable {
    public var kind: String {
        didSet {
            if kind != oldValue { rawValue = nil }
        }
    }
    public var isEnabled: Bool {
        didSet {
            if isEnabled != oldValue { rawValue = nil }
        }
    }
    public var params: [String: Double] {
        didSet {
            if params != oldValue { rawValue = nil }
        }
    }
    public var rawValue: JSONValue?

    public init(
        kind: String,
        isEnabled: Bool = true,
        params: [String: Double] = [:],
        rawValue: JSONValue? = nil
    ) {
        self.kind = kind
        self.isEnabled = isEnabled
        self.params = params
        self.rawValue = rawValue
    }

    /// Normalized effect key (lowercased, stripping leading `fx_`, spaces, and underscores).
    public var normalizedKind: String {
        var value = kind.lowercased()
        if value.hasPrefix("fx_") {
            value.removeFirst(3)
        }
        return value.replacingOccurrences(of: "_", with: "").replacingOccurrences(of: " ", with: "")
    }

    public init(from decoder: Decoder) throws {
        let value = try JSONValue(from: decoder)
        self.rawValue = value
        switch value {
        case .string(let name):
            self.kind = name
            self.isEnabled = true
            self.params = [:]
        case .object(let dict):
            let resolvedKind =
                Self.extractString(dict["kind"]) ??
                Self.extractString(dict["type"]) ??
                Self.extractString(dict["name"]) ??
                Self.extractString(dict["id"]) ??
                "unknown"
            self.kind = resolvedKind
            if case .bool(let enabled) = dict["isEnabled"] {
                self.isEnabled = enabled
            } else if case .bool(let enabled) = dict["enabled"] {
                self.isEnabled = enabled
            } else {
                self.isEnabled = true
            }
            var parsedParams: [String: Double] = [:]
            if case .object(let paramDict) = dict["params"] {
                for (k, v) in paramDict {
                    if case .number(let n) = v {
                        parsedParams[k] = n
                    }
                }
            }
            self.params = parsedParams
        default:
            self.kind = "unknown"
            self.isEnabled = true
            self.params = [:]
        }
    }

    public func encode(to encoder: Encoder) throws {
        if let rawValue {
            try rawValue.encode(to: encoder)
            return
        }
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(kind, forKey: DynamicCodingKey("kind"))
        try container.encode(isEnabled, forKey: DynamicCodingKey("isEnabled"))
        if !params.isEmpty {
            try container.encode(params, forKey: DynamicCodingKey("params"))
        }
    }

    private static func extractString(_ value: JSONValue?) -> String? {
        if case .string(let s) = value { return s }
        return nil
    }
}

/// One visual slot targeting a subset of mapped quads (`play.slots[]`).
public struct VisualSlot: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var slotID: String
    public var name: String
    public var input: VisualInput
    public var cropRect: NormalizedRect
    public var opacity: Double
    public var selectedWarpIDs: [String]
    public var maskWarpIDs: [String]
    public var maskInverse: Bool
    public var fillViewEnabled: Bool
    public var borderGlowEnabled: Bool
    public var fxStack: [FXItem]
    /// Splits `fxStack` into pre-crop (`0..<fxCropSplitIndex`) and post-crop (`fxCropSplitIndex...`).
    public var fxCropSplitIndex: Int
    public var isVisible: Bool
    public var isBankActive: Bool
    public var videoCropUsesFittedCanvasCoordinates: Bool
    public var extraFields: [String: JSONValue]

    public var id: String { slotID }

    /// Legacy files use an empty array for "all". Explicitly clearing a slot must not
    /// make it project onto every shape. Preserve the distinction across round trips.
    public var usesAllShapes: Bool {
        selectedWarpIDs.isEmpty && extraFields["apexExplicitSelection"] != .bool(true)
    }

    public func assignedIDs(in warps: [WarpView]) -> Set<String> {
        usesAllShapes ? Set(warps.map(\.warpID)) : Set(selectedWarpIDs)
    }

    public mutating func assignShapes(_ ids: [String]) {
        selectedWarpIDs = ids
        extraFields["apexExplicitSelection"] = ids.isEmpty ? .bool(true) : nil
    }

    public mutating func removeAssignment(_ id: String) {
        if selectedWarpIDs.contains(id) { assignShapes(selectedWarpIDs.filter { $0 != id }) }
        maskWarpIDs.removeAll { $0 == id }
    }

    public var preCropFX: ArraySlice<FXItem> {
        let clamped = min(max(fxCropSplitIndex, 0), fxStack.count)
        return fxStack[..<clamped]
    }

    public var postCropFX: ArraySlice<FXItem> {
        let clamped = min(max(fxCropSplitIndex, 0), fxStack.count)
        return fxStack[clamped...]
    }

    public init(
        slotID: String = UUID().uuidString,
        name: String = "",
        input: VisualInput,
        cropRect: NormalizedRect = .unit,
        opacity: Double = 1.0,
        selectedWarpIDs: [String] = [],
        maskWarpIDs: [String] = [],
        maskInverse: Bool = false,
        fillViewEnabled: Bool = false,
        borderGlowEnabled: Bool = false,
        fxStack: [FXItem] = [],
        fxCropSplitIndex: Int = 0,
        isVisible: Bool = true,
        isBankActive: Bool = false,
        videoCropUsesFittedCanvasCoordinates: Bool = true,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.slotID = slotID
        self.name = name
        self.input = input
        self.cropRect = cropRect
        self.opacity = opacity
        self.selectedWarpIDs = selectedWarpIDs
        self.maskWarpIDs = maskWarpIDs
        self.maskInverse = maskInverse
        self.fillViewEnabled = fillViewEnabled
        self.borderGlowEnabled = borderGlowEnabled
        self.fxStack = fxStack
        self.fxCropSplitIndex = fxCropSplitIndex
        self.isVisible = isVisible
        self.isBankActive = isBankActive
        self.videoCropUsesFittedCanvasCoordinates = videoCropUsesFittedCanvasCoordinates
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "slotID", "name", "input", "cropRect", "opacity", "selectedWarpIDs",
        "maskWarpIDs", "maskInverse", "fillViewEnabled", "borderGlowEnabled",
        "fxStack", "fxCropSplitIndex", "isVisible", "isBankActive", "videoCropUsesFittedCanvasCoordinates"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.slotID = try container.decode(String.self, forKey: DynamicCodingKey("slotID"))
        self.name = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("name")) ?? ""
        self.input = try container.decode(VisualInput.self, forKey: DynamicCodingKey("input"))
        self.cropRect = try container.decodeIfPresent(NormalizedRect.self, forKey: DynamicCodingKey("cropRect")) ?? .unit
        self.opacity = try container.decodeIfPresent(Double.self, forKey: DynamicCodingKey("opacity")) ?? 1.0
        self.selectedWarpIDs = try container.decodeIfPresent([String].self, forKey: DynamicCodingKey("selectedWarpIDs")) ?? []
        self.maskWarpIDs = try container.decodeIfPresent([String].self, forKey: DynamicCodingKey("maskWarpIDs")) ?? []
        self.maskInverse = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("maskInverse")) ?? false
        self.fillViewEnabled = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("fillViewEnabled")) ?? false
        self.borderGlowEnabled = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("borderGlowEnabled")) ?? false
        self.fxStack = try container.decodeIfPresent([FXItem].self, forKey: DynamicCodingKey("fxStack")) ?? []
        self.fxCropSplitIndex = try container.decodeIfPresent(Int.self, forKey: DynamicCodingKey("fxCropSplitIndex")) ?? 0
        self.isVisible = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("isVisible")) ?? true
        self.isBankActive = try container.decodeIfPresent(Bool.self, forKey: DynamicCodingKey("isBankActive")) ?? false
        self.videoCropUsesFittedCanvasCoordinates = try container.decodeIfPresent(
            Bool.self,
            forKey: DynamicCodingKey("videoCropUsesFittedCanvasCoordinates")
        ) ?? true
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(slotID, forKey: DynamicCodingKey("slotID"))
        try container.encode(name, forKey: DynamicCodingKey("name"))
        try container.encode(input, forKey: DynamicCodingKey("input"))
        try container.encode(cropRect, forKey: DynamicCodingKey("cropRect"))
        try container.encode(opacity, forKey: DynamicCodingKey("opacity"))
        try container.encode(selectedWarpIDs, forKey: DynamicCodingKey("selectedWarpIDs"))
        try container.encode(maskWarpIDs, forKey: DynamicCodingKey("maskWarpIDs"))
        try container.encode(maskInverse, forKey: DynamicCodingKey("maskInverse"))
        try container.encode(fillViewEnabled, forKey: DynamicCodingKey("fillViewEnabled"))
        try container.encode(borderGlowEnabled, forKey: DynamicCodingKey("borderGlowEnabled"))
        try container.encode(fxStack, forKey: DynamicCodingKey("fxStack"))
        try container.encode(fxCropSplitIndex, forKey: DynamicCodingKey("fxCropSplitIndex"))
        try container.encode(isVisible, forKey: DynamicCodingKey("isVisible"))
        try container.encode(isBankActive, forKey: DynamicCodingKey("isBankActive"))
        try container.encode(videoCropUsesFittedCanvasCoordinates, forKey: DynamicCodingKey("videoCropUsesFittedCanvasCoordinates"))
        try container.encodeUnknownFields(extraFields)
    }
}

/// Playback section holding ordered visual slots (first slot draws back-most).
public struct PlaySection: Equatable, Hashable, Sendable, Codable {
    public var activeSlotIndex: Int
    public var slots: [VisualSlot]
    public var show: ShowSection?
    public var extraFields: [String: JSONValue]

    public init(
        activeSlotIndex: Int = 0,
        slots: [VisualSlot] = [],
        show: ShowSection? = nil,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.activeSlotIndex = activeSlotIndex
        self.slots = slots
        self.show = show
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = ["activeSlotIndex", "slots", "show"]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.activeSlotIndex = try container.decodeIfPresent(Int.self, forKey: DynamicCodingKey("activeSlotIndex")) ?? 0
        self.slots = try container.decodeIfPresent([VisualSlot].self, forKey: DynamicCodingKey("slots")) ?? []
        self.show = try container.decodeIfPresent(ShowSection.self, forKey: DynamicCodingKey("show"))
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(activeSlotIndex, forKey: DynamicCodingKey("activeSlotIndex"))
        try container.encode(slots, forKey: DynamicCodingKey("slots"))
        if let show {
            try container.encode(show, forKey: DynamicCodingKey("show"))
        }
        try container.encodeUnknownFields(extraFields)
    }
}

/// Top-level Apex Mapper / `.mapping.json` compatible project document.
public struct MappingDocument: Equatable, Hashable, Sendable, Codable {
    public var name: String
    public var createdAt: String
    public var updatedAt: String
    public var lastMode: String
    public var mapping: MappingSection
    public var play: PlaySection
    public var extraFields: [String: JSONValue]

    public init(
        name: String,
        createdAt: String = ISO8601DateFormatter().string(from: Date()),
        updatedAt: String = ISO8601DateFormatter().string(from: Date()),
        lastMode: String = "mapping",
        mapping: MappingSection,
        play: PlaySection,
        extraFields: [String: JSONValue] = [:]
    ) {
        self.name = name
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastMode = lastMode
        self.mapping = mapping
        self.play = play
        self.extraFields = extraFields
    }

    private static let knownKeys: Set<String> = [
        "name", "createdAt", "updatedAt", "lastMode", "mapping", "play"
    ]

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        self.name = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("name")) ?? "Untitled"
        self.createdAt = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("createdAt")) ?? ""
        self.updatedAt = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("updatedAt")) ?? ""
        self.lastMode = try container.decodeIfPresent(String.self, forKey: DynamicCodingKey("lastMode")) ?? "mapping"
        self.mapping = try container.decode(MappingSection.self, forKey: DynamicCodingKey("mapping"))
        self.play = try container.decode(PlaySection.self, forKey: DynamicCodingKey("play"))
        self.extraFields = try container.decodeUnknownFields(excluding: Self.knownKeys)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        try container.encode(name, forKey: DynamicCodingKey("name"))
        try container.encode(createdAt, forKey: DynamicCodingKey("createdAt"))
        try container.encode(updatedAt, forKey: DynamicCodingKey("updatedAt"))
        try container.encode(lastMode, forKey: DynamicCodingKey("lastMode"))
        try container.encode(mapping, forKey: DynamicCodingKey("mapping"))
        try container.encode(play, forKey: DynamicCodingKey("play"))
        try container.encodeUnknownFields(extraFields)
    }

    /// Look up a warp surface by ID.
    public func warpView(id: String) -> WarpView? {
        mapping.warpViews.first(where: { $0.warpID == id })
    }
}
