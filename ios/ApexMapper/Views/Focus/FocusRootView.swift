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
                        onOpenProjector: { showProjectorSettings = true }
                    )
                    .zIndex(2)

                    banners

                    Group {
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
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(FocusTheme.Palette.obsidian.ignoresSafeArea())
            }
        }
        .preferredColorScheme(.dark)
        .environment(\.thumbnailRevision, store.mediaRevision)
        .onAppear {
            if !hasSyncedInitialTab {
                hasSyncedInitialTab = true
                syncTabFromStore()
            }
        }
        .onChange(of: store.editorMode) { _, _ in
            if activeTab != .show {
                syncTabFromStore()
            }
        }
        .onChange(of: store.isTimelinePreviewActive) { _, isTimeline in
            if isTimeline && activeTab != .show {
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
                        .foregroundStyle(FocusTheme.Palette.volt)
                    Text(sceneCount > 1 ? "\(activeName) · \(sceneCount) scenes" : activeName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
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
            Color.black.ignoresSafeArea()
            ApexMetalView(
                document: store.presentationDocument,
                selectedWarpID: nil,
                mode: .externalOutput,
                videoPool: store.videoPool,
                showsTestPattern: store.showsTestPattern,
                renderClock: store.renderClock,
                syncVideoPool: false
            )
            .aspectRatio(store.effectiveCanvasAspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(false)

            Text("Tap anywhere to restore controls")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.65))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.65), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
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
                            .foregroundStyle(FocusTheme.Palette.volt)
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
                            .stroke(FocusTheme.Palette.volt.opacity(0.32), lineWidth: 1)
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
    let activeTab: FocusTab
    let onSelectTab: (FocusTab) -> Void
    let onOpenProject: () -> Void
    let onOpenProjector: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onOpenProject) {
                FocusApexGlyph()
                    .frame(width: 28, height: 26)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel("Project and settings")
            .accessibilityHint("Open gallery, project settings, and interface switch")

            Spacer(minLength: 4)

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
            .background(FocusTheme.Palette.navPill, in: Capsule())
            .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))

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
        .padding(.vertical, 4)
        .frame(height: 52)
        .background(FocusTheme.Palette.obsidian.ignoresSafeArea(edges: .top))
    }
}

/// Crisp Volt + Cyan Apex geometric mark matching the Focus header.
private struct FocusApexGlyph: View {
    var body: some View {
        Canvas { ctx, size in
            let sx = size.width / 32
            let sy = size.height / 30
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * sx, y: y * sy) }

            var outer = Path()
            outer.move(to: p(2, 26))
            outer.addLine(to: p(16, 3))
            outer.addLine(to: p(30, 26))
            outer.addLine(to: p(23, 26))
            outer.addLine(to: p(16, 14))
            outer.addLine(to: p(9, 26))
            outer.closeSubpath()

            ctx.stroke(
                outer,
                with: .color(FocusTheme.Palette.volt),
                style: StrokeStyle(lineWidth: 2.3, lineCap: .round, lineJoin: .round)
            )

            var inner = Path()
            inner.move(to: p(12, 27))
            inner.addLine(to: p(16, 20))
            inner.addLine(to: p(20, 27))

            ctx.stroke(
                inner,
                with: .color(FocusTheme.Palette.cyan),
                style: StrokeStyle(lineWidth: 2.3, lineCap: .round, lineJoin: .round)
            )
        }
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
                                .foregroundStyle(.white)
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
                            .foregroundStyle(.white)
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
                        .foregroundStyle(.white)
                        .padding(14)
                        .background(FocusTheme.Palette.chip, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(ApexPressStyle())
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
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(FocusTheme.Palette.chip, in: Circle())
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
        .preferredColorScheme(.dark)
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
            .foregroundStyle(prominent ? FocusTheme.Palette.voltInk : .white)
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
                .foregroundStyle(.white)
        }
        .tint(FocusTheme.Palette.volt)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}
