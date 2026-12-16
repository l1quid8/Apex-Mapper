import Foundation

// MARK: - Per-slot Adjust & Fit Parameters

/// How the Fit tab constrains crop/scale gestures.
public enum SlotFitMode: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case crop = "Crop"
    case aspect = "Aspect"
    case uniform = "Uniform"

    public var id: String { rawValue }
}

/// Named parameter snapshot saved in a slot's Adjust preset bar.
public struct SlotAdjustPreset: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    public var name: String
    public var opacity: Double
    public var speed: Double
    public var density: Double
    public var glow: Double
    public var hue: Double
    public var saturation: Double
    public var brightness: Double

    public init(
        id: String = UUID().uuidString,
        name: String,
        opacity: Double = 1.0,
        speed: Double = 0.5,
        density: Double = 0.5,
        glow: Double = 0.2,
        hue: Double = 0.0,
        saturation: Double = 0.85,
        brightness: Double = 0.85
    ) {
        self.id = id
        self.name = name
        self.opacity = opacity
        self.speed = speed
        self.density = density
        self.glow = glow
        self.hue = hue
        self.saturation = saturation
        self.brightness = brightness
    }

    public static let builtInPresets: [SlotAdjustPreset] = [
        SlotAdjustPreset(id: "preset-a", name: "Preset A", opacity: 1.0, speed: 0.35, density: 0.45, glow: 0.15, hue: 0.0, saturation: 0.9, brightness: 0.9),
        SlotAdjustPreset(id: "preset-b", name: "Preset B", opacity: 1.0, speed: 0.72, density: 0.72, glow: 0.65, hue: 0.38, saturation: 1.0, brightness: 1.0),
        SlotAdjustPreset(id: "preset-c", name: "Preset C", opacity: 0.92, speed: -0.45, density: 0.28, glow: 0.45, hue: 0.74, saturation: 0.78, brightness: 0.82)
    ]
}

/// Clean-room shader/visual adjustment parameters persisted inside `VisualSlot.extraFields`.
/// All normalized values are finite and safe to evaluate directly in Metal shaders.
public struct SlotAdjustParams: Equatable, Hashable, Sendable {
    /// Signed playback speed multiplier in `[-1.0, 1.0]` where `0.5` is normal forward (`+1.0x`), `0` pauses, negative reverses.
    public var speed: Double
    /// Pattern density / spatial frequency in `[0.0, 1.0]` (default `0.5`).
    public var density: Double
    /// Glow / bloom boost in `[0.0, 1.0]` (default `0.0`).
    public var glow: Double
    /// Hue rotation in `[0.0, 1.0]` corresponding to `0...360` degrees (default `0.0`).
    public var hue: Double
    /// Color saturation in `[0.0, 1.0]` (`0.5` = neutral 1.0x, `1.0` = vivid 2.0x; default `0.5`).
    public var saturation: Double
    /// Exposure / brightness in `[0.0, 1.0]` (`0.5` = neutral 1.0x; default `0.5`).
    public var brightness: Double
    /// Fit interaction constraint mode.
    public var fitMode: SlotFitMode
    /// Optional hex color (`#RRGGBB`) when using a Solid Color visual.
    public var solidColorHex: String?

    public static let `default` = SlotAdjustParams()

    public init(
        speed: Double = 0.5,
        density: Double = 0.5,
        glow: Double = 0.0,
        hue: Double = 0.0,
        saturation: Double = 0.5,
        brightness: Double = 0.5,
        fitMode: SlotFitMode = .crop,
        solidColorHex: String? = nil
    ) {
        self.speed = Self.clamp(speed, -1.0...1.0)
        self.density = Self.clamp(density, 0.0...1.0)
        self.glow = Self.clamp(glow, 0.0...1.0)
        self.hue = Self.clamp(hue, 0.0...1.0)
        self.saturation = Self.clamp(saturation, 0.0...1.0)
        self.brightness = Self.clamp(brightness, 0.0...1.0)
        self.fitMode = fitMode
        self.solidColorHex = solidColorHex
    }

