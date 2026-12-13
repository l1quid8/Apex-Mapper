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
    case starStrings
    case thermalTide
    case duskHills
    case silverWeave
    case iceBow
    case amberEcho
    case ionField
    case rosePetal
    case spectrumOrb
    case indigoCore
    case mercury
    case opal
    case trace
    case laserGate
    case ripple
    case iris
    case honeycomb
    case spinGlass
    case chromaticSilk
    case mirage
    case starTunnel
    case aurora

    // Christmas set, drawn by ApexVisualLibrary.metal.
    case firstSnow
    case candyCane
    case peppermintSwirl
    case twinkleLights
    case frostCrystals
    case holidayPlaid
    case baubles
    case tinselTree
    case northStar
    case giftWrap
    case nordicKnit
    case icicleDrip

    // Studio additions, drawn by ApexVisualLibrary.metal.
    case emberFire
    case lavaLamp
    case poolLight
    case nebula
    case warpStars
    case dataRain
    case mosaic
    case neonMaze
    case retroGrid
    case sunburst
    case pulseBars
    case fireworks

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .discoTexture: return "Disco Prism"
        case .flowGradient: return "Flow Gradient"
        case .calibrationGrid: return "Calibration Grid"
        case .starStrings: return "Star Strings"
        case .thermalTide: return "Thermal Tide"
        case .duskHills: return "Dusk Hills"
        case .silverWeave: return "Silver Weave"
        case .iceBow: return "Ice Bow"
        case .amberEcho: return "Amber Echo"
        case .ionField: return "Ion Field"
        case .rosePetal: return "Rose Petal"
        case .spectrumOrb: return "Spectrum Orb"
        case .indigoCore: return "Indigo Core"
        case .mercury: return "Mercury"
        case .opal: return "Opal"
        case .trace: return "Trace"
        case .laserGate: return "Laser Gate"
        case .ripple: return "Ripple"
        case .iris: return "Iris"
        case .honeycomb: return "Honeycomb"
        case .spinGlass: return "Spin Glass"
        case .chromaticSilk: return "Chromatic Silk"
        case .mirage: return "Mirage"
        case .starTunnel: return "Star Tunnel"
        case .aurora: return "Aurora"
        case .firstSnow: return "First Snow"
        case .candyCane: return "Candy Cane"
        case .peppermintSwirl: return "Peppermint Swirl"
        case .twinkleLights: return "Twinkle Lights"
        case .frostCrystals: return "Frost Crystals"
        case .holidayPlaid: return "Holiday Plaid"
        case .baubles: return "Baubles"
        case .tinselTree: return "Tinsel Tree"
        case .northStar: return "North Star"
        case .giftWrap: return "Gift Wrap"
        case .nordicKnit: return "Nordic Knit"
        case .icicleDrip: return "Icicle Drip"
        case .emberFire: return "Ember Fire"
        case .lavaLamp: return "Lava Lamp"
        case .poolLight: return "Pool Light"
        case .nebula: return "Nebula"
        case .warpStars: return "Warp Stars"
        case .dataRain: return "Data Rain"
        case .mosaic: return "Mosaic"
        case .neonMaze: return "Neon Maze"
        case .retroGrid: return "Retro Grid"
        case .sunburst: return "Sunburst"
        case .pulseBars: return "Pulse Bars"
        case .fireworks: return "Fireworks"
        }
    }

    public var shaderIndex: UInt32 {
        switch self {
        case .discoTexture: return 0
        case .flowGradient: return 1
        case .calibrationGrid: return 2
        case .starStrings: return 3
        case .thermalTide: return 4
        case .duskHills: return 5
        case .silverWeave: return 6
        case .iceBow: return 7
        case .amberEcho: return 8
        case .ionField: return 9
        case .rosePetal: return 10
        case .spectrumOrb: return 11
        case .indigoCore: return 12
        case .mercury: return 13
        case .opal: return 14
        case .trace: return 15
        case .laserGate: return 16
        case .ripple: return 17
        case .iris: return 18
        case .honeycomb: return 19
        case .spinGlass: return 20
        case .chromaticSilk: return 21
        case .mirage: return 22
        case .starTunnel: return 23
        case .aurora: return 24
        case .firstSnow: return 25
        case .candyCane: return 26
        case .peppermintSwirl: return 27
        case .twinkleLights: return 28
        case .frostCrystals: return 29
        case .holidayPlaid: return 30
        case .baubles: return 31
        case .tinselTree: return 32
        case .northStar: return 33
        case .giftWrap: return 34
        case .nordicKnit: return 35
        case .icicleDrip: return 36
        case .emberFire: return 37
        case .lavaLamp: return 38
        case .poolLight: return 39
        case .nebula: return 40
        case .warpStars: return 41
        case .dataRain: return 42
        case .mosaic: return 43
        case .neonMaze: return 44
        case .retroGrid: return 45
        case .sunburst: return 46
        case .pulseBars: return 47
        case .fireworks: return 48
        }
    }

    /// First `shaderIndex` drawn by `ApexVisualLibrary.metal` instead of `ApexShaders.metal`.
    public static let firstLibraryShaderIndex: UInt32 = 25

    /// `true` for visuals that live in the visual library, which the renderer compiles in the background.
    public var isLibraryVisual: Bool {
        shaderIndex >= Self.firstLibraryShaderIndex
    }

    /// Extra lowercase words the Visual Browser search accepts for this visual, besides its name
    /// and the shelves it sits on.
    public var searchTerms: [String] {
        let christmas = ["christmas", "xmas", "holiday", "festive", "winter"]
        switch self {
        case .firstSnow: return christmas + ["snow", "snowfall", "snowflakes"]
        case .candyCane: return christmas + ["candy", "stripes", "peppermint"]
        case .peppermintSwirl: return christmas + ["candy", "mint", "swirl", "spiral"]
        case .twinkleLights: return christmas + ["fairy lights", "string lights", "bulbs"]
        case .frostCrystals: return christmas + ["snowflake", "ice", "frozen"]
        case .holidayPlaid: return christmas + ["tartan", "check", "fabric"]
        case .baubles: return christmas + ["ornaments", "decorations", "balls"]
        case .tinselTree: return christmas + ["christmas tree", "star", "garland"]
        case .northStar: return christmas + ["bethlehem", "night sky", "stars"]
        case .giftWrap: return christmas + ["present", "wrapping paper", "ribbon", "bow", "birthday"]
        case .nordicKnit: return christmas + ["sweater", "jumper", "fair isle", "wool"]
        case .icicleDrip: return christmas + ["icicles", "meteor lights", "rain"]
        case .emberFire: return ["flames", "fireplace", "hearth", "campfire", "yule"]
        case .lavaLamp: return ["blobs", "wax", "retro"]
        case .poolLight: return ["water", "caustics", "ocean", "underwater"]
        case .nebula: return ["space", "galaxy", "cosmic", "clouds"]
        case .warpStars: return ["space", "hyperspace", "starfield"]
        case .dataRain: return ["code", "digital", "matrix"]
        case .mosaic: return ["tiles", "squares", "blocks"]
        case .neonMaze: return ["tubes", "paths", "labyrinth"]
        case .retroGrid: return ["synthwave", "outrun", "vaporwave", "80s", "sunset"]
        case .sunburst: return ["rays", "sun", "retro"]
        case .pulseBars: return ["equalizer", "music", "audio", "meter"]
        case .fireworks: return ["new year", "celebration", "party", "sparks"]
        default: return []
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
        default:
            return [ShaderParameterDescriptor(id: "speed", label: "Speed", minValue: 0, maxValue: 3, defaultValue: 1)]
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
