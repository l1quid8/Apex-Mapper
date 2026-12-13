import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia

/// Studio shell. Owns the top bar, mode switching, banners, sheets and file import/export,
/// and lays out a stage plus an inspector (stacked in portrait, 320 pt inspector on the right
/// in landscape). Map and Play bodies are MapWorkspaceView / PlayWorkspaceView.
struct RootEditorView: View {
    @ObservedObject var store: ProjectStore

    @Environment(\.scenePhase) private var scenePhase
    @State private var showProjectorSettings = false
    @State private var showGallery = false
    @State private var showBrowser = false
    @State private var timeline = false
    @State private var addingVisual = false

    private var isPlay: Bool { store.editorMode == .play }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if timeline { timelineHeader } else if isPlay { playHeader } else { mapTopBar }
            }
            .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .top))

            banners

            Group {
                if timeline {
                    ShowHost(store: store) { timeline = false }
                } else if isPlay {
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
        .onChange(of: scenePhase != .background && (store.isPlaying || store.isExternalDisplayConnected),
                  initial: true) { _, keepAwake in
            UIApplication.shared.isIdleTimerDisabled = keepAwake
        }
        .animation(.easeInOut(duration: 0.2), value: store.editorMode)
        .sheet(isPresented: $showProjectorSettings) {
            ProjectorSettingsSheet(store: store)
        }
        .fullScreenCover(isPresented: $showGallery) {
            GalleryView(store: store)
        }
        .sheet(isPresented: $showBrowser) {
            VisualBrowserView(store: store, adding: addingVisual)
                .presentationDetents([.large])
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
        HStack(spacing: 2) {
            Button {
                store.lastOperationError = nil
                if store.editingReturnTicks != nil { store.returnToTimeline() }
                else { store.enterTimelinePreview() }
                timeline = true
            } label: {
                Image(systemName: store.editingReturnTicks == nil ? "film" : "arrow.uturn.left.circle.fill")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(store.editingReturnTicks == nil ? "Timeline" : "Back to Timeline")
            projectButton
                .frame(maxWidth: 110)
            ShowSceneChipButton(store: store)
                .frame(maxWidth: 100)
                .layoutPriority(2)
            Spacer(minLength: 0)
            OutputPill(store: store) { showProjectorSettings = true }
            Button { store.editorMode = .mapping } label: {
                Image(systemName: "cube.fill")
                    .frame(width: 38, height: 38)
                    .background(ApexTheme.Palette.action, in: Circle())
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Return to Map")
        }
        .buttonStyle(.plain)
        .padding(.leading, 6)
        .padding(.trailing, 12)
        .padding(.vertical, 2)
    }

    private var timelineHeader: some View {
        HStack(spacing: 6) {
            Button {
                store.exitTimelinePreview()
                timeline = false
            } label: {
                Label("Play", systemImage: "chevron.left").frame(height: 44)
            }
            .accessibilityLabel("Return to visuals")
            Spacer()
            Text("Timeline").font(.headline)
            Spacer()
            OutputPill(store: store) { showProjectorSettings = true }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    /// Project name button. Opens the gallery (presets, import and export .mapping.json).
    private var projectButton: some View {
        Button {
            showGallery = true
        } label: {
            HStack(spacing: 6) {
                if !isPlay {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(.white)
                        .padding(.trailing, 6)
                }
                Text(store.document.name)
                    .font(.system(size: 15, weight: .semibold))
                    .minimumScaleFactor(0.78)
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
        let hasMissingMedia = !store.missingMediaInputs.isEmpty
        let hasAny = store.isExternalDisplayConnected || store.statusMessage != nil || hasMissingMedia
        VStack(spacing: ApexTheme.Space.xs) {
            if store.isExternalDisplayConnected {
                OnAirBanner(store: store) { showProjectorSettings = true }
            }
            if hasMissingMedia {
                let names = store.missingMediaInputs.map(\.name).joined(separator: ", ")
                StatusBanner(message: "Missing video file: \(names). Replace visual to restore playback.") {
                    showBrowser = true
                }
            }
            if let message = store.statusMessage {
                StatusBanner(message: message) { store.dismissStatusMessage() }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.bottom, hasAny ? ApexTheme.Space.s : 0)
    }
}