    public static func clamp(_ v: Double, _ range: ClosedRange<Double>) -> Double {
        guard v.isFinite else { return range.lowerBound }
        return min(max(v, range.lowerBound), range.upperBound)
    }

    /// Shader-ready speed multiplier (`-2.0 ... 2.0`, default `1.0`).
    public var shaderSpeedMultiplier: Float {
        Float(speed * 2.0)
    }

    /// Shader-ready density/scale multiplier (`0.4 ... 1.8`, default `1.0`).
    public var shaderScaleMultiplier: Float {
        Float(0.4 + density * 1.4)
    }

    /// Shader-ready saturation multiplier (`0.0 ... 2.0`, default `1.0`).
    public var shaderSaturationMultiplier: Float {
        Float(saturation * 2.0)
    }

    /// Shader-ready brightness multiplier (`0.25 ... 1.75`, default `1.0`).
    public var shaderBrightnessMultiplier: Float {
        Float(0.25 + brightness * 1.5)
    }
}

public extension VisualSlot {
    private static let adjustKey = "apexAdjust"
    private static let solidColorPrefix = "solid:"

    /// Structured Adjust parameters stored cleanly inside `extraFields["apexAdjust"]`.
    var adjustParams: SlotAdjustParams {
        get {
            guard case .object(let dict) = extraFields[Self.adjustKey] else {
                return SlotAdjustParams(
                    glow: borderGlowEnabled ? 0.6 : 0.0,
                    solidColorHex: parsedSolidColorHex
                )
            }
            func num(_ key: String, default fallback: Double) -> Double {
                if case .number(let n) = dict[key], n.isFinite { return n }
                return fallback
            }
            let fit: SlotFitMode
            if case .string(let s) = dict["fitMode"], let parsed = SlotFitMode(rawValue: s) {
                fit = parsed
            } else {
                fit = .crop
            }
            let solid: String?
            if case .string(let hex) = dict["solidColorHex"], !hex.isEmpty {
                solid = hex
            } else {
                solid = parsedSolidColorHex
            }
            return SlotAdjustParams(
                speed: num("speed", default: 0.5),
                density: num("density", default: 0.5),
                glow: num("glow", default: borderGlowEnabled ? 0.6 : 0.0),
                hue: num("hue", default: 0.0),
                saturation: num("saturation", default: 0.5),
                brightness: num("brightness", default: 0.5),
                fitMode: fit,
                solidColorHex: solid
            )
        }
        set {
            var dict: [String: JSONValue] = [
                "speed": .number(SlotAdjustParams.clamp(newValue.speed, -1.0...1.0)),
                "density": .number(SlotAdjustParams.clamp(newValue.density, 0.0...1.0)),
                "glow": .number(SlotAdjustParams.clamp(newValue.glow, 0.0...1.0)),
                "hue": .number(SlotAdjustParams.clamp(newValue.hue, 0.0...1.0)),
                "saturation": .number(SlotAdjustParams.clamp(newValue.saturation, 0.0...1.0)),
                "brightness": .number(SlotAdjustParams.clamp(newValue.brightness, 0.0...1.0)),
                "fitMode": .string(newValue.fitMode.rawValue)
            ]
            if let hex = newValue.solidColorHex, !hex.isEmpty {
                dict["solidColorHex"] = .string(hex)
            }
            extraFields[Self.adjustKey] = .object(dict)
            borderGlowEnabled = newValue.glow > 0.02
        }
    }

    /// Parses `#RRGGBB` from a solid-color visual input (`name = "solid:#6454EC"`).
    var parsedSolidColorHex: String? {
        guard input.kind == .shader, input.name.hasPrefix(Self.solidColorPrefix) else { return nil }
        return String(input.name.dropFirst(Self.solidColorPrefix.count))
    }

