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
    /// Live full-bleed preview of a single slot's unwarped source (with pre-crop FX) for Play Source/Split and Fit views.
    case sourcePreview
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
/// Byte layout matches `WarpUniforms` in `ApexShaders.metal` (128 bytes).
public struct WarpUniforms: Equatable, Sendable {
    public var homographyInverse: simd_float3x3
    public var cropRect: SIMD4<Float>
    public var renderSize: SIMD2<Float>
    public var opacity: Float
    public var borderGlow: Float
    public var tintColor: SIMD4<Float>
    /// x = cornerRadius (0...0.5), y = shapeMode (0=quad, 1=circle, 2=sphere), z = 0, w = 0
    public var shapeParams: SIMD4<Float>
    /// Per-corner rounded mask `(TL, TR, BR, BL)` where `1` = rounded, `0` = sharp.
    public var cornerMask: SIMD4<Float>

    public init(
        homographyInverse: simd_float3x3,
        cropRect: SIMD4<Float> = SIMD4(0, 0, 1, 1),
        renderSize: SIMD2<Float> = SIMD2(1080, 1920),
        opacity: Float = 1.0,
        borderGlow: Float = 0.0,
        tintColor: SIMD4<Float> = SIMD4(1, 1, 1, 0),
        shapeParams: SIMD4<Float> = .zero,
        cornerMask: SIMD4<Float> = SIMD4(1, 1, 1, 1)
    ) {
        self.homographyInverse = homographyInverse
        self.cropRect = cropRect
        self.renderSize = renderSize
        self.opacity = opacity
        self.borderGlow = borderGlow
        self.tintColor = tintColor
        self.shapeParams = shapeParams
        self.cornerMask = cornerMask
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
    public let param2: Float

    public init(kind: PostFXKind, intensity: Float, param1: Float, param2: Float = 0) {
        self.kind = kind
        self.intensity = intensity
        self.param1 = param1
        self.param2 = param2
    }
}

/// Resolved visual input source for a render slot batch.
public enum RenderVisualSource: Equatable, Sendable {
    case procedural(StarterShaderID)
    case video(name: String, ext: String, fallback: StarterShaderID)
    /// A still image from the media store, drawn through the same texture path as video.
    case image(name: String, ext: String, fallback: StarterShaderID)

    public var fallbackShader: StarterShaderID {
        switch self {
        case .procedural(let shader):
            return shader
        case .video(_, _, let fallback), .image(_, _, let fallback):
            return fallback
        }
    }

    /// `true` for sources drawn from a media texture (video or image) rather than a procedural shader.
    public var isMedia: Bool {
        switch self {
        case .procedural: return false
        case .video, .image: return true
        }
    }
}

/// Resolved, GPU-ready draw command for a single warped quad or curved Coons-patch mesh inside a slot.
public struct RenderQuadCommand: Equatable, Sendable {
    public let warpID: String
    public let homographyInverse: simd_float3x3
    public let isSelected: Bool
    public let cornerRadius: Float
    public let shapeMode: Float
    public let cornerMask: SIMD4<Float>
    /// Non-empty when this shape uses curved `Bend` edges, `Add Point` vertices, or UV flip/rotation.
    public let meshVertices: [WarpMeshVertex]

