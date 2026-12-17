import SwiftUI
import ApexCore
import ApexRender

/// Workspace tabs in the new Focus + Map Pad shell.
enum FocusTab: String, CaseIterable, Identifiable {
    case map = "Map"
    case play = "Play"
    case show = "Show"

    var id: String { rawValue }
}

/// Top-level Focus shell hosting Map Pad, Play XY, and Show Timeline under one unified header.
struct FocusRootView: View {
    @ObservedObject var store: ProjectStore

    @State private var activeTab: FocusTab = .play
    @State private var isHUDHidden = false
    @State private var showProjectSheet = false
    @State private var showGallery = false
    @State private var showProjectorSettings = false
    @State private var showMappingDesign = false
    @State private var showGeneralSettings = false
    @State private var showBrowser = false
    @State private var addingVisual = false
    @State private var showRenameAlert = false
    @State private var renameDraft = ""
    @State private var hasSyncedInitialTab = false
    @State private var showScenes = false
    @State private var sceneThumbnails = SceneThumbnailCache()
    @State private var showSwitcher = false
    @ObservedObject private var remote = RemoteSession.shared

    var body: some View {
        ZStack {
            if isHUDHidden {
                hiddenHUDStage
            } else {
                VStack(spacing: 0) {
                    FocusHeaderView(
                        store: store,
                        activeTab: activeTab,
                        onSelectTab: selectTab,
                        onOpenProject: { showProjectSheet = true },
                        onOpenProjector: { showProjectorSettings = true },
                        onOpenTargets: { showSwitcher = true }
                    )
                    .zIndex(2)

                    if !remote.isRemote { banners }

                    Group {
                        // Remote wins over the local store, but only where the person actually is.
                        if remote.isRemote {
                            RemoteWorkspaceView(tab: activeTab)
                        } else {
                            switch activeTab {
                            case .map:
                                FocusMapWorkspaceView(
                                    store: store,
                                    onHideHUD: { isHUDHidden = true }
                                )
                            case .play:
                                FocusPlayWorkspaceView(
                                    store: store,
                                    onOpenBrowser: { adding in
                                        addingVisual = adding
                                        showBrowser = true
                                    },
                                    onOpenScenes: openScenes,
                                    onHideHUD: { isHUDHidden = true }
                                )
                            case .show:
                                VStack(spacing: 0) {
                                    showScenesStrip
                                    ShowHost(store: store) {
                                        selectTab(.play)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay {
                        if remote.isRemote, remote.isFrozen {
                            frozenOverlay
                        }
                    }

                    FocusRemoteStatusLine(remote: remote, resolution: remote.isRemote ? remote.outputLabel : store.preferences.outputResolution.rawValue)
                }
                .background(FocusTheme.Palette.obsidian.ignoresSafeArea())
            }
        }
        .environment(\.thumbnailRevision, store.mediaRevision)
        .onAppear {
            if !hasSyncedInitialTab {
                hasSyncedInitialTab = true
                syncTabFromStore()
            }
        }
        .onChange(of: store.editorMode) { _, _ in
            if !remote.isRemote && activeTab != .show {
                syncTabFromStore()
            }
        }
        .onChange(of: store.isTimelinePreviewActive) { _, isTimeline in
            if !remote.isRemote && isTimeline && activeTab != .show {
                activeTab = .show
            }
        }
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: activeTab)
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: isHUDHidden)
        .sheet(isPresented: $showProjectSheet) {
            FocusProjectSheet(
                store: store,
                onOpenGallery: {
                    showProjectSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        showGallery = true
                    }
                },
                onOpenProjector: {
                    showProjectSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        showProjectorSettings = true
                    }
                },
                onOpenMappingDesign: {
                    showProjectSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        showMappingDesign = true
                    }
                },
                onOpenGeneralSettings: {
                    showProjectSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        showGeneralSettings = true
                    }
                },
                onRename: {
                    showProjectSheet = false
                    renameDraft = store.document.name
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        showRenameAlert = true
                    }
                }
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showProjectorSettings) {
            ProjectorSettingsSheet(store: store)
        }
        .sheet(isPresented: $showMappingDesign) {
            MappingDesignSheet(store: store)
        }
        .sheet(isPresented: $showGeneralSettings) {
            GeneralSettingsSheet(store: store)
        }
        .sheet(isPresented: $showSwitcher) {
            FocusTargetSwitcher(remote: remote) {
                showSwitcher = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { showGeneralSettings = true }
            }
            .presentationDetents([.medium, .large])
        }
        .onChange(of: remote.selectedID) { _, id in
            if id == nil { syncTabFromStore() }
        }
        .fullScreenCover(isPresented: $showGallery) {
            GalleryView(store: store)
                .onDisappear {
                    if store.document.name == PresetLoader.BuiltInPreset.calibrationQuad.rawValue {
                        selectTab(.map)
                    }
                }
        }
        .sheet(isPresented: $showBrowser) {
            VisualBrowserView(store: store, adding: addingVisual)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showScenes, onDismiss: {
            if activeTab == .show && !store.isTimelinePreviewActive {
                store.enterTimelinePreview()
            }
        }) {
            ScenesSheetHost(store: store, thumbnails: sceneThumbnails) {
                showScenes = false
                if activeTab == .show {
                    if !store.isTimelinePreviewActive {
                        store.enterTimelinePreview()
                    }
                } else {
                    selectTab(.show)
                }
            }
        }
        .alert("Rename Project", isPresented: $showRenameAlert) {
            TextField("Project name", text: $renameDraft)
            Button("Cancel", role: .cancel) {}
            Button("Save") { store.renameProject(renameDraft) }
        }
    }

    // MARK: - Tab Synchronization

    private func syncTabFromStore() {
        if store.isTimelinePreviewActive {
            activeTab = .show
        } else {
            activeTab = store.editorMode == .mapping ? .map : .play
        }
    }

    private func selectTab(_ tab: FocusTab) {
        guard activeTab != tab else { return }
        if remote.isRemote { activeTab = tab; return }
        switch tab {
        case .map:
            store.exitTimelinePreview()
            store.editorMode = .mapping
            activeTab = .map
        case .play:
            store.exitTimelinePreview()
            store.editorMode = .play
            activeTab = .play
        case .show:
            store.lastOperationError = nil
            store.editorMode = .play
            if store.editingReturnTicks != nil {
                store.returnToTimeline()
            } else {
                store.enterTimelinePreview()
            }
            activeTab = .show
        }
    }

    /// Dimmed controls stay dimmed; the explanation stays at full contrast so it reads on a lit stage.
    private var frozenOverlay: some View {
        let symbol = remote.state == "watching" ? "eye" : "wifi.exclamationmark"
        let tint = remote.state == "watching" ? FocusTheme.Palette.cyanSurface : FocusTheme.Palette.amber
        let title = remote.selectedMachine.map { machine -> String in
            switch remote.state {
            case "offline": return "\(machine.name) is offline"
            case "revoked": return "Access revoked"
            case "watching": return "View only"
            case "connecting": return "Reconnecting"
            case "syncing": return "Syncing"
            default: return remote.message.isEmpty ? "Connection problem" : remote.message
            }
        } ?? "Connection problem"
        let detail = remote.state == "watching"
            ? "Another device is driving. Ask the desk for control, or switch back to this iPhone."
            : "Editing is paused. Switch targets or reconnect before editing."

        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textPrimary)
            }
            Text(detail)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                if remote.state == "watching" {
                    Button("Request control") { remote.requestControl() }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.voltInk)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(FocusTheme.Palette.volt, in: Capsule())
                        .buttonStyle(.plain)
                } else if remote.state != "revoked" && remote.state != "syncing" && remote.state != "connecting" {
                    Button("Reconnect") { remote.reconnect() }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.voltInk)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .background(FocusTheme.Palette.volt, in: Capsule())
                        .buttonStyle(.plain)
                }
                Button("This iPhone") { remote.select(nil) }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textPrimary)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 36)
                    .background(FocusTheme.Palette.navPill, in: Capsule())
                    .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))
                    .buttonStyle(.plain)
            }
            .padding(.top, 2)
        }
        .padding(16)
        .background(FocusTheme.Palette.deckCard.opacity(0.97), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(tint.opacity(0.42), lineWidth: 1)
        )
        .padding(.horizontal, 24)
        .accessibilityElement(children: .contain)
    }

    private func openScenes() {
        if store.isPlaying {
            store.pause()
        }
        showScenes = true
    }

    private var showScenesStrip: some View {
        let activeName = store.activeScene?.name ?? "Scene 1"
        let sceneCount = store.scenes.count
        return HStack(spacing: 8) {
            Button(action: openScenes) {
                HStack(spacing: 6) {
                    Image(systemName: "film.stack")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.voltSurface)
                    Text(sceneCount > 1 ? "\(activeName) · \(sceneCount) scenes" : activeName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(FocusTheme.Palette.textMuted)
                }
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(FocusTheme.Palette.navPill, in: Capsule())
                .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Scenes, \(activeName)")
            .accessibilityHint("Capture, recall, rename, duplicate, or delete scenes")

            Spacer(minLength: 4)

            Button {
                _ = store.captureScene()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                    Text("New Scene")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(FocusTheme.Palette.voltInk)
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(FocusTheme.Palette.volt, in: Capsule())
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel("Capture current visuals as a new scene")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(FocusTheme.Palette.obsidian)
    }

    // MARK: - Hidden HUD Fullscreen Stage

    private var hiddenHUDStage: some View {
        ZStack(alignment: .top) {
            ApexTheme.Palette.stage.ignoresSafeArea()
            ApexMetalView(
                document: store.presentationDocument,
                selectedWarpID: nil,
                mode: .externalOutput,
                videoPool: store.videoPool,
                showsTestPattern: store.showsTestPattern,
                renderClock: store.renderClock,
                syncVideoPool: false,
                watermark: store.previewWatermark
            )
            .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(false)

            Text("Tap anywhere to restore controls")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.stageWash(0.65))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(ApexTheme.Palette.shade(0.65), in: Capsule())
                .overlay(Capsule().stroke(ApexTheme.Palette.stageWash(0.14), lineWidth: 1))
                .padding(.top, 12)
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isHUDHidden = false
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Fullscreen projection preview. Tap to restore controls.")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Banners

    @ViewBuilder
    private var banners: some View {
        let hasMissingMedia = !store.missingMediaInputs.isEmpty && !store.missingMediaBannerDismissed
        let showReturnToTimeline = store.editingReturnTicks != nil && activeTab != .show
        let hasAny = store.isExternalDisplayConnected || store.statusMessage != nil || hasMissingMedia || showReturnToTimeline

        if hasAny {
            VStack(spacing: ApexTheme.Space.xs) {
                if showReturnToTimeline {
                    HStack(spacing: 8) {
                        Image(systemName: "film.stack")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(FocusTheme.Palette.voltSurface)
                        Text("Editing timeline scene")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(FocusTheme.Palette.textPrimary)
                        Spacer(minLength: 4)
                        Button("Return to Show") {
                            selectTab(.show)
                        }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(FocusTheme.Palette.voltInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(FocusTheme.Palette.volt, in: Capsule())
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(FocusTheme.Palette.voltSurface.opacity(0.32), lineWidth: 1)
                    )
                }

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
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
        }
    }

    private var missingMediaBanner: some View {
        let names = store.missingMediaInputs.map(\.name).joined(separator: ", ")
        return HStack(spacing: ApexTheme.Space.s) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FocusTheme.Palette.crimson)
            Text("Missing media: \(names)")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textPrimary)
                .lineLimit(2)
            Spacer(minLength: 4)
            Button("Replace") {
                store.selectFirstMissingMediaSlot()
                addingVisual = false
                showBrowser = true
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(FocusTheme.Palette.voltInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(FocusTheme.Palette.volt, in: Capsule())
            .buttonStyle(.plain)

            Button {
                store.dismissMissingMediaBanner()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss missing video warning")
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(FocusTheme.Palette.crimson.opacity(0.42), lineWidth: 1)
        )
    }
}

// MARK: - Focus Header Bar (`[Apex Mark]  [ Map | Play | Show ]  [Projector]`)

struct FocusHeaderView: View {
    @ObservedObject var store: ProjectStore
    @ObservedObject private var remote = RemoteSession.shared
    let activeTab: FocusTab
    let onSelectTab: (FocusTab) -> Void
    let onOpenProject: () -> Void
    let onOpenProjector: () -> Void
    let onOpenTargets: () -> Void

    /// Body is the native 44; the extra 10 is the moulded lobe under Play.
    private let lobeDrop: CGFloat = 10
    private let pillWidth: CGFloat = 210

    private var lobeTint: Color {
        if remote.isFrozen && remote.state != "watching" { return FocusTheme.Palette.amber }
        return remote.isRemote ? FocusTheme.Palette.cyan : FocusTheme.Palette.textMuted
    }

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onOpenProject) {
                BrandMark(size: 36)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel("Project and settings")
            .accessibilityHint("Open gallery, project settings, and interface switch")

            Spacer(minLength: 4)

            ZStack(alignment: .top) {
                FocusNavShell(drop: lobeDrop)
                    .fill(FocusTheme.Palette.lobe)
                FocusNavShell(drop: lobeDrop)
                    .stroke(FocusTheme.Palette.hairline, lineWidth: 1)
                if remote.isRemote {
                    FocusNavShell(drop: lobeDrop)
                        .stroke(lobeTint, lineWidth: 1.5)
                        .mask(Rectangle().frame(width: 68, height: 14).offset(y: 22))
                        .shadow(color: lobeTint.opacity(0.55), radius: 4)
                        .allowsHitTesting(false)
                }

                HStack(spacing: 2) {
                    ForEach(FocusTab.allCases) { tab in
                        let isSelected = tab == activeTab
                        Button {
                            onSelectTab(tab)
                        } label: {
                            Text(tab.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(isSelected ? FocusTheme.Palette.voltInk : FocusTheme.Palette.textSecondary)
                                .frame(minWidth: 66, minHeight: 36)
                                .background(
                                    isSelected ? FocusTheme.Palette.volt : Color.clear,
                                    in: Capsule()
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tab.rawValue)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(4)

                // Starts exactly where the tab row ends (44), so it can never steal a Play tap.
                Button(action: onOpenTargets) {
                    FocusLobeChevron(tint: lobeTint, glow: remote.isRemote)
                        .frame(width: 68, height: 20, alignment: .top)
                        .padding(.top, 2)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(y: 44)
                .accessibilityLabel(targetLabel)
                .accessibilityHint("Switch between this iPhone and a paired machine")
            }
            .frame(width: pillWidth, height: 44 + lobeDrop)

            Spacer(minLength: 4)

            Button(action: onOpenProjector) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "videoprojector.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(store.isExternalDisplayConnected ? FocusTheme.Palette.textPrimary : FocusTheme.Palette.textSecondary)
                        .frame(width: 44, height: 44)
                    Circle()
                        .fill(store.isExternalDisplayConnected ? FocusTheme.Palette.cyan : Color(white: 0.48))
                        .frame(width: 8, height: 8)
                        .offset(x: -7, y: 8)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel(
                store.isExternalDisplayConnected
                    ? "Projector connected, open projector settings"
                    : "Projector offline, open projector settings"
            )
        }
        .padding(.horizontal, 10)
        .padding(.top, 4)
        .frame(height: 58, alignment: .top)
        .background(FocusTheme.Palette.obsidian.ignoresSafeArea(edges: .top))
    }

    private var targetLabel: String {
        if let machine = remote.selectedMachine {
            switch remote.state {
            case "offline": return "Control target, \(machine.name) offline"
            case "revoked": return "Control target, access revoked"
            case "watching": return "Control target, \(machine.name), view only"
            default: return "Control target, \(machine.name)"
            }
        }
        return "Control target, this iPhone"
    }
}

// MARK: - Project & Settings Sheet (opened from top-left Apex mark)

private struct FocusProjectSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    let onOpenGallery: () -> Void
    let onOpenProjector: () -> Void
    let onOpenMappingDesign: () -> Void
    let onOpenGeneralSettings: () -> Void
    let onRename: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // Project header + rename
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.document.name)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(ApexTheme.Palette.ink)
                                .lineLimit(1)
                            let surfaceCount = store.document.mapping.warpViews.count
                            let layerCount = store.document.play.slots.count
                            Text("\(surfaceCount) \(surfaceCount == 1 ? "surface" : "surfaces") · \(layerCount) \(layerCount == 1 ? "visual layer" : "visual layers")")
                                .font(.system(size: 13))
                                .foregroundStyle(FocusTheme.Palette.textSecondary)
                        }
                        Spacer()
                        Button("Rename", action: onRename)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .padding(.horizontal, 12)
                            .frame(height: 36)
                            .background(FocusTheme.Palette.chip, in: Capsule())
                            .buttonStyle(.plain)
                    }
                    .padding(14)
                    .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Primary navigation actions
                    VStack(spacing: 8) {
                        actionButton("Projects & Presets Gallery", systemImage: "square.grid.2x2", prominent: true, action: onOpenGallery)
                        actionButton(
                            store.isExternalDisplayConnected ? "Projector Connected" : "Projector Output Settings",
                            systemImage: "videoprojector.fill",
                            prominent: false,
                            action: onOpenProjector
                        )
                        actionButton("Mapping Style", systemImage: "squareshape.controlhandles.on.squareshape.controlhandles", prominent: false, action: onOpenMappingDesign)
                        actionButton("General Settings", systemImage: "slider.horizontal.3", prominent: false, action: onOpenGeneralSettings)
                    }

                    // Quick toggles
                    VStack(spacing: 0) {
                        quickToggle("Show Frame Border", isOn: $store.preferences.showBorder)
                        Divider().overlay(FocusTheme.Palette.hairline)
                        quickToggle("Snap Corners", isOn: $store.isSnappingEnabled)
                    }
                    .background(FocusTheme.Palette.navPill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Direct temporary Classic v1.0 fallback toggle
                    Button {
                        dismiss()
                        store.setInterfaceStyle(.classic)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.uturn.backward.circle")
                                .font(.system(size: 17, weight: .medium))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Switch to Classic v1.0 UI")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Reverts immediately without losing your project.")
                                    .font(.system(size: 12))
                                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                            }
                            Spacer()
                        }
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .padding(14)
                        .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(ApexPressStyle())

                    BrandFooter()
                }
                .padding(16)
            }
            .background(FocusTheme.Palette.obsidian.ignoresSafeArea())
            .navigationTitle("Apex Mapper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 32, height: 32)
                            .background(FocusTheme.Palette.chip, in: Circle())
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
    }

    private func actionButton(_ title: String, systemImage: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .opacity(0.65)
            }
            .foregroundStyle(prominent ? FocusTheme.Palette.voltInk : ApexTheme.Palette.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(
                prominent ? FocusTheme.Palette.volt : FocusTheme.Palette.navPill,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
        .buttonStyle(ApexPressStyle())
    }

    private func quickToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.ink)
        }
        .tint(FocusTheme.Palette.volt)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}
