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

/// Frame-level projector configuration controlling viewport letterboxing and calibration output.
public struct RenderProjectionConfig: Equatable, Hashable, Sendable {
    /// Target output aspect ratio (`width / height`), or `nil` to fill the drawable.
    public var aspectRatio: Double?
    /// When `true`, renders the calibration grid and framing border inside the projected viewport instead of slot art.
    public var showsTestPattern: Bool

    public init(aspectRatio: Double? = nil, showsTestPattern: Bool = false) {
        self.aspectRatio = aspectRatio
        self.showsTestPattern = showsTestPattern
    }
}

/// GPU uniform buffer for the projector calibration test pattern (`apex_test_pattern_fragment`, 16 bytes).
public struct TestPatternUniforms: Equatable, Sendable {
    public var resolution: SIMD2<Float>
    public var time: Float
    public var padding: Float

    public init(resolution: SIMD2<Float>, time: Float = 0) {
        self.resolution = resolution
        self.time = time
        self.padding = 0
    }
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

/// GPU uniform buffer for the intermediate crop pass (`apex_crop_fragment`, 16 bytes).
public struct CropUniforms: Equatable, Sendable {
    public var cropRect: SIMD4<Float>

    public init(cropRect: SIMD4<Float> = SIMD4(0, 0, 1, 1)) {
        self.cropRect = cropRect
    }
}

/// GPU uniform buffer for post-FX stages (`apex_post_fx_fragment`, 32 bytes).
public struct FXUniforms: Equatable, Sendable {
    public var effectKind: UInt32
    public var time: Float
    public var intensity: Float
    public var param1: Float
    public var aux: SIMD4<Float>

    public init(
        effectKind: UInt32,
        time: Float,
        intensity: Float,
        param1: Float,
        aux: SIMD4<Float> = .zero
    ) {
        self.effectKind = effectKind
        self.time = time
        self.intensity = intensity
        self.param1 = param1
        self.aux = aux
    }
}

/// Compiled GPU post-FX stage inside a slot's pre-crop or post-crop chain.
public struct RenderFXStage: Equatable, Sendable {
    public let kind: PostFXKind
    public let intensity: Float
    public let param1: Float

    public init(kind: PostFXKind, intensity: Float, param1: Float) {
        self.kind = kind
        self.intensity = intensity
        self.param1 = param1
    }
}

/// Resolved visual input source for a render slot batch.
public enum RenderVisualSource: Equatable, Sendable {
    case procedural(StarterShaderID)
    case video(name: String, ext: String, fallback: StarterShaderID)

    public var fallbackShader: StarterShaderID {
        switch self {
        case .procedural(let shader):
            return shader
        case .video(_, _, let fallback):
            return fallback
        }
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
    public let source: RenderVisualSource
    public let cropRect: SIMD4<Float>
    public let isUnitCrop: Bool
    public let preCropFX: [RenderFXStage]
    public let postCropFX: [RenderFXStage]
    public let opacity: Float
    public let borderGlow: Float
    public let quads: [RenderQuadCommand]
    public let maskQuads: [RenderQuadCommand]
    public let maskInverse: Bool

    /// Primary or fallback procedural starter shader for this slot.
    public var shader: StarterShaderID {
        source.fallbackShader
    }

    public init(
        slotID: String,
        source: RenderVisualSource,
        cropRect: SIMD4<Float>,
        isUnitCrop: Bool = true,
        preCropFX: [RenderFXStage] = [],
        postCropFX: [RenderFXStage] = [],
        opacity: Float,
        borderGlow: Float,
        quads: [RenderQuadCommand],
        maskQuads: [RenderQuadCommand],
        maskInverse: Bool
    ) {
        self.slotID = slotID
        self.source = source
        self.cropRect = cropRect
        self.isUnitCrop = isUnitCrop
        self.preCropFX = preCropFX
        self.postCropFX = postCropFX
        self.opacity = opacity
        self.borderGlow = borderGlow
        self.quads = quads
        self.maskQuads = maskQuads
        self.maskInverse = maskInverse
    }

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
        self.init(
            slotID: slotID,
            source: .procedural(shader),
            cropRect: cropRect,
            isUnitCrop: abs(cropRect.x) < 1e-4 && abs(cropRect.y) < 1e-4 && abs(cropRect.z - 1) < 1e-4 && abs(cropRect.w - 1) < 1e-4,
            preCropFX: [],
            postCropFX: [],
            opacity: opacity,
            borderGlow: borderGlow,
            quads: quads,
            maskQuads: maskQuads,
            maskInverse: maskInverse
        )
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
            guard slot.isVisible else { continue }
            let clampedOpacity = Float(min(max(slot.opacity, 0.0), 1.0))
            guard clampedOpacity > 0.001 else { continue }

            let resolvedSource: RenderVisualSource
            switch VisualCatalog.resolve(slot.input) {
            case .starterShader(let shader):
                resolvedSource = .procedural(shader)
            case .videoAsset(let name, let ext):
                resolvedSource = .video(name: name, ext: ext, fallback: .calibrationGrid)
            case .imageAsset, .unresolved:
                resolvedSource = .procedural(.calibrationGrid)
            }

            let assigned = slot.assignedIDs(in: document.mapping.warpViews)
            // The layer list controls stacking. Assignment order is unrelated to z order.
            let targetIDs = document.mapping.warpViews.map(\.warpID).filter(assigned.contains)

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

            let clampedCrop = slot.cropRect.clampedCrop()
            let crop = SIMD4<Float>(
                Float(clampedCrop.x),
                Float(clampedCrop.y),
                Float(clampedCrop.w),
                Float(clampedCrop.h)
            )

            let preFX = compileFX(slot.preCropFX)
            let postFX = compileFX(slot.postCropFX)

            batches.append(RenderSlotBatch(
                slotID: slot.slotID,
                source: resolvedSource,
                cropRect: crop,
                isUnitCrop: clampedCrop.isUnitCrop,
                preCropFX: preFX,
                postCropFX: postFX,
                opacity: clampedOpacity,
                borderGlow: slot.borderGlowEnabled ? 1.0 : 0.0,
                quads: quads,
                maskQuads: maskQuads,
                maskInverse: slot.maskInverse
            ))
        }

        return batches
    }

    private static func compileFX(_ slice: ArraySlice<FXItem>) -> [RenderFXStage] {
        slice.compactMap { item in
            guard item.isEnabled, let kind = item.postFXKind else {
                return nil
            }
            return RenderFXStage(
                kind: kind,
                intensity: Float(item.resolvedIntensity),
                param1: Float(item.resolvedParam1)
            )
        }
    }
}