    /// Builds a `VisualInput` representing a pure solid-color fill.
    static func solidColorInput(hex: String) -> VisualInput {
        VisualInput(kind: .shader, name: "\(solidColorPrefix)\(hex)")
    }
}

// MARK: - Timeline Parameter Automation Curves

/// Animatable per-slot parameters supported by Timeline automation lanes.
public enum TimelineParamKind: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case opacity
    case speed
    case density
    case glow
    case hue
    case saturation
    case brightness

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .opacity: return "Opacity"
        case .speed: return "Speed"
        case .density: return "Density"
        case .glow: return "Glow"
        case .hue: return "Hue"
        case .saturation: return "Saturation"
        case .brightness: return "Brightness"
        }
    }

    public var symbolName: String {
        switch self {
        case .opacity: return "drop.halffull"
        case .speed: return "speedometer"
        case .density: return "circle.grid.3x3"
        case .glow: return "sparkles"
        case .hue: return "paintpalette"
        case .saturation: return "dial.medium"
        case .brightness: return "sun.max"
        }
    }

    /// Normalized default value in `[0, 1]` on the lane curve.
    public func normalizedValue(from slot: VisualSlot) -> Double {
        let p = slot.adjustParams
        switch self {
        case .opacity: return SlotAdjustParams.clamp(slot.opacity, 0.0...1.0)
        case .speed: return SlotAdjustParams.clamp((p.speed + 1.0) * 0.5, 0.0...1.0)
        case .density: return p.density
        case .glow: return p.glow
        case .hue: return p.hue
        case .saturation: return p.saturation
        case .brightness: return p.brightness
        }
    }

    /// Applies a normalized `[0, 1]` curve value back onto a `VisualSlot`.
    public func apply(normalizedValue value: Double, to slot: inout VisualSlot) {
        let clamped = SlotAdjustParams.clamp(value, 0.0...1.0)
        var p = slot.adjustParams
        switch self {
        case .opacity:
            slot.opacity = clamped
            return
        case .speed:
            p.speed = clamped * 2.0 - 1.0
        case .density:
            p.density = clamped
        case .glow:
            p.glow = clamped
        case .hue:
            p.hue = clamped
        case .saturation:
            p.saturation = clamped
        case .brightness:
            p.brightness = clamped
        }
        slot.adjustParams = p
    }
}

/// One keyframe node on a timeline parameter automation lane (`time` and `value` in `[0, 1]`).
public struct ParamKeyframe: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    /// Normalized position within the clip `[0, 1]`.
    public var time: Double
    /// Normalized parameter value `[0, 1]`.
    public var value: Double
    /// Bend `[-1, 1]` of the segment leaving this keyframe (see `CurveBend`); 0 is a straight line.
    public var bend: Double

    public init(id: String = UUID().uuidString, time: Double, value: Double, bend: Double = 0) {
        self.id = id
        self.time = SlotAdjustParams.clamp(time, 0.0...1.0)
        self.value = SlotAdjustParams.clamp(value, 0.0...1.0)
        self.bend = CurveBend.clamped(bend)
    }

    private enum CodingKeys: String, CodingKey {
        case id, time, value, bend
    }

    /// A missing, non-numeric or non-finite `bend` reads as 0; out-of-range bends are clamped.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        time = try c.decode(Double.self, forKey: .time)
        value = try c.decode(Double.self, forKey: .value)
        let raw: Double? = try? c.decodeIfPresent(Double.self, forKey: .bend)
        bend = CurveBend.clamped(raw ?? 0)
    }

    /// Omits `bend` when it is 0 so straight curves encode exactly as before.
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(time, forKey: .time)
        try c.encode(value, forKey: .value)
        let b = CurveBend.clamped(bend)
        if b != 0 {
            try c.encode(b, forKey: .bend)
        }
    }
}

