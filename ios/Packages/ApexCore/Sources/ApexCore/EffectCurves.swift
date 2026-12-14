import Foundation

/// One dial on a post-effect that a timeline curve can drive. Curve values are normalized `[0, 1]`
/// and mapped linearly onto `range`.
public struct EffectDial: Equatable, Hashable, Sendable, Identifiable {
    public let key: String
    public let label: String
    public let range: ClosedRange<Double>

    public var id: String { key }

    public static let intensityKey = "intensity"

    public func value(fromNormalized v: Double) -> Double {
        range.lowerBound + SlotAdjustParams.clamp(v, 0.0...1.0) * (range.upperBound - range.lowerBound)
    }

    public func normalized(from value: Double) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0, value.isFinite else { return 0 }
        return SlotAdjustParams.clamp((value - range.lowerBound) / span, 0.0...1.0)
    }
}

public extension PostFXKind {
    /// Dials a timeline curve can drive, intensity first. Ranges match the Play effect sliders
    /// and the web `effects` table in `web/src/catalog.ts`.
    var curveDials: [EffectDial] {
        let intensity = EffectDial(key: EffectDial.intensityKey, label: "Intensity", range: 0.0...1.0)
        switch self {
        case .tile:
            return [intensity, EffectDial(key: "tiles", label: "Tiles", range: 2.0...10.0)]
        case .kaleido:
            return [intensity, EffectDial(key: "slices", label: "Slices", range: 2.0...64.0)]
        case .zoom:
            return [intensity, EffectDial(key: "zoom", label: "Amount", range: 0.5...4.0)]
        case .rotate:
            return [intensity, EffectDial(key: "speed", label: "Speed", range: -1.0...1.0)]
        case .colorCycle:
            return [intensity, EffectDial(key: "speed", label: "Speed", range: 0.0...2.0)]
        case .gaussianBlur:
            return [intensity, EffectDial(key: "radius", label: "Radius", range: 0.0...8.0)]
        case .slide:
            return [
                intensity,
                EffectDial(key: "speed", label: "Speed X", range: -1.0...1.0),
                EffectDial(key: PostFXKind.slideVerticalSpeedKey, label: "Speed Y", range: -1.0...1.0)
            ]
        case .blackAndWhite, .invert, .crt, .fisheye, .vintage:
            return [intensity]
        }
    }
}

/// What an effect curve drives: one dial on the first matching effect in a slot's `fxStack`.
public struct EffectCurveTarget: Equatable, Hashable, Sendable, Codable {
    public var kind: PostFXKind
    public var key: String

    public init(kind: PostFXKind, key: String) {
        self.kind = kind
        self.key = key
    }

    public var dial: EffectDial? { kind.curveDials.first { $0.key == key } }

    public var displayName: String {
        guard let dial, dial.key != EffectDial.intensityKey else { return kind.displayName }
        return "\(kind.displayName) \(dial.label)"
    }

    /// Index of the effect this target drives in `slot.fxStack`, if present.
    public func stackIndex(in slot: VisualSlot) -> Int? {
        slot.fxStack.firstIndex { $0.postFXKind == kind }
    }

    /// Current normalized value of the dial on `slot`, or the effect default when absent.
    public func normalizedValue(from slot: VisualSlot) -> Double {
        guard let dial else { return 1.0 }
        if let idx = stackIndex(in: slot) {
            let item = slot.fxStack[idx]
            if dial.key == EffectDial.intensityKey {
                return item.isEnabled ? item.resolvedIntensity : 0.0
            }
            let raw = item.params[dial.key] ?? (dial.key == kind.primaryParamKey ? item.resolvedParam1 : 0.0)
            return dial.normalized(from: raw)
        }
        if dial.key == EffectDial.intensityKey { return kind.defaultIntensity }
        return dial.normalized(from: dial.key == kind.primaryParamKey ? kind.defaultParam1 : 0.0)
    }

    /// Writes a normalized curve value onto the effect. An intensity near 0 disables the effect so it costs no GPU.
    /// When the slot lacks the effect, the curve supplies a default one on this rendered copy only, so the
    /// scene itself never changes and deleting the curve removes the effect.
    public func apply(normalizedValue v: Double, to slot: inout VisualSlot) {
        guard let dial else { return }
        let idx: Int
        if let existing = stackIndex(in: slot) {
            idx = existing
        } else {
            slot.fxStack.append(.make(kind))
            idx = slot.fxStack.count - 1
        }
        if dial.key == EffectDial.intensityKey {
            let value = SlotAdjustParams.clamp(v, 0.0...1.0)
            slot.fxStack[idx].params[dial.key] = value
            slot.fxStack[idx].params.removeValue(forKey: "amount")
            slot.fxStack[idx].isEnabled = value > Self.offThreshold
        } else {
            slot.fxStack[idx].params[dial.key] = dial.value(fromNormalized: v)
        }
    }

    public static let offThreshold = 0.005
}

/// On-disk shape of one entry in `extraFields["apexFXLanes"]`, shared with the web app:
/// `{ id, slotID, effect: "fx_kaleido", key: "slices", keyframes: [{ id, time, value }] }`.
struct EffectLaneRecord: Codable {
    var id: String
    var slotID: String
    var effect: String
    var key: String
    var keyframes: [ParamKeyframe]

    init?(lane: ClipParamLane) {
        guard let target = lane.effect else { return nil }
        id = lane.id
        slotID = lane.slotID
        effect = target.kind.rawValue
        key = target.key
        keyframes = lane.keyframes
    }

    var lane: ClipParamLane? {
        guard let kind = PostFXKind(normalizedKind: effect),
              kind.curveDials.contains(where: { $0.key == key }),
              !keyframes.isEmpty else { return nil }
        return ClipParamLane(
            id: id,
            slotID: slotID,
            param: .opacity,
            effect: EffectCurveTarget(kind: kind, key: key),
            keyframes: keyframes
        )
    }
}

/// Decodes each array element on its own so one malformed lane never drops the rest.
struct LossyElement<T: Decodable>: Decodable {
    let value: T?
    init(from decoder: Decoder) throws {
        value = try? T(from: decoder)
    }
}