    public init(
        warpID: String,
        homographyInverse: simd_float3x3,
        isSelected: Bool,
        cornerRadius: Float = 0,
        shapeMode: Float = 0,
        cornerMask: SIMD4<Float> = SIMD4(1, 1, 1, 1),
        meshVertices: [WarpMeshVertex] = []
    ) {
        self.warpID = warpID
        self.homographyInverse = homographyInverse
        self.isSelected = isSelected
        self.cornerRadius = cornerRadius
        self.shapeMode = shapeMode
        self.cornerMask = cornerMask
        self.meshVertices = meshVertices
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
    public let adjustParams: SlotAdjustParams
    public let solidColor: SIMD4<Float>?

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
        maskInverse: Bool,
        adjustParams: SlotAdjustParams = .default,
        solidColor: SIMD4<Float>? = nil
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
        self.adjustParams = adjustParams
        self.solidColor = solidColor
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

        // Pre-solve homographies and optional Coons-patch meshes once per visible warp
        var homographiesByID: [String: HomographySolver.QuadHomography] = [:]
        var meshesByID: [String: [WarpMeshVertex]] = [:]
        for warp in document.mapping.warpViews where warp.isVisible && warp.points.count == 4 {
            if warp.needsMeshWarp {
                meshesByID[warp.warpID] = WarpMeshBuilder.buildTriangleMesh(for: warp, subdivisions: 20)
                if let solved = HomographySolver.solve(quad: warp.points) {
                    homographiesByID[warp.warpID] = solved
                }
            } else if let solved = HomographySolver.solve(quad: warp.points) {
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
            case .imageAsset(let name, let ext):
                resolvedSource = .image(name: name, ext: (ext?.isEmpty == false) ? ext! : "jpg", fallback: .calibrationGrid)
            case .unresolved:
                resolvedSource = .procedural(.calibrationGrid)
            }

            let assigned = slot.assignedIDs(in: document.mapping.warpViews)
            // The layer list controls stacking. Assignment order is unrelated to z order.
            let targetIDs = document.mapping.warpViews.map(\.warpID).filter(assigned.contains)

            var quads: [RenderQuadCommand] = []
            if slot.fillViewEnabled {
                quads.append(RenderQuadCommand(
                    warpID: "__background_fill__",
                    homographyInverse: matrix_identity_float3x3,
                    isSelected: false,
                    cornerRadius: 0,
                    shapeMode: 0
                ))
            }
            for warpID in targetIDs {
                guard let warp = warpsByID[warpID], warp.isVisible else {
                    continue
                }
                let meshVerts = meshesByID[warpID] ?? []
                let h = homographiesByID[warpID]
                guard !meshVerts.isEmpty || h != nil else { continue }
                let shapeMode: Float
                if warp.kind == .sphere {
                    shapeMode = warp.isSphere ? 2.0 : 1.0
                } else {
                    shapeMode = 0.0
                }
                let rc = warp.shapeGeometry.roundedCorners
                let cornerMask = SIMD4<Float>(
                    rc.indices.contains(0) && rc[0] ? 1 : 0,
                    rc.indices.contains(1) && rc[1] ? 1 : 0,
                    rc.indices.contains(2) && rc[2] ? 1 : 0,
                    rc.indices.contains(3) && rc[3] ? 1 : 0
                )
                quads.append(RenderQuadCommand(
                    warpID: warpID,
                    homographyInverse: h?.quadToUnit ?? matrix_identity_float3x3,
                    isSelected: warpID == selectedWarpID,
                    cornerRadius: Float(min(max(warp.cornerRadius, 0), 0.5)),
                    shapeMode: shapeMode,
                    cornerMask: cornerMask,
                    meshVertices: meshVerts
                ))
            }
            guard !quads.isEmpty else { continue }

            var maskQuads: [RenderQuadCommand] = []
            for maskID in slot.maskWarpIDs {
                guard let warp = warpsByID[maskID], warp.isVisible else {
                    continue
                }
                let meshVerts = meshesByID[maskID] ?? []
                let h = homographiesByID[maskID]
                guard !meshVerts.isEmpty || h != nil else { continue }
                let shapeMode: Float = warp.kind == .sphere ? (warp.isSphere ? 2.0 : 1.0) : 0.0
                let rc = warp.shapeGeometry.roundedCorners
                let cornerMask = SIMD4<Float>(
                    rc.indices.contains(0) && rc[0] ? 1 : 0,
                    rc.indices.contains(1) && rc[1] ? 1 : 0,
                    rc.indices.contains(2) && rc[2] ? 1 : 0,
                    rc.indices.contains(3) && rc[3] ? 1 : 0
                )
                maskQuads.append(RenderQuadCommand(
                    warpID: maskID,
                    homographyInverse: h?.quadToUnit ?? matrix_identity_float3x3,
                    isSelected: false,
                    cornerRadius: Float(min(max(warp.cornerRadius, 0), 0.5)),
                    shapeMode: shapeMode,
                    cornerMask: cornerMask,
                    meshVertices: meshVerts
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
            let adjust = slot.adjustParams
            let solidRGBA = slot.parsedSolidColorHex.flatMap(Self.parseHexRGBA)
            let effectiveGlow = Float(max(adjust.glow, slot.borderGlowEnabled ? 0.6 : 0.0))

            batches.append(RenderSlotBatch(
                slotID: slot.slotID,
                source: resolvedSource,
                cropRect: crop,
                isUnitCrop: clampedCrop.isUnitCrop,
                preCropFX: preFX,
                postCropFX: postFX,
                opacity: clampedOpacity,
                borderGlow: effectiveGlow,
                quads: quads,
                maskQuads: maskQuads,
                maskInverse: slot.maskInverse,
                adjustParams: adjust,
                solidColor: solidRGBA
            ))
        }

        return batches
    }

    /// Compiles a single-slot full-bleed batch for live Source / Fit preview views.
    public static func buildSourcePreviewBatch(slot: VisualSlot) -> RenderSlotBatch {
        let resolvedSource: RenderVisualSource
        switch VisualCatalog.resolve(slot.input) {
        case .starterShader(let shader):
            resolvedSource = .procedural(shader)
        case .videoAsset(let name, let ext):
            resolvedSource = .video(name: name, ext: ext, fallback: .calibrationGrid)
        case .imageAsset(let name, let ext):
            resolvedSource = .image(name: name, ext: (ext?.isEmpty == false) ? ext! : "jpg", fallback: .calibrationGrid)
        case .unresolved:
            resolvedSource = .procedural(.calibrationGrid)
        }
        let adjust = slot.adjustParams
        let solidRGBA = slot.parsedSolidColorHex.flatMap(Self.parseHexRGBA)
        return RenderSlotBatch(
            slotID: slot.slotID,
            source: resolvedSource,
            cropRect: SIMD4<Float>(0, 0, 1, 1),
            isUnitCrop: true,
            preCropFX: compileFX(slot.preCropFX),
            postCropFX: [],
            opacity: Float(min(max(slot.opacity, 0.0), 1.0)),
            borderGlow: 0,
            quads: [
                RenderQuadCommand(
                    warpID: "__source_preview__",
                    homographyInverse: matrix_identity_float3x3,
                    isSelected: false
                )
            ],
            maskQuads: [],
            maskInverse: false,
            adjustParams: adjust,
            solidColor: solidRGBA
        )
    }

    private static func parseHexRGBA(_ hex: String) -> SIMD4<Float>? {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let val = UInt32(cleaned, radix: 16) else { return nil }
        let r = Float((val >> 16) & 0xFF) / 255.0
        let g = Float((val >> 8) & 0xFF) / 255.0
        let b = Float(val & 0xFF) / 255.0
        return SIMD4<Float>(r, g, b, 1.0)
    }

    private static func compileFX(_ slice: ArraySlice<FXItem>) -> [RenderFXStage] {
        slice.compactMap { item in
            guard item.isEnabled, let kind = item.postFXKind else {
                return nil
            }
            return RenderFXStage(
                kind: kind,
                intensity: Float(item.resolvedIntensity),
                param1: Float(item.resolvedParam1),
                param2: Float(item.resolvedSlideSpeedY)
            )
        }
    }
}