/// An automation lane animating one parameter on one slot within a `ShowClip`.
public struct ClipParamLane: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    public var slotID: String
    /// Slot parameter this lane drives. Ignored when `effect` is set.
    public var param: TimelineParamKind
    /// When set, this lane drives a post-effect dial instead of `param`.
    /// Effect lanes persist separately in `apexFXLanes`.
    public var effect: EffectCurveTarget?
    public var keyframes: [ParamKeyframe]

    public init(
        id: String = UUID().uuidString,
        slotID: String,
        param: TimelineParamKind,
        effect: EffectCurveTarget? = nil,
        keyframes: [ParamKeyframe]
    ) {
        self.id = id
        self.slotID = slotID
        self.param = param
        self.effect = effect
        self.keyframes = keyframes.sorted { $0.time < $1.time }
    }

    public var displayName: String { effect?.displayName ?? param.displayName }
    public var symbolName: String { effect?.kind.symbolName ?? param.symbolName }

    /// Creates a flat 2-keyframe lane at `initialValue` from `0.0` to `1.0`.
    public static func flat(slotID: String, param: TimelineParamKind, value: Double) -> ClipParamLane {
        ClipParamLane(
            slotID: slotID,
            param: param,
            keyframes: [
                ParamKeyframe(time: 0.0, value: value),
                ParamKeyframe(time: 1.0, value: value)
            ]
        )
    }

    /// Piecewise evaluation at normalized clip time `t` in `[0, 1]`; each segment is shaped by its start keyframe's `bend`.
    public func evaluate(at normalizedTime: Double) -> Double {
        let sorted = keyframes.sorted { $0.time < $1.time }
        guard let first = sorted.first else { return 0.5 }
        guard sorted.count > 1 else { return first.value }
        let t = SlotAdjustParams.clamp(normalizedTime, 0.0...1.0)
        if t <= first.time { return first.value }
        if let last = sorted.last, t >= last.time { return last.value }
        for i in 0..<(sorted.count - 1) {
            let a = sorted[i]
            let b = sorted[i + 1]
            if t >= a.time && t <= b.time {
                let span = b.time - a.time
                guard span > 1e-6 else { return b.value }
                let frac = (t - a.time) / span
                return a.value + (b.value - a.value) * CurveBend.shape(frac, bend: a.bend)
            }
        }
        return sorted.last?.value ?? first.value
    }
}

public extension ShowClip {
    private static let paramLanesKey = "apexParamLanes"
    private static let fxLanesKey = "apexFXLanes"

    /// All automation lanes attached to this clip: slot parameter lanes from `extraFields["apexParamLanes"]`
    /// followed by effect lanes from `extraFields["apexFXLanes"]`. Setting splits them back by `effect`,
    /// so builds without effect curves never see an effect lane.
    ///
    /// Lanes this build cannot read — a newer web version's effect kind, dial key or slot parameter — are
    /// invisible here but kept in `extraFields` verbatim, so re-saving a clip (a curve edit, a split) never
    /// drops them. A lane is only removed once this build reads it and it is absent from `newValue`.
    var paramLanes: [ClipParamLane] {
        get {
            let plain: [LossyElement<ClipParamLane>] = decodeExtra(Self.paramLanesKey) ?? []
            let fx: [LossyElement<EffectLaneRecord>] = decodeExtra(Self.fxLanesKey) ?? []
            return plain.compactMap { $0.value }.filter { $0.effect == nil } + fx.compactMap { $0.value?.lane }
        }
        set {
            let plain = merged(Self.paramLanesKey, incoming: newValue.filter { $0.effect == nil }) {
                !isReadable($0, as: ClipParamLane.self)
            }
            let fx = merged(Self.fxLanesKey, incoming: newValue.compactMap(EffectLaneRecord.init(lane:))) {
                !isReadableEffectLane($0)
            }
            encodeRawExtra(plain, key: Self.paramLanesKey)
            encodeRawExtra(fx, key: Self.fxLanesKey)
        }
    }

