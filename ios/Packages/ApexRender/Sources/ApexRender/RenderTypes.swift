import Foundation
import simd
import ApexCore
import ApexMedia

/// Determines whether the renderer draws editor chrome (background grid) or clean projector output.
public enum RenderSurfaceMode: Equatable, Hashable, Sendable {
    /// Interactive editor canvas (subtle dark surface + optional calibration backdrop).
    case editor
    /// Clean external display / projector output (pure black outside mapped quads, zero UI chrome).
    case externalOutput
}

/// GPU uniform buffer for the homography quad warp fragment shader.
/// Byte layout matches `WarpUniforms` in `ApexShaders.metal` (96 bytes).
public struct WarpUniforms: Equatable, Sendable {
    public var homographyInverse: simd_float3x3
    public var cropRect: SIMD4<Float>
    public var renderSize: SIMD2<Float>
    public var opacity: Float
    public var borderGlow: Float
    public var tintColor: SIMD4<Float>

    public init(
        homographyInverse: simd_float3x3,
        cropRect: SIMD4<Float> = SIMD4(0, 0, 1, 1),
        renderSize: SIMD2<Float> = SIMD2(1080, 1920),
        opacity: Float = 1.0,
        borderGlow: Float = 0.0,
        tintColor: SIMD4<Float> = SIMD4(1, 1, 1, 0)
    ) {
        self.homographyInverse = homographyInverse
        self.cropRect = cropRect
        self.renderSize = renderSize
        self.opacity = opacity
        self.borderGlow = borderGlow
        self.tintColor = tintColor
    }
}

/// GPU uniform buffer for built-in procedural starter shaders.
/// Byte layout matches `ProceduralUniforms` in `ApexShaders.metal` (48 bytes).
public struct ProceduralUniforms: Equatable, Sendable {
    public var time: Float
    public var shaderIndex: UInt32
    public var resolution: SIMD2<Float>
    public var paramA: SIMD4<Float>
    public var paramB: SIMD4<Float>

    public init(
        time: Float,
        shaderIndex: UInt32,
        resolution: SIMD2<Float>,
        paramA: SIMD4<Float> = SIMD4(1.0, 5.0, 0.65, 1.0),
        paramB: SIMD4<Float> = SIMD4(0.0, 0.9, 8.0, 0.0)
    ) {
        self.time = time
        self.shaderIndex = shaderIndex
        self.resolution = resolution
        self.paramA = paramA
        self.paramB = paramB
    }
}

/// Resolved, GPU-ready draw command for a single warped quad inside a slot.
public struct RenderQuadCommand: Equatable, Sendable {
    public let warpID: String
    public let homographyInverse: simd_float3x3
    public let isSelected: Bool

    public init(warpID: String, homographyInverse: simd_float3x3, isSelected: Bool) {
        self.warpID = warpID
        self.homographyInverse = homographyInverse
        self.isSelected = isSelected
    }
}

/// Resolved, GPU-ready draw batch for one visual slot in back-to-front order.
public struct RenderSlotBatch: Equatable, Sendable {
    public let slotID: String
    public let shader: StarterShaderID
    public let cropRect: SIMD4<Float>
    public let opacity: Float
    public let borderGlow: Float
    public let quads: [RenderQuadCommand]
    public let maskQuads: [RenderQuadCommand]
    public let maskInverse: Bool

    public init(
        slotID: String,
        shader: StarterShaderID,
        cropRect: SIMD4<Float>,
        opacity: Float,
        borderGlow: Float,
        quads: [RenderQuadCommand],
        maskQuads: [RenderQuadCommand],
        maskInverse: Bool
    ) {
        self.slotID = slotID
        self.shader = shader
        self.cropRect = cropRect
        self.opacity = opacity
        self.borderGlow = borderGlow
        self.quads = quads
        self.maskQuads = maskQuads
        self.maskInverse = maskInverse
    }
}

/// Pure CPU scene compiler that converts a `MappingDocument` into ordered GPU draw batches.
public enum RenderSceneBuilder {
    /// Builds back-to-front `RenderSlotBatch` commands for all visible, non-degenerate quads.
    public static func buildBatches(
        document: MappingDocument,
        selectedWarpID: String? = nil
    ) -> [RenderSlotBatch] {
        var warpsByID: [String: WarpView] = [:]
        for warp in document.mapping.warpViews {
            warpsByID[warp.warpID] = warp
        }

        // Pre-solve homographies once per visible quad
        var homographiesByID: [String: HomographySolver.QuadHomography] = [:]
        for warp in document.mapping.warpViews where warp.isVisible && warp.points.count == 4 {
            if let solved = HomographySolver.solve(quad: warp.points) {
                homographiesByID[warp.warpID] = solved
            }
        }

        var batches: [RenderSlotBatch] = []
        // First slot draws back-most, matching .mapping.json stacking order.
        for slot in document.play.slots {
            let clampedOpacity = Float(min(max(slot.opacity, 0.0), 1.0))
            guard clampedOpacity > 0.001 else { continue }

            let resolvedShader: StarterShaderID
            switch VisualCatalog.resolve(slot.input) {
            case .starterShader(let shader):
                resolvedShader = shader
            case .videoAsset, .imageAsset, .unresolved:
                // M1 fallback until M2 wires live AVPlayer/image textures
                resolvedShader = .calibrationGrid
            }

            let targetIDs = slot.selectedWarpIDs.isEmpty
                ? document.mapping.warpViews.map(\.warpID)
                : slot.selectedWarpIDs

            var quads: [RenderQuadCommand] = []
            for warpID in targetIDs {
                guard let warp = warpsByID[warpID], warp.isVisible,
                      let h = homographiesByID[warpID] else {
                    continue
                }
                quads.append(RenderQuadCommand(
                    warpID: warpID,
                    homographyInverse: h.quadToUnit,
                    isSelected: warpID == selectedWarpID
                ))
            }
            guard !quads.isEmpty else { continue }

            var maskQuads: [RenderQuadCommand] = []
            for maskID in slot.maskWarpIDs {
                guard let warp = warpsByID[maskID], warp.isVisible,
                      let h = homographiesByID[maskID] else {
                    continue
                }
                maskQuads.append(RenderQuadCommand(
                    warpID: maskID,
                    homographyInverse: h.quadToUnit,
                    isSelected: false
                ))
            }

            let crop = SIMD4<Float>(
                Float(slot.cropRect.x),
                Float(slot.cropRect.y),
                Float(max(slot.cropRect.w, 1e-4)),
                Float(max(slot.cropRect.h, 1e-4))
            )

            batches.append(RenderSlotBatch(
                slotID: slot.slotID,
                shader: resolvedShader,
                cropRect: crop,
                opacity: clampedOpacity,
                borderGlow: slot.borderGlowEnabled ? 1.0 : 0.0,
                quads: quads,
                maskQuads: maskQuads,
                maskInverse: slot.maskInverse
            ))
        }

        return batches
    }
}
