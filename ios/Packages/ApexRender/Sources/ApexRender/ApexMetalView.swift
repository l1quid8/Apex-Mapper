#if canImport(UIKit)
import SwiftUI
import MetalKit
import ApexCore
import ApexMedia

/// SwiftUI bridge hosting a live Metal `MTKView` backed by `ApexMetalRenderer`.
public struct ApexMetalView: UIViewRepresentable {
    public let document: MappingDocument
    public let selectedWarpID: String?
    public let mode: RenderSurfaceMode
    public let videoPool: SlotVideoPlaybackPool?
    public let showsTestPattern: Bool
    public let renderClock: SharedRenderClock?
    public let syncVideoPool: Bool
    /// Free-tier watermark. Only the projector output and captured editor previews ever pass `.standard`.
    public let watermark: WatermarkStyle

    public init(
        document: MappingDocument,
        selectedWarpID: String? = nil,
        mode: RenderSurfaceMode = .editor,
        videoPool: SlotVideoPlaybackPool? = nil,
        showsTestPattern: Bool = false,
        renderClock: SharedRenderClock? = nil,
        syncVideoPool: Bool = true,
        watermark: WatermarkStyle = .off
    ) {
        self.document = document
        self.selectedWarpID = selectedWarpID
        self.mode = mode
        self.videoPool = videoPool
        self.showsTestPattern = showsTestPattern
        self.renderClock = renderClock
        self.syncVideoPool = syncVideoPool
        self.watermark = watermark
    }

    public final class Coordinator {
        var renderer: ApexMetalRenderer?
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    public func makeUIView(context: Context) -> MTKView {
        let view = MTKView()
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .stencil8
        view.framebufferOnly = true
        view.preferredFramesPerSecond = 60
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.backgroundColor = .black

        if let device = videoPool?.device ?? MTLCreateSystemDefaultDevice(),
           let renderer = ApexMetalRenderer(
               device: device,
               colorPixelFormat: view.colorPixelFormat,
               mode: mode,
               videoPool: videoPool,
               renderClock: renderClock
           ) {
            view.device = device
            view.delegate = renderer
            renderer.update(
                document: document,
                selectedWarpID: selectedWarpID,
                showsTestPattern: showsTestPattern,
                syncVideoPool: syncVideoPool,
                watermark: watermark
            )
            context.coordinator.renderer = renderer
        }
        return view
    }

    public func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.renderer?.update(
            document: document,
            selectedWarpID: selectedWarpID,
            showsTestPattern: showsTestPattern,
            syncVideoPool: syncVideoPool,
            watermark: watermark
        )
    }
}
#endif