    private func decodeExtra<T: Decodable>(_ key: String) -> T? {
        guard let raw = extraFields[key],
              let data = try? JSONEncoder().encode(raw) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    /// Rebuilds the stored lane array at `key`: a lane in `incoming` replaces the stored one with the
    /// same id in place, a stored lane `keep` accepts is kept where it sits, any other stored lane was
    /// read and then removed so it goes, and genuinely new lanes go at the end. Keeps row order stable.
    private func merged<T: Encodable>(
        _ key: String,
        incoming: [T],
        keep: (JSONValue) -> Bool
    ) -> [JSONValue] {
        var byID: [String: JSONValue] = [:]
        var fresh: [String] = []
        for lane in incoming {
            guard let json = jsonValue(lane), let id = laneID(json) else { continue }
            if byID.updateValue(json, forKey: id) == nil { fresh.append(id) }
        }
        var out: [JSONValue] = []
        for raw in rawLanes(key) {
            guard let id = laneID(raw) else {
                out.append(raw)
                continue
            }
            if let replacement = byID.removeValue(forKey: id) {
                out.append(replacement)
            } else if keep(raw) {
                out.append(raw)
            }
        }
        return out + fresh.compactMap { byID[$0] }
    }

    /// The stored lane array at `key`, entry by entry, without dropping any of them.
    private func rawLanes(_ key: String) -> [JSONValue] {
        guard case .array(let items)? = extraFields[key] else { return [] }
        return items
    }

    private func laneID(_ raw: JSONValue) -> String? {
        guard case .object(let fields) = raw, case .string(let id)? = fields["id"] else { return nil }
        return id
    }

    /// True when this build can decode `raw` as `T`, i.e. it would show it to the user.
    private func isReadable<T: Decodable>(_ raw: JSONValue, as type: T.Type) -> Bool {
        guard let data = try? JSONEncoder().encode(raw) else { return false }
        return (try? JSONDecoder().decode(type, from: data)) != nil
    }

    /// True when `raw` is an effect lane this build can read: a known effect and dial with keyframes.
    private func isReadableEffectLane(_ raw: JSONValue) -> Bool {
        guard let data = try? JSONEncoder().encode(raw),
              let record = try? JSONDecoder().decode(EffectLaneRecord.self, from: data) else { return false }
        return record.lane != nil
    }

    private func jsonValue<T: Encodable>(_ value: T) -> JSONValue? {
        guard let data = try? JSONEncoder().encode(value) else { return nil }
        return try? JSONDecoder().decode(JSONValue.self, from: data)
    }

    private mutating func encodeRawExtra(_ values: [JSONValue], key: String) {
        if values.isEmpty {
            extraFields.removeValue(forKey: key)
        } else {
            extraFields[key] = .array(values)
        }
    }

    /// Returns a copy of `scene` with all active clip parameter automation lanes evaluated at `localTicks`.
    func applyingAutomation(to scene: ShowScene, localTicks: Int64) -> ShowScene {
        let lanes = paramLanes
        guard !lanes.isEmpty, durationTicks > 0 else { return scene }
        let t = Double(max(Int64(0), min(localTicks, durationTicks))) / Double(durationTicks)
        var out = scene
        for lane in lanes {
            guard let idx = out.slots.firstIndex(where: { $0.slotID == lane.slotID }) else { continue }
            let val = lane.evaluate(at: t)
            if let effect = lane.effect {
                effect.apply(normalizedValue: val, to: &out.slots[idx])
            } else {
                lane.param.apply(normalizedValue: val, to: &out.slots[idx])
            }
        }
        return out
    }
}

// MARK: - Timeline Audio Track

/// Optional soundtrack audio file attached to a `ShowSection`.
public struct ShowAudioTrack: Equatable, Hashable, Sendable, Codable {
    public var fileName: String
    public var displayName: String
    public var durationSeconds: Double
    public var volume: Double

