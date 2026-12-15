import Foundation
import Metal
import MetalKit
import simd
import ApexCore
import ApexMedia

/// Metal `MTKViewDelegate` renderer for Apex Mapper.
///
/// Pipeline per frame:
/// 1. Resolve each slot's source texture (live `AVPlayer` video texture via `SlotVideoPlaybackPool`
///    or built-in procedural starter shader rendered into an offscreen buffer). Visuals from
///    `ApexVisualLibrary.metal` use a shared pipeline that compiles in the background.
/// 2. Run pre-crop FX stages (`batch.preCropFX`) via ping-pong offscreen textures.
/// 3. If `batch.postCropFX` is non-empty, materialize `batch.cropRect` into `[0, 1]^2` and run
///    post-crop FX stages (`batch.postCropFX`) inside the cropped frame.
/// 4. If `batch.maskQuads` is non-empty, rasterize mask quads into the stencil buffer.
/// 5. Warp each targeted quad via its CPU-solved 3x3 inverse homography matrix (`WarpUniforms`).
///    When the watermark is on, the mark is drawn inside each shape's UV space (`WatermarkUniforms`).
public final class ApexMetalRenderer: NSObject, MTKViewDelegate {
    public let device: MTLDevice
    public let mode: RenderSurfaceMode
    public let videoPool: SlotVideoPlaybackPool
    public let renderClock: SharedRenderClock?

    private let commandQueue: MTLCommandQueue
    private let proceduralPipeline: MTLRenderPipelineState
    private let visualLibrary: VisualLibraryPipeline
    private let cropPipeline: MTLRenderPipelineState
    private let fxPipeline: MTLRenderPipelineState
    private let warpPipeline: MTLRenderPipelineState
    private let meshWarpPipeline: MTLRenderPipelineState
    private let maskWritePipeline: MTLRenderPipelineState
    private let meshMaskWritePipeline: MTLRenderPipelineState
    private let testPatternPipeline: MTLRenderPipelineState
    private let stencilDisabledState: MTLDepthStencilState
    private let stencilWriteState: MTLDepthStencilState
    private let stencilKeepInsideState: MTLDepthStencilState
    private let stencilKeepOutsideState: MTLDepthStencilState
    private let markTexture: MTLTexture
    private let cutoutPlanLock = NSLock()
    private var cutoutPlans: [String: CachedCutoutPlan] = [:]

    private struct CachedCutoutPlan {
        let vertices: [WarpMeshVertex]
        let renderSize: SIMD2<Float>
        let sizeFraction: Float
        let plan: CutoutWatermarkPlan?
    }

    private var offscreenA: MTLTexture?
    private var offscreenB: MTLTexture?
    private let offscreenSize = SIMD2<Int>(768, 768)
    private let startTime = CACurrentMediaTime()

    private let stateLock = NSLock()
    private var batches: [RenderSlotBatch] = []
    private var projectionConfig = RenderProjectionConfig()
    private var watermark = WatermarkStyle.off

    /// The watermark this renderer was last told to draw. `.off` unless the paywall turned it on.
    public var currentWatermark: WatermarkStyle {
        stateLock.lock()
        defer { stateLock.unlock() }
        return watermark
    }

    /// Compiles `ApexShaders.metal` from the package bundle for a given Metal device.
    public static func makeShaderLibrary(device: MTLDevice) throws -> MTLLibrary {
        guard let url = Bundle.module.url(forResource: "ApexShaders", withExtension: "metal") else {
            throw NSError(
                domain: "ApexRender",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Missing ApexShaders.metal in ApexRender bundle"]
            )
        }
        let source = try String(contentsOf: url, encoding: .utf8)
        let options = MTLCompileOptions()
        return try device.makeLibrary(source: source, options: options)
    }

