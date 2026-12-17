import SwiftUI
import ApexRender

/// Displays the live low-latency preview stream from the paired desktop host inside the unified
/// Focus stage containers (Map, Play, Show, and Fullscreen Hide HUD). Falls back cleanly to a
/// local Metal render of the synced desktop document before the first frame arrives.
struct RemoteStagePreviewView: View {
    @ObservedObject var remote: RemoteSession
    @ObservedObject var store: ProjectStore

    var body: some View {
        ZStack {
            ApexTheme.Palette.stage
            #if canImport(UIKit)
            if let frame = remote.previewFrame {
                Image(uiImage: frame.image)
                    .resizable()
                    .interpolation(.medium)
                    .scaledToFill()
            } else {
                ApexMetalView(
                    document: store.renderedDocument,
                    selectedWarpID: nil,
                    mode: .externalOutput,
                    videoPool: nil,
                    showsTestPattern: store.showsTestPattern,
                    renderClock: store.renderClock,
                    syncVideoPool: false,
                    watermark: .off
                )
            }
            #else
            ApexMetalView(
                document: store.renderedDocument,
                selectedWarpID: nil,
                mode: .externalOutput,
                videoPool: nil,
                showsTestPattern: store.showsTestPattern,
                renderClock: store.renderClock,
                syncVideoPool: false,
                watermark: .off
            )
            #endif
        }
        .clipped()
    }
}
