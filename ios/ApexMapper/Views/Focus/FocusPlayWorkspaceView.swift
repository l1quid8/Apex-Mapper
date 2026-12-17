import SwiftUI
import ApexCore
import ApexRender

/// Focus Play workspace: large auto-fitted live preview on top + compact dark control card
/// with swipeable Source strip, 2D XY Pad (`Color | Motion | Light`), and Opacity slider.
struct FocusPlayWorkspaceView: View {
    @ObservedObject var store: ProjectStore
    let onOpenBrowser: (Bool) -> Void
    let onOpenScenes: () -> Void
    let onHideHUD: () -> Void

    @State private var selectedPair: FocusXYPair = .color
    @State private var closeUp: Bool = true
    @State private var monitor: FocusPreviewMonitor = .projector
    @State private var activeSheet: FocusPlaySheet?
    @State private var isAdjustingOpacity = false

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            if isLandscape {
                HStack(spacing: 8) {
                    previewColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    controlCard
                        .frame(width: min(max(geo.size.width * 0.46, 320), 420))
                        .frame(maxHeight: .infinity)
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
            } else {
                let controlsHeight = min(max(geo.size.height * 0.48, 272), 450)
                VStack(spacing: 6) {
                    previewColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    controlCard
                        .frame(height: controlsHeight)
                }
            }
        }
        .background(FocusTheme.Palette.obsidian)
        .sheet(item: $activeSheet) { sheet in
            if sheet == .more {
                FocusMoreSheetView(
                    store: store,
                    onSelectTool: { next in
                        activeSheet = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            activeSheet = next
                        }
                    },
                    onOpenBrowser: {
                        activeSheet = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            onOpenBrowser(false)
                        }
                    },
                    onOpenScenes: {
                        activeSheet = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            onOpenScenes()
                        }
                    }
                )
                .presentationDetents([.medium, .large])
            } else {
                FocusPlayToolSheet(
                    store: store,
                    tool: sheet,
                    monitor: $monitor,
                    onOpenBrowser: onOpenBrowser
                )
                .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Live Preview Column

    private var previewColumn: some View {
        VStack(spacing: 0) {
            previewStage
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            actionBar
                .frame(height: 44)
        }
    }

    private var previewStage: some View {
        GeometryReader { geo in
            let aspect = store.effectiveCanvasAspectRatio
            let fitted = FocusCameraMath.fittedFullFrame(in: geo.size, aspect: aspect)
            let vp: StageViewport = (monitor == .projector && closeUp)
                ? FocusCameraMath.viewportFittingSurfaces(
                    in: geo.size,
                    aspect: aspect,
                    warps: store.document.mapping.warpViews,
                    coverage: 0.90,
                    includePins: false
                )
                : .identity

            ZStack {
                ApexTheme.Palette.stage
                switch monitor {
                case .projector:
                    Group {
                        if let remoteSession = store.remoteSession {
                            RemoteStagePreviewView(remote: remoteSession, store: store)
                        } else {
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
                        }
                    }
                    .frame(width: fitted.width, height: fitted.height)
                    .scaleEffect(vp.zoom)
                    .position(x: fitted.midX + vp.offset.width, y: fitted.midY + vp.offset.height)
                    .allowsHitTesting(false)
                case .source:
                    sourcePreview
                case .split:
                    HStack(spacing: 2) {
                        Group {
                            if let remoteSession = store.remoteSession {
                                RemoteStagePreviewView(remote: remoteSession, store: store)
                            } else {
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
                            }
                        }
                        .aspectRatio(aspect, contentMode: .fit)
                        .allowsHitTesting(false)
                        sourcePreview
                    }
                }
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Live projection preview")
        }
    }

    private var sourcePreview: some View {
        ApexMetalView(
            document: store.presentationDocument,
            selectedWarpID: nil,
            mode: .sourcePreview,
            videoPool: store.videoPool,
            showsTestPattern: false,
            renderClock: store.renderClock,
            syncVideoPool: false,
            watermark: store.previewWatermark
        )
        .aspectRatio(16.0 / 9.0, contentMode: .fit)
        .allowsHitTesting(false)
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                Button(action: store.undo) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(store.canUndo ? ApexTheme.Palette.ink : FocusTheme.Palette.textMuted.opacity(0.45))
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!store.canUndo)
                .accessibilityLabel("Undo")

                Button(action: store.redo) {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(store.canRedo ? ApexTheme.Palette.ink : FocusTheme.Palette.textMuted.opacity(0.45))
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!store.canRedo)
                .accessibilityLabel("Redo")
            }

            Spacer(minLength: 4)

            HStack(spacing: 6) {
                Button(action: onOpenScenes) {
                    HStack(spacing: 5) {
                        Image(systemName: "film.stack")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(FocusTheme.Palette.voltSurface)
                        Text(store.activeScene?.name ?? "Scene 1")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(FocusTheme.Palette.navPill, in: Capsule())
                    .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Scenes, \(store.activeScene?.name ?? "Scene 1")")
                .accessibilityHint("Open scenes to capture, recall, rename, or delete")

                Button {
                    if monitor != .projector {
                        monitor = .projector
                    } else {
                        closeUp.toggle()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: closeUp && monitor == .projector ? "viewfinder" : "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 12, weight: .semibold))
                        Text(monitor != .projector ? monitor.rawValue : (closeUp ? "Full frame" : "Fit surfaces"))
                            .font(.system(size: 12, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(FocusTheme.Palette.navPill, in: Capsule())
                    .overlay(Capsule().stroke(FocusTheme.Palette.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(closeUp ? "Show full frame" : "Fit mapped surfaces")
            }

            Spacer(minLength: 4)

            Button(action: onHideHUD) {
                Image(systemName: "arrow.down.left.and.arrow.up.right")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Hide HUD")
        }
        .padding(.horizontal, 10)
    }

    // MARK: - Bottom Control Card

    private var controlCard: some View {
        VStack(spacing: 6) {
            sourceStrip
            if store.activeSlot != nil {
                FocusXYPadView(store: store, selectedPair: $selectedPair)
                opacityRow
            } else {
                emptySlotState
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .frame(maxWidth: 564)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: FocusTheme.Radius.deck,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: FocusTheme.Radius.deck,
                style: .continuous
            )
            .fill(FocusTheme.Palette.deckCard)
            .ignoresSafeArea(edges: .bottom)
        )
    }

    private var sourceStrip: some View {
        let slots = store.document.play.slots
        let slot = store.activeSlot
        let title = slot.map { PlayStyle.sourceTitle(for: $0.input) } ?? "Add visual"
        let fxCount = slot?.fxStack.filter(\.isEnabled).count ?? 0

        return HStack(spacing: 4) {
            Button {
                onOpenBrowser(slot == nil)
            } label: {
                HStack(spacing: 8) {
                    ZStack {
                        if let slot {
                            ThumbnailView(subject: .render(.slot(slot)), renderSize: CGSize(width: 96, height: 54))
                                .frame(width: 38, height: 38)
                                .clipShape(RoundedRectangle(cornerRadius: FocusTheme.Radius.thumb, style: .continuous))
                                .overlay {
                                    if store.isMissingMedia(slot.input) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.system(size: 13))
                                            .foregroundStyle(.yellow)
                                    } else if !slot.isVisible {
                                        Image(systemName: "eye.slash.fill")
                                            .font(.system(size: 13))
                                            .foregroundStyle(ApexTheme.Palette.stageInk)
                                            .padding(4)
                                            .background(ApexTheme.Palette.shade(0.75), in: Circle())
                                    }
                                }
                        } else {
                            RoundedRectangle(cornerRadius: FocusTheme.Radius.thumb, style: .continuous)
                                .fill(FocusTheme.Palette.chip)
                                .frame(width: 38, height: 38)
                                .overlay(Image(systemName: "plus").foregroundStyle(FocusTheme.Palette.voltSurface))
                        }
                    }

                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .lineLimit(1)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(FocusTheme.Palette.textMuted)

                    Spacer(minLength: 0)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .simultaneousGesture(
                DragGesture(minimumDistance: 24)
                    .onEnded { value in
                        guard abs(value.translation.width) > 28,
                              abs(value.translation.height) < 36,
                              slots.count > 1 else { return }
                        let step = value.translation.width < 0 ? 1 : -1
                        let next = (store.activeSlotIndex + step + slots.count) % slots.count
                        store.selectSlot(at: next)
                    }
            )
            .accessibilityLabel("Replace visual, \(title)")

            // Layers button (`1/N`)
            Button {
                activeSheet = .layers
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "square.3.layers.3d")
                        .font(.system(size: 13, weight: .semibold))
                    Text("\(slots.isEmpty ? 0 : store.activeSlotIndex + 1)/\(slots.count)")
                        .font(ApexTheme.numberFont(12))
                }
                .foregroundStyle(FocusTheme.Palette.textSecondary)
                .padding(.horizontal, 8)
                .frame(minHeight: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Visual layers")

            // FX button with active count badge
            Button {
                activeSheet = .effects
            } label: {
                ZStack(alignment: .topTrailing) {
                    HStack(spacing: 4) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 13, weight: .semibold))
                        Text("FX")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(fxCount > 0 ? FocusTheme.Palette.voltSurface : FocusTheme.Palette.textSecondary)
                    .padding(.horizontal, 8)
                    .frame(minHeight: 40)

                    if fxCount > 0 {
                        Text("\(fxCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(FocusTheme.Palette.voltInk)
                            .padding(.horizontal, 4)
                            .background(FocusTheme.Palette.volt, in: Capsule())
                            .offset(x: -1, y: 2)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Effects")

            // More tools (`•••`)
            Button {
                activeSheet = .more
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                    .frame(width: 38, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("More tools")
        }
        .padding(.bottom, 6)
        .overlay(alignment: .bottom) {
            Rectangle().fill(FocusTheme.Palette.hairline).frame(height: 1)
        }
    }

    private var opacityRow: some View {
        let opacityValue = store.activeSlot?.opacity ?? 1.0
        let binding = Binding<Double>(
            get: { opacityValue },
            set: { store.setActiveSlotOpacity($0) }
        )
        return HStack(spacing: 10) {
            Text("Opacity")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textSecondary)
            Slider(value: binding, in: 0...1) { editing in
                if editing {
                    if !isAdjustingOpacity {
                        isAdjustingOpacity = true
                        store.beginUndoGroup()
                    }
                } else if isAdjustingOpacity {
                    isAdjustingOpacity = false
                    store.endUndoGroup()
                }
            }
            .tint(FocusTheme.Palette.volt)
            .accessibilityLabel("Opacity")
            Text("\(Int((opacityValue * 100).rounded()))%")
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.ink)
                .frame(width: 38, alignment: .trailing)
        }
        .frame(height: 36)
    }

    private var emptySlotState: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("No visual layers yet")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(FocusTheme.Palette.textSecondary)
            Button {
                onOpenBrowser(true)
            } label: {
                Label("Add Visual", systemImage: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.voltInk)
                    .padding(.horizontal, 18)
                    .frame(height: 42)
                    .background(FocusTheme.Palette.volt, in: Capsule())
            }
            .buttonStyle(ApexPressStyle())
            Spacer()
        }
    }
}
