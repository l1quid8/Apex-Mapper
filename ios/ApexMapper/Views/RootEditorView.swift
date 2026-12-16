import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia

/// Studio shell matching Lazy Lighting v4.3 top chrome across Map, Play, and Timeline:
/// - Map:      `[Home] [Gear]` ... `[OutputPill] [Play > white pill]`
/// - Play:     `[Home] [Gear]` ... `[Scene 1 pill]` ... `[OutputPill] [Map > white pill]`
/// - Timeline: `[✕ Close]` ... `Timeline` ... `[OutputPill]`
struct RootEditorView: View {
    @ObservedObject var store: ProjectStore

    @Environment(\.scenePhase) private var scenePhase
    @State private var showProjectorSettings = false
    @State private var showGallery = false
    @State private var showBrowser = false
    @State private var showSettingsPopover = false
    @State private var showMappingDesign = false
    @State private var showGeneralSettings = false
    @State private var showRenameAlert = false
    @State private var renameDraft = ""
    @State private var timeline = false
    @State private var addingVisual = false
    @State private var splashFinished = false

    private var isPlay: Bool { store.editorMode == .play }

    var body: some View {
        ZStack {
            Group {
                if store.preferences.interfaceStyle == .focus {
                    FocusRootView(store: store)
                } else {
                    classicBody
                }
            }
            .accessibilityHidden(!splashFinished)

            if !splashFinished {
                LaunchSplashView(animate: !store.preferences.disableAppAnimations) {
                    splashFinished = true
                }
                .zIndex(1)
                .transition(.identity)
            }
        }
        // Paywall covers Classic and Focus alike. The banner pill is the only part that takes touches.
        .overlay(alignment: .top) {
            PaywallBanner(store: store)
                .padding(.top, 50)
        }
        // In its own window, so it shows even when raised from inside another sheet.
        .onAppear { PaywallPresenter.shared.sync(with: store) }
        .onChange(of: store.paywallReason) { _, _ in PaywallPresenter.shared.sync(with: store) }
        .preferredColorScheme(ApexTheme.colorScheme)
        .environment(\.thumbnailRevision, store.mediaRevision)
        .onChange(of: scenePhase != .background && (store.isPlaying || store.isExternalDisplayConnected),
                  initial: true) { _, keepAwake in
            UIApplication.shared.isIdleTimerDisabled = keepAwake
        }
        .onChange(of: store.preferences.interfaceStyle) { _, newStyle in
            if newStyle == .classic {
                timeline = false
            }
        }
    }

