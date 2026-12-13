import SwiftUI
import ApexRender

/// Clean fullscreen projection output rendered on an external HDMI / AirPlay display scene.
struct ExternalProjectionView: View {
    @ObservedObject var store: ProjectStore

    var body: some View {
        ApexMetalView(
            document: store.document,
            selectedWarpID: nil,
            mode: .externalOutput,
            videoPool: store.videoPool,
            showsTestPattern: store.showsTestPattern
        )
        .ignoresSafeArea()
        .background(Color.black)
    }
}
