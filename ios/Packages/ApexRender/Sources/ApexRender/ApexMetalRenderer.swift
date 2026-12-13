import Foundation
import Metal
import MetalKit
import simd
import ApexCore
import ApexMedia

/// Metal `MTKViewDelegate` renderer for Apex Mapper.
///
/// Pipeline per frame:
/// 1. For each slot batch (back-to-front), render its active visual into a reusable offscreen texture.
/// 2. If the slot defines `maskWarpIDs`, rasterize those mask quads into the stencil buffer.
/// 3. Warp each targeted quad via its CPU-solved 3x3 inverse homography matrix (`WarpUniforms`).
public final class ApexMetalRenderer: NSObject, MTKViewDelegate {
    public let device: MTLDevice
    public let mode: RenderSurfaceMode

    private let commandQueue: MTLCommandQueue
    private let proceduralPipeline: MTLRenderPipelineState
    private let warpPipeline: MTLRenderPipelineState
    private let maskWritePipeline: MTLRenderPipelineState
    private let stencilDisabledState: MTLDepthStencilState
    private let stencilWriteState: MTLDepthStencilState
    private let stencilKeepInsideState: MTLDepthStencilState
    private let stencilKeepOutsideState: MTLDepthStencilState

    private var offscreenTexture: MTLTexture?
    private let offscreenSize = SIMD2<Int>(512, 512)
    private let startTime = CACurrentMediaTime()

    private let stateLock = NSLock()
    private var batches: [RenderSlotBatch] = []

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

    public init?(device: MTLDevice, colorPixelFormat: MTLPixelFormat = .bgra8Unorm, mode: RenderSurfaceMode = .editor) {
        self.device = device
        self.mode = mode
        guard let queue = device.makeCommandQueue() else { return nil }
        self.commandQueue = queue

        do {
            let library = try Self.makeShaderLibrary(device: device)
            guard let vertexFn = library.makeFunction(name: "apex_fullscreen_vertex"),
                  let proceduralFn = library.makeFunction(name: "apex_procedural_fragment"),
                  let warpFn = library.makeFunction(name: "apex_quad_warp_fragment"),
                  let maskFn = library.makeFunction(name: "apex_quad_mask_fragment") else {
                return nil
            }

            // Offscreen procedural visual pipeline
            let procDesc = MTLRenderPipelineDescriptor()
            procDesc.vertexFunction = vertexFn
            procDesc.fragmentFunction = proceduralFn
            procDesc.colorAttachments[0].pixelFormat = .bgra8Unorm
            self.proceduralPipeline = try device.makeRenderPipelineState(descriptor: procDesc)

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

            // Mask stencil-only pipeline
            let maskDesc = MTLRenderPipelineDescriptor()
            maskDesc.vertexFunction = vertexFn
            maskDesc.fragmentFunction = maskFn
            maskDesc.colorAttachments[0].pixelFormat = colorPixelFormat
            maskDesc.colorAttachments[0].writeMask = []
            maskDesc.stencilAttachmentPixelFormat = .stencil8
            self.maskWritePipeline = try device.makeRenderPipelineState(descriptor: maskDesc)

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
        } catch {
            return nil
        }

        super.init()
        ensureOffscreenTexture()
    }

    public func update(document: MappingDocument, selectedWarpID: String? = nil) {
        let compiled = RenderSceneBuilder.buildBatches(
            document: document,
            selectedWarpID: mode == .editor ? selectedWarpID : nil
        )
        stateLock.lock()
        batches = compiled
        stateLock.unlock()
    }