    public init?(
        device: MTLDevice,
        colorPixelFormat: MTLPixelFormat = .bgra8Unorm,
        mode: RenderSurfaceMode = .editor,
        videoPool: SlotVideoPlaybackPool? = nil,
        renderClock: SharedRenderClock? = nil
    ) {
        self.device = device
        self.mode = mode
        self.videoPool = videoPool ?? SlotVideoPlaybackPool(device: device)
        self.renderClock = renderClock
        self.visualLibrary = VisualLibraryPipeline.shared(for: device)
        guard let queue = device.makeCommandQueue() else { return nil }
        self.commandQueue = queue

        do {
            let library = try Self.makeShaderLibrary(device: device)
            guard let vertexFn = library.makeFunction(name: "apex_fullscreen_vertex"),
                  let meshVertexFn = library.makeFunction(name: "apex_mesh_warp_vertex"),
                  let proceduralFn = library.makeFunction(name: "apex_procedural_fragment"),
                  let cropFn = library.makeFunction(name: "apex_crop_fragment"),
                  let fxFn = library.makeFunction(name: "apex_post_fx_fragment"),
                  let warpFn = library.makeFunction(name: "apex_quad_warp_fragment"),
                  let meshWarpFn = library.makeFunction(name: "apex_mesh_warp_fragment"),
                  let maskFn = library.makeFunction(name: "apex_quad_mask_fragment"),
                  let meshMaskFn = library.makeFunction(name: "apex_mesh_mask_fragment"),
                  let testPatternFn = library.makeFunction(name: "apex_test_pattern_fragment") else {
                return nil
            }

            // Offscreen procedural visual pipeline
            let procDesc = MTLRenderPipelineDescriptor()
            procDesc.vertexFunction = vertexFn
            procDesc.fragmentFunction = proceduralFn
            procDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
            self.proceduralPipeline = try device.makeRenderPipelineState(descriptor: procDesc)

            // Intermediate crop materialization pipeline
            let cropDesc = MTLRenderPipelineDescriptor()
            cropDesc.vertexFunction = vertexFn
            cropDesc.fragmentFunction = cropFn
            cropDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
            self.cropPipeline = try device.makeRenderPipelineState(descriptor: cropDesc)

            // Post-FX ping-pong pipeline
            let fxDesc = MTLRenderPipelineDescriptor()
            fxDesc.vertexFunction = vertexFn
            fxDesc.fragmentFunction = fxFn
            fxDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
            self.fxPipeline = try device.makeRenderPipelineState(descriptor: fxDesc)

            // Main homography warp pipeline with alpha blending + stencil support
            let warpDesc = MTLRenderPipelineDescriptor()
            warpDesc.vertexFunction = vertexFn
            warpDesc.fragmentFunction = warpFn
            warpDesc.colorAttachments[0].pixelFormat = colorPixelFormat
            warpDesc.colorAttachments[0].isBlendingEnabled = true
            warpDesc.colorAttachments[0].rgbBlendOperation = .add
            warpDesc.colorAttachments[0].alphaBlendOperation = .add
            warpDesc.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
            warpDesc.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            warpDesc.colorAttachments[0].sourceAlphaBlendFactor = .one
            warpDesc.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
            warpDesc.stencilAttachmentPixelFormat = .stencil8
            self.warpPipeline = try device.makeRenderPipelineState(descriptor: warpDesc)

            // Curved Coons-patch / multi-point mesh warp pipeline
            let meshWarpDesc = warpDesc.copy() as! MTLRenderPipelineDescriptor
            meshWarpDesc.vertexFunction = meshVertexFn
            meshWarpDesc.fragmentFunction = meshWarpFn
            self.meshWarpPipeline = try device.makeRenderPipelineState(descriptor: meshWarpDesc)

            // Mask stencil-only pipeline
            let maskDesc = MTLRenderPipelineDescriptor()
            maskDesc.vertexFunction = vertexFn
            maskDesc.fragmentFunction = maskFn
            maskDesc.colorAttachments[0].pixelFormat = colorPixelFormat
            maskDesc.colorAttachments[0].writeMask = []
            maskDesc.stencilAttachmentPixelFormat = .stencil8
            self.maskWritePipeline = try device.makeRenderPipelineState(descriptor: maskDesc)

            let meshMaskDesc = maskDesc.copy() as! MTLRenderPipelineDescriptor
            meshMaskDesc.vertexFunction = meshVertexFn
            meshMaskDesc.fragmentFunction = meshMaskFn
            self.meshMaskWritePipeline = try device.makeRenderPipelineState(descriptor: meshMaskDesc)

            // Wall calibration test-pattern pipeline (no stencil needed)
            let testPatternDesc = MTLRenderPipelineDescriptor()
            testPatternDesc.vertexFunction = vertexFn
            testPatternDesc.fragmentFunction = testPatternFn
            testPatternDesc.colorAttachments[0].pixelFormat = colorPixelFormat
            self.testPatternPipeline = try device.makeRenderPipelineState(descriptor: testPatternDesc)

            // Depth/stencil states
            let disabledDesc = MTLDepthStencilDescriptor()
            guard let disabledState = device.makeDepthStencilState(descriptor: disabledDesc) else { return nil }
            self.stencilDisabledState = disabledState

            let writeStencil = MTLStencilDescriptor()
            writeStencil.stencilCompareFunction = .always
            writeStencil.depthStencilPassOperation = .replace
            let writeDesc = MTLDepthStencilDescriptor()
            writeDesc.frontFaceStencil = writeStencil
            writeDesc.backFaceStencil = writeStencil
            guard let writeState = device.makeDepthStencilState(descriptor: writeDesc) else { return nil }
            self.stencilWriteState = writeState

            let insideStencil = MTLStencilDescriptor()
            insideStencil.stencilCompareFunction = .equal
            let insideDesc = MTLDepthStencilDescriptor()
            insideDesc.frontFaceStencil = insideStencil
            insideDesc.backFaceStencil = insideStencil
            guard let insideState = device.makeDepthStencilState(descriptor: insideDesc) else { return nil }
            self.stencilKeepInsideState = insideState

            let outsideStencil = MTLStencilDescriptor()
            outsideStencil.stencilCompareFunction = .notEqual
            let outsideDesc = MTLDepthStencilDescriptor()
            outsideDesc.frontFaceStencil = outsideStencil
            outsideDesc.backFaceStencil = outsideStencil
            guard let outsideState = device.makeDepthStencilState(descriptor: outsideDesc) else { return nil }
            self.stencilKeepOutsideState = outsideState

            guard let mark = WatermarkMarkTexture.texture(for: device) else { return nil }
            self.markTexture = mark
        } catch {
            return nil
        }

        super.init()
        ensureOffscreenTextures()
        // Build the visual library shortly after start-up, away from the first frames.
        visualLibrary.prewarm(after: 1.0)
    }

