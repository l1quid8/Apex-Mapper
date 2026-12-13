import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia

/// Studio shell. Owns the top bar, mode switching, banners, sheets and file import/export,
/// and lays out a stage plus an inspector (stacked in portrait, 320 pt inspector on the right
/// in landscape). Map and Play bodies are MapWorkspaceView / PlayWorkspaceView.
struct RootEditorView: View {
    @ObservedObject var store: ProjectStore

    @State private var showProjectorSettings = false
    @State private var showGallery = false
    @State private var showBrowser = false
    @State private var addingVisual = false

    private var isPlay: Bool { store.editorMode == .play }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if isPlay { playHeader } else { mapTopBar }
            }
            .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .top))

            banners

            Group {
                if isPlay {
                    PlayWorkspaceView(store: store) { adding in
                        addingVisual = adding
                        showBrowser = true
                    }
                } else {
                    MapWorkspaceView(store: store)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.2), value: store.editorMode)
        .sheet(isPresented: $showProjectorSettings) {
            ProjectorSettingsSheet(store: store)
        }
        .fullScreenCover(isPresented: $showGallery) {
            GalleryView(store: store)
        }
        .fullScreenCover(isPresented: $showBrowser) {
            VisualBrowserView(store: store, adding: addingVisual)
        }
    }

    // MARK: - Headers

    private var mapTopBar: some View {
        HStack(spacing: ApexTheme.Space.s) {
            projectButton
            Spacer(minLength: ApexTheme.Space.xs)
            OutputPill(store: store) { showProjectorSettings = true }
            Button {
                store.editorMode = .play
            } label: {
                HStack(spacing: 9) {
                    Text("Play")
                    Image(systemName: "chevron.right")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 74, height: 36)
                .background(.white, in: RoundedRectangle(cornerRadius: 10))
                .frame(height: 44)
            }
            .accessibilityLabel("Enter Play mode")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 2)
    }

    private var playHeader: some View {
        HStack(spacing: ApexTheme.Space.s) {
            ApexButton("Map", systemImage: "chevron.left", style: .quiet) {
                store.editorMode = .mapping
            }
            .accessibilityLabel("Return to Map")

            // Scene chip + Timeline bind here once Carbon's show store API lands
            // (SceneChip / ScenesSheet / ShowTimelineView in Views/Show).

            Spacer(minLength: ApexTheme.Space.xs)

            OutputPill(store: store) { showProjectorSettings = true }
            ApexIconButton(
                systemImage: "arrow.uturn.backward",
                accessibilityLabel: "Undo",
                isEnabled: store.canUndo
            ) {
                store.undo()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 2)
    }

    /// Project name button. Opens the gallery (presets, import and export .mapping.json).
    private var projectButton: some View {
        Button {
            showGallery = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(.white)
                    .padding(.trailing, 8)
                Text(store.document.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            .padding(.horizontal, 3)
            .frame(minHeight: ApexTheme.minTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .layoutPriority(1)
        .accessibilityLabel("Open project gallery")
        .accessibilityHint("Presets, import and export")
    }

    // MARK: - Banners

    @ViewBuilder
    private var banners: some View {
        VStack(spacing: ApexTheme.Space.xs) {
            if store.isExternalDisplayConnected {
                OnAirBanner(store: store) { showProjectorSettings = true }
            }
            if let message = store.statusMessage {
                StatusBanner(message: message) { store.dismissStatusMessage() }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.bottom, (store.isExternalDisplayConnected || store.statusMessage != nil) ? ApexTheme.Space.s : 0)
    }
}