    public init(fileName: String, displayName: String, durationSeconds: Double, volume: Double = 1.0) {
        self.fileName = fileName
        self.displayName = displayName
        self.durationSeconds = max(0, durationSeconds)
        self.volume = SlotAdjustParams.clamp(volume, 0.0...1.0)
    }
}

public extension ShowSection {
    private static let audioTrackKey = "apexAudioTrack"

    var audioTrack: ShowAudioTrack? {
        get {
            guard let raw = extraFields[Self.audioTrackKey],
                  let data = try? JSONEncoder().encode(raw),
                  let decoded = try? JSONDecoder().decode(ShowAudioTrack.self, from: data) else {
                return nil
            }
            return decoded
        }
        set {
            if let newValue,
               let data = try? JSONEncoder().encode(newValue),
               let json = try? JSONDecoder().decode(JSONValue.self, from: data) {
                extraFields[Self.audioTrackKey] = json
            } else {
                extraFields.removeValue(forKey: Self.audioTrackKey)
            }
        }
    }
}

// MARK: - Mapping Design & General Settings

/// Pattern rendered inside shapes during Mapping mode.
public enum MappingFillPattern: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case fill = "Fill"
    case grid = "Grid"
    case checkerboard = "Checkerboard"

    public var id: String { rawValue }
}

/// Projector output orientation modes matching Lazy Lighting's General Settings.
public enum ProjectorOrientation: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case `default` = "Default"
    case verticalLeft = "Vertical Left"
    case verticalRight = "Vertical Right"
    case upsideDown = "Upside Down"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .default: return "photo"
        case .verticalLeft: return "rectangle.portrait"
        case .verticalRight: return "rectangle.portrait.fill"
        case .upsideDown: return "arrow.up.and.down.text.horizontal"
        }
    }
}

/// Output resolution options matching Lazy Lighting's General Settings.
public enum OutputResolutionPreset: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case p240 = "240p"
    case p480 = "480p"
    case p720 = "720p"
    case p1080 = "1080p"
    case p4K = "4K"

    public var id: String { rawValue }
}

/// Visual design settings for one surface (Device or External) in Mapping mode.
public struct MappingSurfaceStyle: Equatable, Hashable, Sendable, Codable {
    public var pinSize: Double
    public var pattern: MappingFillPattern
    public var primaryColorHex: String
    public var secondaryColorHex: String
    public var borderColorHex: String
    public var opacity: Double
    public var checkerboardSections: Int

    public static let deviceDefault = MappingSurfaceStyle(
        pinSize: 36,
        pattern: .checkerboard,
        primaryColorHex: "#4D469E",
        secondaryColorHex: "#6259B8",
        borderColorHex: "#E8E8EE",
        opacity: 1.0,
        checkerboardSections: 6
    )

    public static let externalDefault = MappingSurfaceStyle(
        pinSize: 32,
        pattern: .checkerboard,
        primaryColorHex: "#4D469E",
        secondaryColorHex: "#6259B8",
        borderColorHex: "#FFFFFF",
        opacity: 1.0,
        checkerboardSections: 6
    )

    public init(
        pinSize: Double = 36,
        pattern: MappingFillPattern = .checkerboard,
        primaryColorHex: String = "#4D469E",
        secondaryColorHex: String = "#6259B8",
        borderColorHex: String = "#E8E8EE",
        opacity: Double = 1.0,
        checkerboardSections: Int = 6
    ) {
        self.pinSize = SlotAdjustParams.clamp(pinSize, 20.0...56.0)
        self.pattern = pattern
        self.primaryColorHex = primaryColorHex
        self.secondaryColorHex = secondaryColorHex
        self.borderColorHex = borderColorHex
        self.opacity = SlotAdjustParams.clamp(opacity, 0.1...1.0)
        self.checkerboardSections = min(max(checkerboardSections, 2), 16)
    }
}

/// Selectable UI shell while transitioning from Classic v1.0 to the new Focus interface.
public enum InterfaceStyle: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case focus = "New"
    case classic = "Classic"

    public var id: String { rawValue }
}