    private func ensureOffscreenTexture() {
        if offscreenTexture != nil { return }
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm,
            width: offscreenSize.x,
            height: offscreenSize.y,
            mipmapped: false
        )
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .private
        offscreenTexture = device.makeTexture(descriptor: desc)
    }

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        // Homography operates in normalized [0, 1] UV coordinates, so resize needs no rebuild.
    }

    public func draw(in view: MTKView) {
        ensureOffscreenTexture()
        guard let drawable = view.currentDrawable,
              let passDesc = view.currentRenderPassDescriptor,
              let offscreen = offscreenTexture,
              let commandBuffer = commandQueue.makeCommandBuffer() else {
            return
        }

        stateLock.lock()
        let currentBatches = batches
        stateLock.unlock()

        let elapsed = Float(CACurrentMediaTime() - startTime)
        let renderSize = SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height))

        // Clear the destination drawable first
        let clearPass = MTLRenderPassDescriptor()
        clearPass.colorAttachments[0].texture = drawable.texture
        clearPass.colorAttachments[0].loadAction = .clear
        clearPass.colorAttachments[0].storeAction = .store
        clearPass.colorAttachments[0].clearColor = mode == .externalOutput
            ? MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            : MTLClearColor(red: 0.04, green: 0.045, blue: 0.06, alpha: 1)
        if let stencilTex = passDesc.stencilAttachment.texture {
            clearPass.stencilAttachment.texture = stencilTex
            clearPass.stencilAttachment.loadAction = .clear
            clearPass.stencilAttachment.storeAction = .store
            clearPass.stencilAttachment.clearStencil = 0
        }
        if let clearEnc = commandBuffer.makeRenderCommandEncoder(descriptor: clearPass) {
            clearEnc.endEncoding()
        }

        for batch in currentBatches {
            // 1. Render this slot's procedural visual to the offscreen texture
            let procPass = MTLRenderPassDescriptor()
            procPass.colorAttachments[0].texture = offscreen
            procPass.colorAttachments[0].loadAction = .dontCare
            procPass.colorAttachments[0].storeAction = .store

            if let procEnc = commandBuffer.makeRenderCommandEncoder(descriptor: procPass) {
                procEnc.setRenderPipelineState(proceduralPipeline)
                let defaults = batch.shader.parameters.map(\.defaultValue)
                var uniforms = ProceduralUniforms(
                    time: elapsed,
                    shaderIndex: batch.shader.shaderIndex,
                    resolution: SIMD2<Float>(Float(offscreenSize.x), Float(offscreenSize.y)),
                    paramA: SIMD4<Float>(
                        defaults.indices.contains(0) ? defaults[0] : 1.0,
                        defaults.indices.contains(1) ? defaults[1] : 5.0,
                        defaults.indices.contains(2) ? defaults[2] : 0.65,
                        defaults.indices.contains(3) ? defaults[3] : 1.0
                    )
                )
                procEnc.setFragmentBytes(&uniforms, length: MemoryLayout<ProceduralUniforms>.stride, index: 0)
                procEnc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                procEnc.endEncoding()
            }

            // 2. Composite this slot's warped quads (and optional mask quads) onto the drawable
            let compositePass = MTLRenderPassDescriptor()
            compositePass.colorAttachments[0].texture = drawable.texture
            compositePass.colorAttachments[0].loadAction = .load
            compositePass.colorAttachments[0].storeAction = .store
            if let stencilTex = passDesc.stencilAttachment.texture {
                compositePass.stencilAttachment.texture = stencilTex
                compositePass.stencilAttachment.loadAction = .clear
                compositePass.stencilAttachment.storeAction = .dontCare
                compositePass.stencilAttachment.clearStencil = 0
            }

            guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: compositePass) else {
                continue
            }

            let useMask = !batch.maskQuads.isEmpty && passDesc.stencilAttachment.texture != nil
            if useMask {
                enc.setRenderPipelineState(maskWritePipeline)
                enc.setDepthStencilState(stencilWriteState)
                enc.setStencilReferenceValue(1)
                for maskQuad in batch.maskQuads {
                    var uniforms = WarpUniforms(
                        homographyInverse: maskQuad.homographyInverse,
                        renderSize: renderSize
                    )
                    enc.setFragmentBytes(&uniforms, length: MemoryLayout<WarpUniforms>.stride, index: 0)
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                }
            }

            enc.setRenderPipelineState(warpPipeline)
            if useMask {
                enc.setDepthStencilState(batch.maskInverse ? stencilKeepOutsideState : stencilKeepInsideState)
                enc.setStencilReferenceValue(1)
            } else {
                enc.setDepthStencilState(stencilDisabledState)
            }
            enc.setFragmentTexture(offscreen, index: 0)

            for quad in batch.quads {
                var uniforms = WarpUniforms(
                    homographyInverse: quad.homographyInverse,
                    cropRect: batch.cropRect,
                    renderSize: renderSize,
                    opacity: batch.opacity,
                    borderGlow: batch.borderGlow,
                    tintColor: quad.isSelected
                        ? SIMD4<Float>(0.35, 0.85, 1.0, 0.08)
                        : SIMD4<Float>(0, 0, 0, 0)
                )
                enc.setFragmentBytes(&uniforms, length: MemoryLayout<WarpUniforms>.stride, index: 0)
                enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
            }

            enc.endEncoding()
        }

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
