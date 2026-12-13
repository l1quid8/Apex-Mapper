import Foundation
import ApexCore

/// Typed shader parameter definition for UI controls and future modulation routing.
public struct ShaderParameterDescriptor: Identifiable, Equatable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let minValue: Float
    public let maxValue: Float
    public let defaultValue: Float

    public init(id: String, label: String, minValue: Float, maxValue: Float, defaultValue: Float) {
        self.id = id
        self.label = label
        self.minValue = minValue
        self.maxValue = maxValue
        self.defaultValue = defaultValue
    }
}

/// Built-in clean-room starter procedural shaders for Apex Mapper.
public enum StarterShaderID: String, CaseIterable, Identifiable, Sendable {
    /// Wire-compatible default shader name (`discoTexture`).
    case discoTexture = "discoTexture"
    case flowGradient = "flowGradient"
    case calibrationGrid = "calibrationGrid"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .discoTexture: return "Disco Prism"
        case .flowGradient: return "Flow Gradient"
        case .calibrationGrid: return "Calibration Grid"
        }
    }

    public var shaderIndex: UInt32 {
        switch self {
        case .discoTexture: return 0
        case .flowGradient: return 1
        case .calibrationGrid: return 2
        }
    }

    public var parameters: [ShaderParameterDescriptor] {
        switch self {
        case .discoTexture:
            return [
                ShaderParameterDescriptor(id: "speed", label: "Flow Speed", minValue: 0.0, maxValue: 3.0, defaultValue: 1.0),
                ShaderParameterDescriptor(id: "scale", label: "Facet Scale", minValue: 1.0, maxValue: 12.0, defaultValue: 5.0),
                ShaderParameterDescriptor(id: "warp", label: "Prism Warp", minValue: 0.0, maxValue: 2.0, defaultValue: 0.65),
                ShaderParameterDescriptor(id: "intensity", label: "Intensity", minValue: 0.2, maxValue: 1.5, defaultValue: 1.0)
            ]
        case .flowGradient:
            return [
                ShaderParameterDescriptor(id: "speed", label: "Flow Speed", minValue: 0.0, maxValue: 3.0, defaultValue: 0.8),
                ShaderParameterDescriptor(id: "scale", label: "Wave Scale", minValue: 0.5, maxValue: 6.0, defaultValue: 2.4),
                ShaderParameterDescriptor(id: "warp", label: "Swirl", minValue: 0.0, maxValue: 2.0, defaultValue: 0.9),
                ShaderParameterDescriptor(id: "intensity", label: "Intensity", minValue: 0.2, maxValue: 1.5, defaultValue: 1.0)
            ]
        case .calibrationGrid:
            return [
                ShaderParameterDescriptor(id: "speed", label: "Pulse", minValue: 0.0, maxValue: 2.0, defaultValue: 0.4),
                ShaderParameterDescriptor(id: "scale", label: "Divisions", minValue: 4.0, maxValue: 16.0, defaultValue: 8.0),
                ShaderParameterDescriptor(id: "warp", label: "Crosshair", minValue: 0.0, maxValue: 1.0, defaultValue: 1.0),
                ShaderParameterDescriptor(id: "intensity", label: "Brightness", minValue: 0.2, maxValue: 1.5, defaultValue: 1.0)
            ]
        }
    }
}

/// Resolution outcome for a document slot's `VisualInput`.
public enum ResolvedVisual: Equatable, Hashable, Sendable {
    case starterShader(StarterShaderID)
    /// Preserves exact video name & extension verbatim (including quirks like `16x91`/`16xs9`).
    case videoAsset(name: String, ext: String)
    case imageAsset(name: String, ext: String?)
    case unresolved(kind: VisualInputKind, name: String)
}

/// Resolves `.mapping.json` visual inputs into renderable shader or media sources.
public enum VisualCatalog {
    public static func resolve(_ input: VisualInput) -> ResolvedVisual {
        switch input.kind {
        case .shader:
            if let starter = StarterShaderID(rawValue: input.name) {
                return .starterShader(starter)
            }
            return .unresolved(kind: input.kind, name: input.name)
        case .video:
            let ext = (input.ext?.isEmpty == false) ? input.ext! : "mp4"
            return .videoAsset(name: input.name, ext: ext)
        case .image:
            return .imageAsset(name: input.name, ext: input.ext)
        default:
            return .unresolved(kind: input.kind, name: input.name)
        }
    }
}