/// Light, Dark or follow the device. Only the editing interface follows this;
/// the stage, canvas, projector output and media previews stay dark in every appearance.
public enum Appearance: String, CaseIterable, Identifiable, Equatable, Hashable, Sendable, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"

    public var id: String { rawValue }
}

/// Studio-wide UI and output preferences matching Lazy Lighting's Project + General Settings.
public struct StudioPreferences: Equatable, Hashable, Sendable, Codable {
    public var interfaceStyle: InterfaceStyle = .focus
    /// Light, Dark or System. Dark by default, so nobody's app changes until they choose.
    public var appearance: Appearance = .dark
    public var showBorder: Bool = false
    public var miniMapThumbnails: Bool = true
    public var disableAppAnimations: Bool = false
    public var showProjectNameInTopBar: Bool = false
    public var projectorOrientation: ProjectorOrientation = .default
    public var enableMaskMode: Bool = false
    public var showShapeOutlineInCrop: Bool = true
    public var muteImportedVideos: Bool = false
    public var invertedLayerOrder: Bool = false
    public var targetFPS: Int = 60
    public var outputResolution: OutputResolutionPreset = .p1080
    public var deviceMappingStyle: MappingSurfaceStyle = .deviceDefault
    public var externalMappingStyle: MappingSurfaceStyle = .externalDefault
    /// The person's accent colour as `#RRGGBB`, or nil for the shell's own (Laser Volt in Focus, violet in Classic).
    public var accentHex: String? = nil {
        didSet {
            let normalized = accentHex.flatMap(AccentColor.normalizedHex)
            if normalized != accentHex { accentHex = normalized }
        }
    }

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case interfaceStyle
        case appearance
        case showBorder
        case miniMapThumbnails
        case disableAppAnimations
        case showProjectNameInTopBar
        case projectorOrientation
        case enableMaskMode
        case showShapeOutlineInCrop
        case muteImportedVideos
        case invertedLayerOrder
        case targetFPS
        case outputResolution
        case deviceMappingStyle
        case externalMappingStyle
        case accentHex
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = StudioPreferences()
        self.interfaceStyle = try c.decodeIfPresent(InterfaceStyle.self, forKey: .interfaceStyle) ?? defaults.interfaceStyle
        self.appearance = (try? c.decodeIfPresent(Appearance.self, forKey: .appearance)) ?? defaults.appearance
        self.showBorder = try c.decodeIfPresent(Bool.self, forKey: .showBorder) ?? defaults.showBorder
        self.miniMapThumbnails = try c.decodeIfPresent(Bool.self, forKey: .miniMapThumbnails) ?? defaults.miniMapThumbnails
        self.disableAppAnimations = try c.decodeIfPresent(Bool.self, forKey: .disableAppAnimations) ?? defaults.disableAppAnimations
        self.showProjectNameInTopBar = try c.decodeIfPresent(Bool.self, forKey: .showProjectNameInTopBar) ?? defaults.showProjectNameInTopBar
        self.projectorOrientation = try c.decodeIfPresent(ProjectorOrientation.self, forKey: .projectorOrientation) ?? defaults.projectorOrientation
        self.enableMaskMode = try c.decodeIfPresent(Bool.self, forKey: .enableMaskMode) ?? defaults.enableMaskMode
        self.showShapeOutlineInCrop = try c.decodeIfPresent(Bool.self, forKey: .showShapeOutlineInCrop) ?? defaults.showShapeOutlineInCrop
        self.muteImportedVideos = try c.decodeIfPresent(Bool.self, forKey: .muteImportedVideos) ?? defaults.muteImportedVideos
        self.invertedLayerOrder = try c.decodeIfPresent(Bool.self, forKey: .invertedLayerOrder) ?? defaults.invertedLayerOrder
        self.targetFPS = try c.decodeIfPresent(Int.self, forKey: .targetFPS) ?? defaults.targetFPS
        self.outputResolution = try c.decodeIfPresent(OutputResolutionPreset.self, forKey: .outputResolution) ?? defaults.outputResolution
        self.deviceMappingStyle = try c.decodeIfPresent(MappingSurfaceStyle.self, forKey: .deviceMappingStyle) ?? defaults.deviceMappingStyle
        self.externalMappingStyle = try c.decodeIfPresent(MappingSurfaceStyle.self, forKey: .externalMappingStyle) ?? defaults.externalMappingStyle
        self.accentHex = (try? c.decodeIfPresent(String.self, forKey: .accentHex)).flatMap { $0 }.flatMap(AccentColor.normalizedHex)
    }
}