    private var classicBody: some View {
        ZStack(alignment: .topLeading) {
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

            if showSettingsPopover {
                ApexTheme.Palette.shade(0.32)
                    .ignoresSafeArea()
                    .onTapGesture { showSettingsPopover = false }

                ProjectSettingsPopover(
                    store: store,
                    onOpenProjector: { showProjectorSettings = true },
                    onOpenMappingDesign: { showMappingDesign = true },
                    onOpenGeneralSettings: { showGeneralSettings = true },
                    onRename: {
                        renameDraft = store.document.name
                        showRenameAlert = true
                    },
                    onDismiss: { showSettingsPopover = false }
                )
                .padding(.top, 54)
                .padding(.leading, 14)
                .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topLeading)))
            }
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: store.editorMode)
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.15), value: showSettingsPopover)
        .sheet(isPresented: $showProjectorSettings) {
            ProjectorSettingsSheet(store: store)
        }
        .sheet(isPresented: $showMappingDesign) {
            MappingDesignSheet(store: store)
        }
        .sheet(isPresented: $showGeneralSettings) {
            GeneralSettingsSheet(store: store)
        }
        .fullScreenCover(isPresented: $showGallery) {
            GalleryView(store: store)
        }
        .sheet(isPresented: $showBrowser) {
            VisualBrowserView(store: store, adding: addingVisual)
                .presentationDetents([.large])
        }
        .alert("Rename Project", isPresented: $showRenameAlert) {
            TextField("Project name", text: $renameDraft)
            Button("Cancel", role: .cancel) {}
            Button("Save") { store.renameProject(renameDraft) }
        }
    }

    // MARK: - Headers

    private var mapTopBar: some View {
        HStack(spacing: 4) {
            homeButton
            settingsGearButton
            if store.preferences.showProjectNameInTopBar {
                Text(store.document.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .lineLimit(1)
            }
            Spacer(minLength: ApexTheme.Space.xs)
            OutputPill(store: store) { showProjectorSettings = true }
            modePillButton("Play", accessibilityLabel: "Enter Play mode") {
                store.editorMode = .play
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
    }

    private var playHeader: some View {
        ZStack {
            HStack(spacing: 4) {
                homeButton
                settingsGearButton
                Spacer(minLength: 0)
                OutputPill(store: store) { showProjectorSettings = true }
                modePillButton("Map", accessibilityLabel: "Return to Map") {
                    store.editorMode = .mapping
                }
            }

            // Centered `Scene 1` pill matching Lazy Lighting Play top bar
            ShowSceneChipButton(store: store) {
                openTimeline()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
    }

    private var timelineHeader: some View {
        ZStack {
            HStack {
                Button {
                    store.exitTimelinePreview()
                    timeline = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .frame(width: 36, height: 36)
                        .background(ApexTheme.Palette.panel, in: Circle())
                        .overlay(Circle().stroke(ApexTheme.Palette.wash(0.14), lineWidth: 1))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(ApexPressStyle())
                .accessibilityLabel("Return to visuals")

                Spacer()
                OutputPill(store: store) { showProjectorSettings = true }
            }

            Text("Timeline")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.ink)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
    }

    private var homeButton: some View {
        Button {
            showSettingsPopover = false
            showGallery = true
        } label: {
            Image(systemName: "house.fill")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.ink)
                .frame(width: 40, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Open project gallery")
    }

    private var settingsGearButton: some View {
        Button {
            showSettingsPopover.toggle()
        } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.ink)
                .frame(width: 40, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel(store.document.name)
        .accessibilityHint("Project settings, mapping style, and general preferences")
    }

    private func modePillButton(_ title: String, accessibilityLabel: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Text(title)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(ApexTheme.Palette.onInverse)
            .frame(width: 74, height: 34)
            .background(ApexTheme.Palette.inverseFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .frame(height: 44)
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel(accessibilityLabel)
    }

    private func openTimeline() {
        store.lastOperationError = nil
        if store.editingReturnTicks != nil {
            store.returnToTimeline()
        } else {
            store.enterTimelinePreview()
        }
        timeline = true
    }

    // MARK: - Banners

    @ViewBuilder
    private var banners: some View {
        let hasMissingMedia = !store.missingMediaInputs.isEmpty && !store.missingMediaBannerDismissed
        let hasAny = store.isExternalDisplayConnected || store.statusMessage != nil || hasMissingMedia
        VStack(spacing: ApexTheme.Space.xs) {
            if store.isExternalDisplayConnected {
                OnAirBanner(store: store) { showProjectorSettings = true }
            }
            if hasMissingMedia {
                missingMediaBanner
            }
            if let message = store.statusMessage {
                StatusBanner(message: message) { store.dismissStatusMessage() }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.bottom, hasAny ? ApexTheme.Space.s : 0)
    }

    /// Explicit Replace (targeting the missing slot) + real Dismiss button (fixes @gayble review follow-up).
    private var missingMediaBanner: some View {
        let names = store.missingMediaInputs.map(\.name).joined(separator: ", ")
        return HStack(spacing: ApexTheme.Space.s) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.destructive)
            Text("Missing media: \(names)")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(2)
            Spacer(minLength: 4)
            Button("Replace") {
                store.selectFirstMissingMediaSlot()
                addingVisual = false
                showBrowser = true
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ApexTheme.Palette.onAction)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(ApexTheme.Palette.action, in: Capsule())
            .buttonStyle(.plain)

            Button {
                store.dismissMissingMediaBanner()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss missing video warning")
        }
        .padding(.leading, ApexTheme.Space.m)
        .padding(.trailing, 4)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                .stroke(ApexTheme.Palette.destructive.opacity(0.4), lineWidth: 1)
        )
    }
}