    public func update(
        document: MappingDocument,
        selectedWarpID: String? = nil,
        showsTestPattern: Bool = false,
        syncVideoPool: Bool = true,
        watermark: WatermarkStyle = .off
    ) {
        let compiled: [RenderSlotBatch]
        if mode == .sourcePreview {
            let slots = document.play.slots
            let idx = min(max(document.play.activeSlotIndex, 0), max(slots.count - 1, 0))
            if slots.indices.contains(idx) {
                compiled = [RenderSceneBuilder.buildSourcePreviewBatch(slot: slots[idx])]
            } else {
                compiled = []
            }
        } else {
            compiled = RenderSceneBuilder.buildBatches(
                document: document,
                selectedWarpID: mode == .editor ? selectedWarpID : nil
            )
        }
        let config = RenderProjectionConfig(
            aspectRatio: mode == .externalOutput ? document.mapping.projection.aspect.ratio : nil,
            showsTestPattern: mode == .sourcePreview ? false : showsTestPattern
        )
        if syncVideoPool {
            videoPool.sync(slots: document.play.slots)
        }
        stateLock.lock()
        batches = compiled
        projectionConfig = config
        self.watermark = watermark
        stateLock.unlock()
    }

    private func ensureOffscreenTextures() {
        if offscreenA != nil && offscreenB != nil { return }
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: offscreenSize.x,
            height: offscreenSize.y,
            mipmapped: false
        )
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .private
        if offscreenA == nil {
            offscreenA = device.makeTexture(descriptor: desc)
        }
        if offscreenB == nil {
            offscreenB = device.makeTexture(descriptor: desc)
        }
    }

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        // Homography operates in normalized [0, 1] UV coordinates, so resize needs no rebuild.
    }

    public func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let passDesc = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer() else {
            return
        }

        stateLock.lock()
        let currentBatches = batches
        let currentProjection = projectionConfig
        let currentWatermark = watermark
        stateLock.unlock()

        let now = CACurrentMediaTime()
        let elapsed = renderClock?.elapsedSeconds(at: now) ?? Float(now - startTime)

        encodeFrame(
            batches: currentBatches,
            projection: currentProjection,
            into: commandBuffer,
            targetTexture: drawable.texture,
            stencilTexture: passDesc.stencilAttachment.texture,
            elapsed: elapsed,
            // Wall time, not the show clock, so pausing the show doesn't park the mark.
            watermark: currentWatermark,
            watermarkTime: now - startTime,
            waitsForVisualLibrary: false
        ) { [videoPool] batch in
            guard batch.source.isMedia else { return nil }
            return videoPool.texture(forSlotID: batch.slotID, hostTime: now)
        }

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    /// Headless render entry point used for deterministic GPU verification and offscreen export.
    /// It waits for the visual library to finish compiling when a batch needs it, so call it off
    /// the main thread. It ignores the stored watermark and draws only the one passed in.
    @discardableResult
    public func renderOffscreen(
        batches: [RenderSlotBatch],
        targetTexture: MTLTexture,
        stencilTexture: MTLTexture? = nil,
        elapsed: Float = 0,
        projection: RenderProjectionConfig = RenderProjectionConfig(),
        externalTextureForSlot: ((RenderSlotBatch) -> MTLTexture?)? = nil,
        watermark: WatermarkStyle = .off,
        watermarkTime: Double = 0
    ) -> Bool {
        guard let commandBuffer = makeOffscreenCommandBuffer(
            batches: batches,
            targetTexture: targetTexture,
            stencilTexture: stencilTexture,
            elapsed: elapsed,
            projection: projection,
            externalTextureForSlot: externalTextureForSlot,
            watermark: watermark,
            watermarkTime: watermarkTime
        ) else {
            return false
        }
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        return commandBuffer.status == .completed
    }

    /// Encodes one offscreen frame without committing it. Throughput benchmarks queue many of these.
    func makeOffscreenCommandBuffer(
        batches: [RenderSlotBatch],
        targetTexture: MTLTexture,
        stencilTexture: MTLTexture?,
        elapsed: Float,
        projection: RenderProjectionConfig,
        externalTextureForSlot: ((RenderSlotBatch) -> MTLTexture?)?,
        watermark: WatermarkStyle,
        watermarkTime: Double
    ) -> MTLCommandBuffer? {
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            return nil
        }
        encodeFrame(
            batches: batches,
            projection: projection,
            into: commandBuffer,
            targetTexture: targetTexture,
            stencilTexture: stencilTexture,
            elapsed: elapsed,
            watermark: watermark,
            watermarkTime: watermarkTime,
            waitsForVisualLibrary: true,
            externalTextureForSlot: externalTextureForSlot
        )
        return commandBuffer
    }

    private func encodeFrame(
        batches currentBatches: [RenderSlotBatch],
        projection: RenderProjectionConfig,
        into commandBuffer: MTLCommandBuffer,
        targetTexture: MTLTexture,
        stencilTexture: MTLTexture?,
        elapsed: Float,
        watermark: WatermarkStyle,
        watermarkTime: Double,
        waitsForVisualLibrary: Bool,
        externalTextureForSlot: ((RenderSlotBatch) -> MTLTexture?)?
    ) {
        ensureOffscreenTextures()
        guard let bufA = offscreenA, let bufB = offscreenB else { return }

        // Clear full destination target (so letterbox / pillarbox bars stay pure black on projector output).
        let clearPass = MTLRenderPassDescriptor()
        clearPass.colorAttachments[0].texture = targetTexture
        clearPass.colorAttachments[0].loadAction = .clear
        clearPass.colorAttachments[0].storeAction = .store
        clearPass.colorAttachments[0].clearColor = mode == .externalOutput
            ? MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            : MTLClearColor(red: 0.04, green: 0.045, blue: 0.06, alpha: 1)
        if let stencilTexture {
            clearPass.stencilAttachment.texture = stencilTexture
            clearPass.stencilAttachment.loadAction = .clear
            clearPass.stencilAttachment.storeAction = .store
            clearPass.stencilAttachment.clearStencil = 0
        }
        if let clearEnc = commandBuffer.makeRenderCommandEncoder(descriptor: clearPass) {
            clearEnc.endEncoding()
        }

        // Compute integer-aligned letterbox / pillarbox viewport and scissor rect inside targetTexture.
        let targetBounds = CGSize(width: targetTexture.width, height: targetTexture.height)
        let fitted = ProjectionGeometry.fittedRect(in: targetBounds, aspectRatio: projection.aspectRatio)
        guard fitted.width >= 1, fitted.height >= 1 else { return }

        let originX = max(0, min(targetTexture.width - 1, Int(fitted.minX.rounded())))
        let originY = max(0, min(targetTexture.height - 1, Int(fitted.minY.rounded())))
        let vpWidth = max(1, min(targetTexture.width - originX, Int(fitted.width.rounded())))
        let vpHeight = max(1, min(targetTexture.height - originY, Int(fitted.height.rounded())))
        let viewport = MTLViewport(
            originX: Double(originX),
            originY: Double(originY),
            width: Double(vpWidth),
            height: Double(vpHeight),
            znear: 0.0,
            zfar: 1.0
        )
        let scissor = MTLScissorRect(x: originX, y: originY, width: vpWidth, height: vpHeight)
        let renderSize = SIMD2<Float>(Float(vpWidth), Float(vpHeight))
        let markCenter = WatermarkStyle.driftCenter(at: watermarkTime)

        // Calibration test pattern replaces content inside the letterboxed projection viewport.
        if projection.showsTestPattern {
            let testPass = MTLRenderPassDescriptor()
            testPass.colorAttachments[0].texture = targetTexture
            testPass.colorAttachments[0].loadAction = .load
            testPass.colorAttachments[0].storeAction = .store
            if let enc = commandBuffer.makeRenderCommandEncoder(descriptor: testPass) {
                enc.setViewport(viewport)
                enc.setScissorRect(scissor)
                enc.setRenderPipelineState(testPatternPipeline)
                var uniforms = TestPatternUniforms(resolution: renderSize, time: elapsed)
                enc.setFragmentBytes(&uniforms, length: MemoryLayout<TestPatternUniforms>.stride, index: 0)
                enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                enc.endEncoding()
            }
            return
        }

        for batch in currentBatches {
            // 1. Obtain slot source texture (external live video texture or procedural offscreen render)
            var currentSource: MTLTexture
            var nextScratch: MTLTexture

            if let externalTex = externalTextureForSlot?(batch) {
                currentSource = externalTex
                nextScratch = bufA
            } else if batch.source.isMedia {
                // Leave the black clear (or the layer underneath) visible while media decodes or loads.
                // A calibration pattern must never flash through on a timeline cut.
                continue
            } else {
                guard encodeProceduralPass(
                    shader: batch.shader,
                    adjust: batch.adjustParams,
                    solidColor: batch.solidColor,
                    elapsed: elapsed,
                    destination: bufA,
                    commandBuffer: commandBuffer,
                    waitsForVisualLibrary: waitsForVisualLibrary
                ) else {
                    // The visual library is still compiling. Like undecoded video, the slot stays
                    // dark for these frames instead of flashing a stand-in pattern.
                    continue
                }
                currentSource = bufA
                nextScratch = bufB
            }

            // Helper that alternates between bufA and bufB without aliasing currentSource
            func nextTarget(avoiding src: MTLTexture) -> MTLTexture {
                if src === bufA { return bufB }
                return bufA
            }

            // 2. Run pre-crop FX chain on the full uncropped frame
            for stage in batch.preCropFX {
                let dst = nextTarget(avoiding: currentSource)
                encodeFXPass(
                    stage: stage,
                    elapsed: elapsed,
                    source: currentSource,
                    destination: dst,
                    commandBuffer: commandBuffer
                )
                currentSource = dst
                nextScratch = nextTarget(avoiding: currentSource)
            }

            // 3. If post-crop FX are present, materialize cropRect into [0, 1]^2 first so post-crop FX
            // operate strictly inside the cropped frame, then run post-crop FX.
            let warpCropRect: SIMD4<Float>
            if !batch.postCropFX.isEmpty {
                if !batch.isUnitCrop {
                    let dst = nextScratch
                    encodeCropPass(
                        cropRect: batch.cropRect,
                        source: currentSource,
                        destination: dst,
                        commandBuffer: commandBuffer
                    )
                    currentSource = dst
                }
                for stage in batch.postCropFX {
                    let dst = nextTarget(avoiding: currentSource)
                    encodeFXPass(
                        stage: stage,
                        elapsed: elapsed,
                        source: currentSource,
                        destination: dst,
                        commandBuffer: commandBuffer
                    )
                    currentSource = dst
                }
                warpCropRect = SIMD4<Float>(0, 0, 1, 1)
            } else {
                warpCropRect = batch.cropRect
            }

            // 4. Composite warped quads (and optional stencil masks) onto destination target
            let compositePass = MTLRenderPassDescriptor()
            compositePass.colorAttachments[0].texture = targetTexture
            compositePass.colorAttachments[0].loadAction = .load
            compositePass.colorAttachments[0].storeAction = .store
            if let stencilTexture {
                compositePass.stencilAttachment.texture = stencilTexture
                compositePass.stencilAttachment.loadAction = .clear
                compositePass.stencilAttachment.storeAction = .dontCare
                compositePass.stencilAttachment.clearStencil = 0
            }

            guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: compositePass) else {
                continue
            }
            enc.setViewport(viewport)
            enc.setScissorRect(scissor)

            let useMask = !batch.maskQuads.isEmpty && stencilTexture != nil
            if useMask {
                enc.setDepthStencilState(stencilWriteState)
                enc.setStencilReferenceValue(1)
                for maskQuad in batch.maskQuads {
                    var uniforms = WarpUniforms(
                        homographyInverse: maskQuad.homographyInverse,
                        renderSize: renderSize,
                        shapeParams: SIMD4<Float>(maskQuad.cornerRadius, maskQuad.shapeMode, 0, 0),
                        cornerMask: maskQuad.cornerMask
                    )
                    if !maskQuad.meshVertices.isEmpty {
                        enc.setRenderPipelineState(meshMaskWritePipeline)
                        drawMeshVertices(maskQuad.meshVertices, uniforms: &uniforms, encoder: enc)
                    } else {
                        enc.setRenderPipelineState(maskWritePipeline)
                        enc.setFragmentBytes(&uniforms, length: MemoryLayout<WarpUniforms>.stride, index: 0)
                        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    }
                }
            }

            if useMask {
                enc.setDepthStencilState(batch.maskInverse ? stencilKeepOutsideState : stencilKeepInsideState)
                enc.setStencilReferenceValue(1)
            } else {
                enc.setDepthStencilState(stencilDisabledState)
            }
            enc.setFragmentTexture(currentSource, index: 0)
            enc.setFragmentTexture(markTexture, index: 1)

            for quad in batch.quads {
                var mark = WatermarkUniforms.off
                if watermark.isEnabled {
                    if let plan = cutoutPlan(for: quad, renderSize: renderSize, sizeFraction: watermark.sizeFraction) {
                        mark = watermark.uniforms(plan: plan, time: watermarkTime, markTexels: Float(markTexture.width))
                    } else {
                        mark = watermark.uniforms(
                            center: markCenter,
                            shapePixelSize: Self.shapePixelSize(of: quad, renderSize: renderSize),
                            markTexels: Float(markTexture.width)
                        )
                    }
                }
                enc.setFragmentBytes(&mark, length: MemoryLayout<WatermarkUniforms>.stride, index: 1)
                var uniforms = WarpUniforms(
                    homographyInverse: quad.homographyInverse,
                    cropRect: warpCropRect,
                    renderSize: renderSize,
                    opacity: batch.opacity,
                    borderGlow: batch.borderGlow,
                    tintColor: quad.isSelected
                        ? SIMD4<Float>(0.35, 0.85, 1.0, 0.08)
                        : SIMD4<Float>(0, 0, 0, 0),
                    shapeParams: SIMD4<Float>(quad.cornerRadius, quad.shapeMode, 0, 0),
                    cornerMask: quad.cornerMask
                )
                if !quad.meshVertices.isEmpty {
                    enc.setRenderPipelineState(meshWarpPipeline)
                    drawMeshVertices(quad.meshVertices, uniforms: &uniforms, encoder: enc)
                } else {
                    enc.setRenderPipelineState(warpPipeline)
                    enc.setFragmentBytes(&uniforms, length: MemoryLayout<WarpUniforms>.stride, index: 0)
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                }
            }

            enc.endEncoding()
        }
    }

    /// Renders a slot's procedural source into `destination`.
    /// Returns `false` without drawing when the visual needs a pipeline that is not built yet.
    private func encodeProceduralPass(
        shader: StarterShaderID,
        adjust: SlotAdjustParams,
        solidColor: SIMD4<Float>?,
        elapsed: Float,
        destination: MTLTexture,
        commandBuffer: MTLCommandBuffer,
        waitsForVisualLibrary: Bool
    ) -> Bool {
        let pipeline: MTLRenderPipelineState
        if solidColor == nil, shader.isLibraryVisual {
            guard let libraryPipeline = visualLibrary.pipeline(wait: waitsForVisualLibrary) else {
                return false
            }
            pipeline = libraryPipeline
        } else {
            pipeline = proceduralPipeline
        }

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = destination
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else { return false }
        enc.setRenderPipelineState(pipeline)
        let defaults = shader.parameters.map(\.defaultValue)
        let baseSpeed = defaults.indices.contains(0) ? defaults[0] : 1.0
        let baseScale = defaults.indices.contains(1) ? defaults[1] : 5.0
        let baseWarp = defaults.indices.contains(2) ? defaults[2] : 0.65
        let baseIntensity = defaults.indices.contains(3) ? defaults[3] : 1.0

        var uniforms: ProceduralUniforms
        if let solid = solidColor {
            uniforms = ProceduralUniforms(
                time: elapsed,
                shaderIndex: 999,
                resolution: SIMD2<Float>(Float(destination.width), Float(destination.height)),
                paramA: SIMD4<Float>(1, 1, 1, 1),
                paramB: solid
            )
        } else {
            uniforms = ProceduralUniforms(
                time: elapsed,
                shaderIndex: shader.shaderIndex,
                resolution: SIMD2<Float>(Float(destination.width), Float(destination.height)),
                paramA: SIMD4<Float>(
                    baseSpeed * adjust.shaderSpeedMultiplier,
                    baseScale,
                    baseWarp,
                    baseIntensity
                ),
                paramB: SIMD4<Float>(
                    Float(adjust.hue),
                    adjust.shaderSaturationMultiplier,
                    adjust.shaderScaleMultiplier,
                    adjust.shaderBrightnessMultiplier
                )
            )
        }
        enc.setFragmentBytes(&uniforms, length: MemoryLayout<ProceduralUniforms>.stride, index: 0)
        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        enc.endEncoding()
        return true
    }

    private func encodeCropPass(
        cropRect: SIMD4<Float>,
        source: MTLTexture,
        destination: MTLTexture,
        commandBuffer: MTLCommandBuffer
    ) {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = destination
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else { return }
        enc.setRenderPipelineState(cropPipeline)
        enc.setFragmentTexture(source, index: 0)
        var uniforms = CropUniforms(cropRect: cropRect)
        enc.setFragmentBytes(&uniforms, length: MemoryLayout<CropUniforms>.stride, index: 0)
        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        enc.endEncoding()
    }

    private func encodeFXPass(
        stage: RenderFXStage,
        elapsed: Float,
        source: MTLTexture,
        destination: MTLTexture,
        commandBuffer: MTLCommandBuffer
    ) {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = destination
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else { return }
        enc.setRenderPipelineState(fxPipeline)
        enc.setFragmentTexture(source, index: 0)
        var uniforms = FXUniforms(
            effectKind: stage.kind.effectCode,
            time: elapsed,
            intensity: stage.intensity,
            param1: stage.param1,
            aux: SIMD4<Float>(stage.param2, 0, 0, 0)
        )
        enc.setFragmentBytes(&uniforms, length: MemoryLayout<FXUniforms>.stride, index: 0)
        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        enc.endEncoding()
    }

    /// Watermark plan for a planar cutout shape, or `nil` for quads, circles and Coons meshes.
    /// Cached per shape until its mesh or the target size changes.
    private func cutoutPlan(
        for quad: RenderQuadCommand,
        renderSize: SIMD2<Float>,
        sizeFraction: Float
    ) -> CutoutWatermarkPlan? {
        guard let first = quad.meshVertices.first, first.shape.y > 0.5 else { return nil }
        cutoutPlanLock.lock()
        defer { cutoutPlanLock.unlock() }
        if let cached = cutoutPlans[quad.warpID],
           cached.renderSize == renderSize,
           cached.sizeFraction == sizeFraction,
           cached.vertices == quad.meshVertices {
            return cached.plan
        }
        let plan = CutoutWatermarkPlan(vertices: quad.meshVertices, renderSize: renderSize, sizeFraction: sizeFraction)
        if cutoutPlans.count > 256 { cutoutPlans.removeAll() }
        cutoutPlans[quad.warpID] = CachedCutoutPlan(
            vertices: quad.meshVertices,
            renderSize: renderSize,
            sizeFraction: sizeFraction,
            plan: plan
        )
        return plan
    }

    /// Size of a shape's bounding box on the target, in pixels. Fill-view and source-preview
    /// quads use the identity homography, so they cover the whole viewport.
    static func shapePixelSize(of quad: RenderQuadCommand, renderSize: SIMD2<Float>) -> SIMD2<Float> {
        var lo = SIMD2<Float>(repeating: .greatestFiniteMagnitude)
        var hi = SIMD2<Float>(repeating: -.greatestFiniteMagnitude)
        if !quad.meshVertices.isEmpty {
            for vertex in quad.meshVertices {
                lo = simd_min(lo, vertex.position)
                hi = simd_max(hi, vertex.position)
            }
        } else {
            let forward = quad.homographyInverse.inverse
            for corner in 0..<4 {
                let p = forward * SIMD3<Float>(corner == 1 || corner == 2 ? 1 : 0, corner >= 2 ? 1 : 0, 1)
                guard abs(p.z) > 1e-6 else { return renderSize }
                let point = SIMD2<Float>(p.x, p.y) / p.z
                lo = simd_min(lo, point)
                hi = simd_max(hi, point)
            }
        }
        let size = (hi - lo) * renderSize
        guard size.x.isFinite, size.y.isFinite else { return renderSize }
        return size
    }

    private func drawMeshVertices(
        _ vertices: [WarpMeshVertex],
        uniforms: inout WarpUniforms,
        encoder: MTLRenderCommandEncoder
    ) {
        let byteLength = vertices.count * MemoryLayout<WarpMeshVertex>.stride
        guard byteLength > 0 else { return }
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<WarpUniforms>.stride, index: 0)
        if byteLength <= 4096 {
            vertices.withUnsafeBytes { raw in
                guard let base = raw.baseAddress else { return }
                encoder.setVertexBytes(base, length: byteLength, index: 0)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertices.count)
            }
        } else if let buffer = vertices.withUnsafeBytes({ raw -> MTLBuffer? in
            guard let base = raw.baseAddress else { return nil }
            return device.makeBuffer(bytes: base, length: byteLength, options: .storageModeShared)
        }) {
            encoder.setVertexBuffer(buffer, offset: 0, index: 0)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertices.count)
        }
    }
}