/// Pure helpers for the person's accent colour, shared by both shells.
public enum AccentColor {
    /// Ready-made accents offered beside the free picker. The first is Focus's Laser Volt.
    public static let presets: [String] = ["#D8FF3E", "#22D3EE", "#5A4DE0", "#FF3355", "#FF9F1C", "#3DDC84", "#FF5CC8", "#F5F5F7"]

    /// `#RRGGBB` in upper case, or nil when `hex` is not six hex digits (with or without `#`).
    public static func normalizedHex(_ hex: String) -> String? {
        let digits = hex.trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard digits.count == 6, digits.allSatisfy(\.isHexDigit) else { return nil }
        return "#" + digits.uppercased()
    }

    /// Red, green and blue in 0...1, or nil for an invalid hex.
    public static func components(_ hex: String) -> (r: Double, g: Double, b: Double)? {
        guard let clean = normalizedHex(hex), let v = UInt32(clean.dropFirst(), radix: 16) else { return nil }
        return (Double((v >> 16) & 0xFF) / 255, Double((v >> 8) & 0xFF) / 255, Double(v & 0xFF) / 255)
    }

    /// WCAG relative luminance.
    public static func luminance(_ hex: String) -> Double? {
        guard let c = components(hex) else { return nil }
        func lin(_ x: Double) -> Double { x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }

    /// The house dark ink, tinted to sit with Laser Volt.
    public static let darkInkHex = "#111609"

    /// WCAG contrast ratio between two relative luminances.
    public static func contrast(_ a: Double, _ b: Double) -> Double { (max(a, b) + 0.05) / (min(a, b) + 0.05) }

    /// Ink for text and icons on a solid fill of `hex`: the tinted dark ink when it clears 4.5:1, else white
    /// when that does, else pure black. One of white or black always clears 4.5:1 on any fill.
    public static func inkHex(_ hex: String) -> String {
        guard let l = luminance(hex) else { return darkInkHex }
        if contrast(l, luminance(darkInkHex) ?? 0) >= 4.5 { return darkInkHex }
        if contrast(l, 1) >= 4.5 { return "#FFFFFF" }
        return "#000000"
    }

    /// True when the ink on `hex` is dark, so the accent itself is light.
    public static func prefersDarkInk(_ hex: String) -> Bool { inkHex(hex) != "#FFFFFF" }

    /// The darkest light-mode interface surface. Clearing contrast against it clears on every lighter one.
    public static let lightPanelHex = "#E5E7EB"

    /// `hex` darkened until it clears `target` contrast against a light panel, so accent-coloured text,
    /// outlines and icons still read on a light background. Returns `hex` unchanged when it already does.
    /// Dark mode keeps the exact colour. Mirrors accentOnLight in web/src/accent.ts.
    public static func onLight(_ hex: String, target: Double = 4.5) -> String {
        guard let c = components(hex), let panel = luminance(lightPanelHex) else { return hex }
        var scale = 1.0
        for _ in 0..<64 {
            let candidate = String(format: "#%02X%02X%02X",
                                   Int((c.r * scale * 255).rounded()),
                                   Int((c.g * scale * 255).rounded()),
                                   Int((c.b * scale * 255).rounded()))
            if let l = luminance(candidate), contrast(l, panel) >= target { return candidate }
            scale *= 0.94
        }
        return "#000000"
    }
}
