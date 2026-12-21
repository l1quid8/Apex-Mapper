import SwiftUI
import UniformTypeIdentifiers
import ApexCore

/// Functional CapCut / Lazy Lighting v4.3 multi-track Timeline Editor:
/// - Transport row: `[Undo] [Redo]` — centered `MM:SS` / `MM:SS` — `[Play/Pause] [Repeat]`
/// - Aligned time ruler with draggable indigo playhead pill (`0:00`, `1s`, `2s`, `3s`...)
/// - Scene Track: colored rounded clips (`Scene 1`, `3s · 1 visual`), white selection border, live right-edge trim handle
/// - Visual Sub-Track under each clip: filmstrip preview + `N param` badge (tap to expand parameter automation lanes!)
/// - Interactive Parameter Automation Curve Editor (`Opacity` + any param): draggable green keyframes, tap-to-add,
///   round bend handles mid-segment (drag to curve, double-tap to straighten),
///   evaluated live during playback & scrubbing, with `Flatten | Delete | Done` context toolbar!
/// - Audio Track row (when imported)
/// - Scene Context Toolbar: `Edit` (Duration h/m/s wheel picker), `Split`, `Duplicate`, `Color`, `Delete`, `Open Scene`
/// - Floating purple `+` button opening `Add to Timeline` sheet (`Music` + all `Scenes`); fades out while it would cover curve controls
struct ShowTimelineView: View {
    let state: ShowViewState
    let actions: ShowActions

    @State private var pointsPerSecond: CGFloat = 56
    @GestureState private var pinchScale: CGFloat = 1
    @State private var selectedClipID: String?
    @State private var expandedVisualClipIDs: Set<String> = []
    @State private var editingLane: EditingLaneRef?
    @State private var errorMessage: String?

    @State private var showAddSheet = false
    @State private var showAudioImporter = false
    @State private var durationEditClip: TimelineClipModel?
    @State private var colorEditSceneID: String?
    @State private var addParamTarget: AddParamTarget?
    @State private var addEffectTarget: AddParamTarget?

    @State private var trimSession: TrimSession?
    @GestureState private var trimActive = false
    @State private var moveSession: MoveSession?
    @GestureState private var moveActive = false

    private struct TrimSession { let clipID: String; let originalDuration: Int64; var lastSent: Int64 }
    private struct MoveSession { let clipID: String; let fromIndex: Int; var translation: CGFloat }
    private struct EditingLaneRef: Equatable { let clipID: String; let laneID: String }
    private struct AddParamTarget: Identifiable { let id = UUID(); let clipID: String; let slotID: String }

    private let leadingInset: CGFloat = 36
    private let trailingPadding: CGFloat = 140
    private let rulerHeight: CGFloat = 34
    private let sceneTrackHeight: CGFloat = 62
    private let visualRowHeight: CGFloat = 42
    private static let trackSpace = "showTimelineTrack"
    private static let rootSpace = "showTimelineRoot"
    private let addButtonSize: CGFloat = 52

    private var pps: CGFloat {
        let seconds = max(ShowTime.seconds(totalTicks), 1)
        return min(ShowTimelineMath.clampedZoom(pointsPerSecond * pinchScale), 1_000_000 / seconds)
    }

    private var totalTicks: Int64 { state.totalTicks }

    private var selectedClip: TimelineClipModel? {
        guard let id = selectedClipID else { return nil }
        return state.clips.first { $0.id == id }
    }

    var body: some View {
        VStack(spacing: 0) {
            transportBar
            timelineScroller
            bottomContextBar
        }
        .background(ApexTheme.Palette.base)
        .coordinateSpace(name: Self.rootSpace)
        // Floating purple `+` button matching Lazy Lighting (`Add to Timeline`). It floats over
        // the scrolling tracks, so it fades out while it would cover a clip's add-curve buttons
        // or the curve being edited, and comes back once they are scrolled clear or closed.
        // It stays reachable for VoiceOver, which moves between controls rather than screen
        // positions, so a faded `+` never leaves VoiceOver without Add to Timeline.
        .overlayPreferenceValue(FloatingButtonObstacleKey.self) { obstacles in
            GeometryReader { proxy in
                let frame = addButtonFrame(in: proxy.size)
                let blocked = obstacles.contains { $0.intersects(frame.insetBy(dx: -6, dy: -6)) }
                addToTimelineButton
                    .opacity(blocked ? 0 : 1)
                    .allowsHitTesting(!blocked)
                    .animation(.easeOut(duration: 0.15), value: blocked)
                    .position(x: frame.midX, y: frame.midY)
            }
        }
        .alert("Timeline", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .sheet(isPresented: $showAddSheet) {
            AddToTimelineSheet(
                scenes: state.scenes,
                onImportMusic: {
                    showAddSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        showAudioImporter = true
                    }
                },
                onAppendScene: { sceneID in
                    actions.appendClip(sceneID)
                    showAddSheet = false
                }
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(item: $durationEditClip) { clip in
            ClipDurationPickerSheet(initialTicks: clip.durationTicks) { newTicks in
                actions.beginTimelineEdit()
                actions.trimClip(clip.id, newTicks)
                actions.endTimelineEdit()
            }
            .presentationDetents([.height(340)])
        }
        .sheet(item: Binding(
            get: { colorEditSceneID.map { SceneColorSheetID(id: $0) } },
            set: { colorEditSceneID = $0?.id }
        )) { target in
            let currentIdx = state.scenes.first(where: { $0.id == target.id })?.colorIndex ?? 0
            ClipColorPickerSheet(selectedIndex: currentIdx) { idx in
                actions.recolorScene(target.id, idx)
                colorEditSceneID = nil
            }
            .presentationDetents([.height(230)])
        }
        .sheet(item: $addParamTarget) { target in
            AddParamLaneSheet { param in
                actions.addParamLane(target.clipID, target.slotID, param)
                expandedVisualClipIDs.insert(target.clipID)
                addParamTarget = nil
            }
            .presentationDetents([.medium])
        }
        .sheet(item: $addEffectTarget) { target in
            AddEffectLaneSheet { effect in
                actions.addEffectLane(target.clipID, target.slotID, effect)
                expandedVisualClipIDs.insert(target.clipID)
                addEffectTarget = nil
            }
            .presentationDetents([.medium, .large])
        }
        .fileImporter(
            isPresented: $showAudioImporter,
            allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav, .aiff],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                actions.importAudio(url)
            }
        }
        .onDisappear {
            finishTrim()
            if moveSession != nil {
                moveSession = nil
                actions.endTimelineEdit()
            }
        }
        .onChange(of: trimActive) { _, active in if !active { finishTrim() } }
        .onChange(of: moveActive) { _, active in if !active { finishMove() } }
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
    }

    // MARK: - Floating Add Button

    /// Where the floating `+` sits: bottom-right, lifted above the context bar when one is showing.
    private func addButtonFrame(in size: CGSize) -> CGRect {
        let bottom: CGFloat = (selectedClip != nil || editingLane != nil) ? 86 : 22
        return CGRect(
            x: size.width - 18 - addButtonSize,
            y: size.height - bottom - addButtonSize,
            width: addButtonSize,
            height: addButtonSize
        )
    }

    private var addToTimelineButton: some View {
        Button {
            showAddSheet = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.onAction)
                .frame(width: addButtonSize, height: addButtonSize)
                .background(ApexTheme.Palette.action, in: Circle())
                .shadow(color: ApexTheme.Palette.shade(0.55), radius: 8, y: 4)
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Add to Timeline")
    }

    // MARK: - Transport Bar (Exact Lazy Lighting layout)

    private var transportBar: some View {
        HStack(spacing: 8) {
            transportSquare("arrow.uturn.backward", label: "Undo timeline edit", enabled: state.canUndo, action: actions.undo)
            transportSquare("arrow.uturn.forward", label: "Redo timeline edit", enabled: state.canRedo, action: actions.redo)

            Spacer(minLength: 8)

            VStack(spacing: 1) {
                Text(ShowTime.shortTimecode(state.transport.playheadTicks))
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(ApexTheme.Palette.ink)
                Text(ShowTime.shortTimecode(totalTicks))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Time")
            .accessibilityValue("\(ShowTime.timecode(state.transport.playheadTicks)) of \(ShowTime.timecode(totalTicks))")

            Spacer(minLength: 8)

            transportSquare(
                state.transport.isPlaying ? "pause.fill" : "play.fill",
                label: state.transport.isPlaying ? "Pause" : "Play",
                enabled: !state.clips.isEmpty,
                tint: ApexTheme.Palette.ink
            ) {
                state.transport.isPlaying ? actions.pause() : actions.play()
            }

            transportSquare(
                "repeat",
                label: "Loop",
                enabled: true,
                tint: state.transport.isLooping ? ApexTheme.Palette.activeTabOnSurface : ApexTheme.Palette.ink
            ) {
                actions.setLooping(!state.transport.isLooping)
            }
            .accessibilityValue(state.transport.isLooping ? "On" : "Off")
            .accessibilityAddTraits(state.transport.isLooping ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func transportSquare(
        _ icon: String,
        label: String,
        enabled: Bool,
        tint: Color = ApexTheme.Palette.ink,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1)
                )
        }
        .buttonStyle(DimWhenDisabledStyle())
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    // MARK: - Multi-Track Scroller

    private var timelineScroller: some View {
        GeometryReader { geo in
            let contentWidth = max(
                geo.size.width,
                ShowTimelineMath.x(forTicks: totalTicks, pointsPerSecond: pps, leadingInset: leadingInset) + trailingPadding
            )
            let pageWidth = max(geo.size.width * 0.75, 160)
            let pages = max(1, Int(ceil(contentWidth / pageWidth)))

            ScrollView([.horizontal, .vertical], showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    VStack(alignment: .leading, spacing: 8) {
                        ruler(width: contentWidth, pageWidth: pageWidth, pages: pages)
                        sceneTrackRow(width: contentWidth)
                        visualAndAutomationTracks(width: contentWidth)
                        if let audio = state.audioTrack {
                            audioTrackRow(audio, width: contentWidth)
                        }
                        Spacer(minLength: 40)
                    }
                    .frame(minWidth: contentWidth, alignment: .leading)

                    playheadLine(height: max(geo.size.height, 260))
                }
                .frame(minWidth: contentWidth, minHeight: geo.size.height, alignment: .topLeading)
            }
            .simultaneousGesture(
                MagnifyGesture()
                    .updating($pinchScale) { value, scale, _ in scale = value.magnification }
                    .onEnded { value in
                        pointsPerSecond = ShowTimelineMath.clampedZoom(pointsPerSecond * value.magnification)
                    }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Ruler & Playhead

    private func ruler(width: CGFloat, pageWidth: CGFloat, pages: Int) -> some View {
        let major = ShowTimelineMath.majorTickInterval(pointsPerSecond: pps)
        let minor = major <= 1 ? major / 2 : (major == 2 ? 1 : major / 5)
        return LazyHStack(spacing: 0) {
            ForEach(0..<pages, id: \.self) { page in
                rulerPage(page: page, totalWidth: width, pageWidth: pageWidth, major: major, minor: minor)
            }
        }
        .frame(width: width, height: rulerHeight)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if state.transport.isPlaying { actions.pause() }
                    actions.seek(ShowTimelineMath.ticks(
                        forX: value.location.x,
                        pointsPerSecond: pps,
                        leadingInset: leadingInset,
                        totalTicks: totalTicks
                    ))
                }
        )
        .accessibilityElement()
        .accessibilityLabel("Playhead")
        .accessibilityValue(ShowTime.timecode(state.transport.playheadTicks))
        .accessibilityAdjustableAction { direction in
            let step = ShowTime.ticksPerSecond
            let current = state.transport.playheadTicks
            switch direction {
            case .increment: actions.seek(min(totalTicks, current + step))
            case .decrement: actions.seek(max(0, current - step))
            @unknown default: break
            }
        }
    }

    private func rulerPage(
        page: Int,
        totalWidth: CGFloat,
        pageWidth: CGFloat,
        major: Double,
        minor: Double
    ) -> some View {
        let origin = CGFloat(page) * pageWidth
        let pageSpan = max(1, min(pageWidth, totalWidth - origin))
        let tickSpacing = max(minor * Double(pps), 1e-4)
        let first = max(0, Int(floor((Double(origin - leadingInset) - 40.0) / tickSpacing)))
        let last = max(first, Int(ceil(Double(origin + pageWidth) / tickSpacing)))
        let currentPps = Double(pps)
        let inset = Double(leadingInset)
        let originDouble = Double(origin)

        return Canvas { context, size in
            for step in first...last {
                let seconds = Double(step) * minor
                let x = CGFloat(inset + seconds * currentPps - originDouble)
                let ratio = seconds / major
                let isMajor = abs(ratio.rounded() - ratio) < 0.0001
                let tickHeight: CGFloat = isMajor ? 10 : 5
                var line = Path()
                line.move(to: CGPoint(x: x, y: size.height - tickHeight))
                line.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(line, with: .color(ApexTheme.Palette.ink(isMajor ? 0.55 : 0.25)), lineWidth: 1)
                if isMajor {
                    let label = Text(ShowTimelineMath.rulerLabel(seconds: seconds))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(ApexTheme.Palette.textSecondary)
                    context.draw(label, at: CGPoint(x: x, y: 6), anchor: .top)
                }
            }
        }
        .frame(width: pageSpan)
        .id(page)
    }

    private func playheadLine(height: CGFloat) -> some View {
        let x = ShowTimelineMath.x(forTicks: state.transport.playheadTicks, pointsPerSecond: pps, leadingInset: leadingInset)
        let pillWidth: CGFloat = 60
        return VStack(spacing: 0) {
            Text(ShowTime.shortTimecode(state.transport.playheadTicks))
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(ApexTheme.Palette.ink)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(ApexTheme.Palette.panel, in: Capsule())
                .overlay(Capsule().stroke(ApexTheme.Palette.accentOnSurface, lineWidth: 1.5))
            Rectangle()
                .fill(ApexTheme.Palette.accentOnSurface)
                .frame(width: 2, height: max(height - 24, 160))
        }
        .frame(width: pillWidth, alignment: .top)
        .offset(x: x - pillWidth / 2, y: 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Scene Track

    private func sceneTrackRow(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(ApexTheme.Palette.panel.opacity(0.45))
                .frame(width: width, height: sceneTrackHeight + 8)
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedClipID = nil
                    editingLane = nil
                }

            if state.clips.isEmpty {
                Button { showAddSheet = true } label: {
                    Label("Tap + to add a scene to the timeline", systemImage: "plus.circle")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .frame(height: sceneTrackHeight)
                        .padding(.leading, leadingInset)
                }
                .buttonStyle(.plain)
            }

            ForEach(Array(state.clips.enumerated()), id: \.element.id) { index, clip in
                sceneClipBlock(clip, index: index)
            }
        }
        .frame(width: width, height: sceneTrackHeight + 8, alignment: .topLeading)
        .coordinateSpace(name: Self.trackSpace)
    }

    private func scene(for clip: TimelineClipModel) -> SceneCardModel? {
        state.scenes.first { $0.id == clip.sceneID }
    }

    private func sceneClipBlock(_ clip: TimelineClipModel, index: Int) -> some View {
        let sceneModel = scene(for: clip)
        let colour = ShowSceneColor.color(sceneModel?.colorIndex ?? 0)
        let isSelected = clip.id == selectedClipID
        let isMoving = moveSession?.clipID == clip.id
        let width = max(24, ShowTimelineMath.width(forTicks: clip.durationTicks, pointsPerSecond: pps))
        let x = ShowTimelineMath.x(forTicks: clip.startTicks, pointsPerSecond: pps, leadingInset: leadingInset)
            + (isMoving ? moveSession?.translation ?? 0 : 0)
        let secondsText = ShowTimelineMath.rulerLabel(seconds: ShowTime.seconds(clip.durationTicks))
        let visCount = sceneModel?.visualCount ?? 1

        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [colour, colour.opacity(0.78)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isSelected ? ApexTheme.Palette.stageInk : ApexTheme.Palette.shade(0.35), lineWidth: isSelected ? 2.5 : 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(sceneModel?.name ?? "Scene")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.stageInk)
                    .lineLimit(1)
                Text("\(secondsText) · \(visCount) visual\(visCount == 1 ? "" : "s")")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.stageWash(0.82))
                    .lineLimit(1)
            }
            .padding(.horizontal, isSelected ? 16 : 10)
            .frame(width: width, alignment: .leading)
            .clipped()

            if isSelected {
                // Left decorative grip bar + Right interactive drag-trim handle
                HStack(spacing: 0) {
                    Capsule()
                        .fill(ApexTheme.Palette.stageInk)
                        .frame(width: 3, height: 26)
                        .padding(.leading, 6)
                    Spacer(minLength: 0)
                    ZStack {
                        Color.clear
                        Capsule()
                            .fill(ApexTheme.Palette.stageInk)
                            .frame(width: 4, height: 28)
                    }
                    .frame(width: 24, height: sceneTrackHeight)
                    .contentShape(Rectangle().inset(by: -10))
                    .highPriorityGesture(trimGesture(clip))
                }
                .frame(width: width)
            }
        }
        .frame(width: width, height: sceneTrackHeight)
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .scaleEffect(isMoving ? 1.03 : 1)
        .zIndex(isMoving ? 2 : (isSelected ? 1 : 0))
        .onTapGesture {
            editingLane = nil
            selectedClipID = clip.id
        }
        .gesture(moveGesture(clip, index: index))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(sceneModel?.name ?? "Scene") clip \(index + 1) of \(state.clips.count)")
        .accessibilityValue("\(ShowTimelineMath.spokenDuration(clip.durationTicks)), starts at \(ShowTime.timecode(clip.startTicks))")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .offset(x: x, y: 4)
        .id(clip.id)
    }

    // MARK: - Visual Sub-Track & Parameter Automation Curves

    private func visualAndAutomationTracks(width: CGFloat) -> some View {
        let rows = ShowTimelineMath.automationRows(for: state.clips)
        let expandedClips = state.clips.filter { expandedVisualClipIDs.contains($0.id) }

        return VStack(alignment: .leading, spacing: 6) {
            // Visual clip filmstrip row aligned directly under each Scene clip
            ZStack(alignment: .topLeading) {
                ForEach(state.clips) { clip in
                    visualSubClip(clip)
                }
            }
            .frame(width: width, height: visualRowHeight, alignment: .topLeading)

            // Shared horizontal automation tracks: split clips sit side-by-side on the same row
            // and meet at the playhead instead of duplicating rows vertically.
            ForEach(rows) { row in
                automationTrackRow(row, totalWidth: width)
            }

            // Add-curve buttons for any clip whose visual sub-track is currently expanded
            ForEach(expandedClips) { clip in
                if let slotID = scene(for: clip)?.slots.first?.slotID {
                    addCurveButtonsRow(for: clip, slotID: slotID, totalWidth: width)
                }
            }
        }
    }

    private func visualSubClip(_ clip: TimelineClipModel) -> some View {
        let sceneModel = scene(for: clip)
        let width = max(24, ShowTimelineMath.width(forTicks: clip.durationTicks, pointsPerSecond: pps))
        let x = ShowTimelineMath.x(forTicks: clip.startTicks, pointsPerSecond: pps, leadingInset: leadingInset)
        let laneCount = clip.paramLanes.count
        let isExpanded = expandedVisualClipIDs.contains(clip.id)

        return Button {
            if isExpanded {
                expandedVisualClipIDs.remove(clip.id)
            } else {
                // Opening a clip only reveals its curves; nothing is added until a curve is picked.
                expandedVisualClipIDs.insert(clip.id)
            }
        } label: {
            ZStack(alignment: .leading) {
                if let img = sceneModel?.thumbnail {
                    Color.clear
                        .frame(width: width, height: visualRowHeight)
                        .overlay {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .opacity(0.75)
                } else {
                    LinearGradient(
                        colors: [ApexTheme.Palette.action.opacity(0.4), ApexTheme.Palette.panel],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }

                HStack(spacing: 4) {
                    Text(laneCount > 0 ? "\(laneCount) param" : "+ param")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.stageInk)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(ApexTheme.Palette.shade(0.65), in: Capsule())
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 6)
            }
            .frame(width: width, height: visualRowHeight)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(
                        isExpanded
                            ? ApexTheme.Palette.activeTab
                            // Over a thumbnail the border sits on the image, so it stays fixed white in every appearance.
                            : (sceneModel?.thumbnail != nil ? ApexTheme.Palette.stageWash(0.15) : ApexTheme.Palette.wash(0.15)),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .frame(width: width, height: visualRowHeight)
        .accessibilityLabel("Visual track for \(sceneModel?.name ?? "Scene")")
        .offset(x: x)
    }

    private func automationTrackRow(_ row: AutomationTrackRow, totalWidth: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(row.entries) { entry in
                let clip = entry.clip
                let lane = entry.lane
                let tileWidth = ShowTimelineMath.automationTileWidth(forTicks: clip.durationTicks, pointsPerSecond: pps)
                let x = ShowTimelineMath.x(forTicks: clip.startTicks, pointsPerSecond: pps, leadingInset: leadingInset)
                let isEditing = editingLane == EditingLaneRef(clipID: clip.id, laneID: lane.id)

                TimelineParamCurveView(
                    lane: lane,
                    tileWidth: tileWidth,
                    isExpanded: isEditing,
                    onSelect: {
                        selectedClipID = nil
                        editingLane = EditingLaneRef(clipID: clip.id, laneID: lane.id)
                    },
                    onBeginDrag: {
                        actions.beginTimelineEdit()
                    },
                    onUpdate: { updatedLane, recordUndo in
                        actions.updateParamLane(clip.id, updatedLane, recordUndo)
                    },
                    onEndDrag: {
                        actions.endTimelineEdit()
                    }
                )
                .frame(width: tileWidth)
                .floatingButtonObstacle(in: Self.rootSpace, when: isEditing)
                .offset(x: x)
                .zIndex(isEditing ? 1 : 0)
            }
        }
        .frame(width: totalWidth, alignment: .leading)
    }

    private func addCurveButtonsRow(for clip: TimelineClipModel, slotID: String, totalWidth: CGFloat) -> some View {
        let width = max(64, ShowTimelineMath.width(forTicks: clip.durationTicks, pointsPerSecond: pps))
        let x = ShowTimelineMath.x(forTicks: clip.startTicks, pointsPerSecond: pps, leadingInset: leadingInset)
        let addParam = { addParamTarget = AddParamTarget(clipID: clip.id, slotID: slotID) }
        let addEffect = { addEffectTarget = AddParamTarget(clipID: clip.id, slotID: slotID) }

        // Stay inside this clip's column so the buttons never spill over
        // the next scene: full labels, then short labels, then icons only.
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                addCurveButton("Add Parameter Curve", systemImage: "plus", action: addParam)
                addCurveButton("Add Effect Curve", systemImage: "sparkles", action: addEffect)
            }
            HStack(spacing: 6) {
                addCurveButton("Param", systemImage: "plus", accessibilityTitle: "Add Parameter Curve", action: addParam)
                addCurveButton("Effect", systemImage: "sparkles", accessibilityTitle: "Add Effect Curve", action: addEffect)
            }
            HStack(spacing: 6) {
                addCurveButton("Add Parameter Curve", systemImage: "plus", iconOnly: true, action: addParam)
                addCurveButton("Add Effect Curve", systemImage: "sparkles", iconOnly: true, action: addEffect)
            }
        }
        .floatingButtonObstacle(in: Self.rootSpace)
        .frame(width: width, alignment: .leading)
        .offset(x: x)
        .frame(width: totalWidth, alignment: .leading)
    }

    private func addCurveButton(
        _ title: String,
        systemImage: String,
        accessibilityTitle: String? = nil,
        iconOnly: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Group {
                if iconOnly {
                    Image(systemName: systemImage)
                        .frame(width: 14)
                } else {
                    Label(title, systemImage: systemImage)
                }
            }
            .font(.system(size: 11, weight: .semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(ApexTheme.Palette.activeTabOnSurface)
            .padding(.horizontal, iconOnly ? 8 : 10)
            .padding(.vertical, 6)
            .background(ApexTheme.Palette.panel, in: Capsule())
            .overlay(Capsule().stroke(ApexTheme.Palette.activeTabOnSurface.opacity(0.4), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityTitle ?? title)
    }

    // MARK: - Audio Track Row

    private func audioTrackRow(_ track: ShowAudioTrack, width: CGFloat) -> some View {
        let barWidth = max(120, CGFloat(track.durationSeconds) * pps)
        return HStack(spacing: 8) {
            Image(systemName: "music.note")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.onAction)
            Text(track.displayName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.onAction)
                .lineLimit(1)
            Spacer(minLength: 4)
            Button(action: actions.removeAudio) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(ApexTheme.Palette.onAction.opacity(0.75))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove audio track")
        }
        .padding(.horizontal, 10)
        .frame(width: min(barWidth, max(width - leadingInset, 140)), height: 36)
        .background(ApexTheme.Palette.action.opacity(ApexTheme.interfaceStyle == .focus ? 0.85 : 0.55), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(ApexTheme.Palette.action, lineWidth: 1)
        )
        .offset(x: leadingInset)
    }

    // MARK: - Bottom Context Action Bar (Lazy Lighting exact icons & labels)

    @ViewBuilder
    private var bottomContextBar: some View {
        if let activeLane = editingLane {
            // Parameter curve editing toolbar: Flatten | Follow song | Delete | Done
            HStack(spacing: 24) {
                Spacer(minLength: 0)
                contextBarButton("Flatten", icon: "minus") {
                    actions.flattenParamLane(activeLane.clipID, activeLane.laneID)
                }
                contextBarButton("Follow song", icon: "waveform", enabled: state.canFollowSong) {
                    actions.followSong(activeLane.clipID, activeLane.laneID)
                }
                contextBarButton("Delete", icon: "trash", destructive: true) {
                    actions.removeParamLane(activeLane.clipID, activeLane.laneID)
                    editingLane = nil
                }
                Spacer(minLength: 0)
                contextBarButton("Done", icon: "checkmark") {
                    editingLane = nil
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(ApexTheme.Palette.panel.ignoresSafeArea(edges: .bottom))
        } else if let clip = selectedClip {
            let canSplit = ShowTimelineMath.canSplit(clip, at: state.transport.playheadTicks)
            let clipIdx = state.clips.firstIndex(where: { $0.id == clip.id })
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    contextBarButton("Edit", icon: "timer") {
                        durationEditClip = clip
                    }
                    contextBarButton("Split", icon: "scissors", enabled: canSplit) {
                        split(clip)
                    }
                    contextBarButton("Duplicate", icon: "square.on.square") {
                        actions.duplicateClip(clip.id)
                    }
                    contextBarButton("Color", icon: "paintpalette") {
                        colorEditSceneID = clip.sceneID
                    }
                    contextBarButton("Delete", icon: "trash", destructive: true) {
                        actions.removeClip(clip.id)
                        selectedClipID = nil
                    }
                    Rectangle()
                        .fill(ApexTheme.Palette.wash(0.15))
                        .frame(width: 1, height: 28)
                    contextBarButton("Open Scene", icon: "slider.horizontal.3") {
                        actions.openClipScene(clip.id)
                    }
                    if let idx = clipIdx {
                        contextBarButton("Left", icon: "arrow.left", enabled: idx > 0) {
                            actions.moveClip(clip.id, idx - 1)
                        }
                        contextBarButton("Right", icon: "arrow.right", enabled: idx + 1 < state.clips.count) {
                            actions.moveClip(clip.id, idx + 1)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
            .background(ApexTheme.Palette.panel.ignoresSafeArea(edges: .bottom))
        }
    }

    private func contextBarButton(
        _ title: String,
        icon: String,
        enabled: Bool = true,
        destructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .regular))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(destructive ? ApexTheme.Palette.destructive : ApexTheme.Palette.ink)
            .frame(minWidth: 58, minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(DimWhenDisabledStyle())
        .disabled(!enabled)
    }

    // MARK: - Gestures

    private func trimGesture(_ clip: TimelineClipModel) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named(Self.trackSpace))
            .updating($trimActive) { _, active, _ in active = true }
            .onChanged { value in
                if trimSession == nil {
                    actions.beginTimelineEdit()
                    trimSession = TrimSession(clipID: clip.id, originalDuration: clip.durationTicks, lastSent: clip.durationTicks)
                }
                guard var session = trimSession else { return }
                let duration = ShowTimelineMath.trimmedDuration(
                    original: session.originalDuration,
                    translation: value.translation.width,
                    pointsPerSecond: pps
                )
                if duration != session.lastSent {
                    actions.trimClip(session.clipID, duration)
                    session.lastSent = duration
                    trimSession = session
                }
            }
            .onEnded { _ in finishTrim() }
    }

    private func finishTrim() {
        guard trimSession != nil else { return }
        trimSession = nil
        actions.endTimelineEdit()
    }

    private func moveGesture(_ clip: TimelineClipModel, index: Int) -> some Gesture {
        LongPressGesture(minimumDuration: 0.35)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.trackSpace)))
            .updating($moveActive) { value, active, _ in
                if case .second(true, _) = value { active = true }
            }
            .onChanged { value in
                guard case .second(true, let drag) = value else { return }
                if moveSession == nil {
                    selectedClipID = clip.id
                    actions.beginTimelineEdit()
                    moveSession = MoveSession(clipID: clip.id, fromIndex: index, translation: 0)
                }
                moveSession?.translation = drag?.translation.width ?? 0
            }
            .onEnded { _ in finishMove() }
    }

    private func finishMove() {
        guard let session = moveSession else { return }
        moveSession = nil
        let target = ShowTimelineMath.reorderTargetIndex(
            draggingIndex: session.fromIndex,
            translation: session.translation,
            clips: state.clips,
            pointsPerSecond: pps
        )
        if target != session.fromIndex { actions.moveClip(session.clipID, target) }
        actions.endTimelineEdit()
    }

    private func split(_ clip: TimelineClipModel) {
        let at = state.transport.playheadTicks
        guard ShowTimelineMath.canSplit(clip, at: at) else {
            errorMessage = "Move the playhead inside the clip to split it."
            return
        }
        if let error = actions.splitClip(clip.id, at) { errorMessage = error }
    }
}

// MARK: - Interactive Parameter Automation Curve Lane

/// Bend-handle geometry, drawing samples and VoiceOver text for the curve tile.
/// The curve maths itself lives in `CurveBend` (ApexCore); this only places things on screen.
enum TimelineCurveBendUI {
    /// A segment whose two values differ by less than this is flat: bending cannot change it, so it gets no handle.
    static let flatThreshold = 0.01
    /// Points drawn along each bent segment. Straight segments stay a single line.
    static let samplesPerSegment = 24
    /// Bend added or removed per VoiceOver swipe.
    static let accessibilityStep = 0.1

    static func isFlat(_ a: ParamKeyframe, _ b: ParamKeyframe) -> Bool {
        abs(b.value - a.value) < flatThreshold
    }

    /// Where the handle for the segment `a → b` sits: halfway in time, on the bent curve.
    static func handlePoint(_ a: ParamKeyframe, _ b: ParamKeyframe) -> (time: Double, value: Double) {
        ((a.time + b.time) / 2, a.value + (b.value - a.value) * CurveBend.shape(0.5, bend: a.bend))
    }

    /// How far the handle sits above the point where the finger grabbed it, in value units.
    /// Added to the finger's value on every drag update, so the handle stays under the finger
    /// where it was grabbed instead of jumping to the finger.
    static func grabOffset(_ a: ParamKeyframe, _ b: ParamKeyframe, grabbedAt value: Double) -> Double {
        handlePoint(a, b).value - value
    }

    /// Bend that puts the segment's midpoint at `value` (the finger's height plus the grab offset), clamped to `[-1, 1]`.
    static func bend(_ a: ParamKeyframe, _ b: ParamKeyframe, draggedTo value: Double) -> Double {
        CurveBend.clamped(CurveBend.bend(from: a.value, to: b.value, through: value))
    }

    static func steppedBend(_ bend: Double, by step: Double) -> Double {
        let next = CurveBend.clamped(bend + step)
        return abs(next) < 1e-6 ? 0 : next
    }

    static func accessibilityValue(forBend bend: Double) -> String {
        let percent = Int((CurveBend.clamped(bend) * 100).rounded())
        if percent == 0 { return "Straight" }
        return percent > 0 ? "+\(percent)%" : "\(percent)%"
    }

    /// Vertical allowance above/below the curve plot that stays inside the tile's own curve section
    /// (covering half of the endpoint dot at `value = 1` and `value = 0` without leaking into the
    /// tile header or the automation row beneath it).
    static let hitVerticalTopOverflow: CGFloat = 4
    static let hitVerticalBottomOverflow: CGFloat = 6

    /// Keeps endpoint keyframe squares inside their own tile without shifting the curve stroke
    /// away from the exact clip boundary.
    static func clampedNodeX(_ x: CGFloat, dotSize: CGFloat, width: CGFloat) -> CGFloat {
        guard width > 0 else { return 0 }
        let half = min(dotSize / 2, width / 2)
        return min(max(x, half), width - half)
    }

    /// Clamps a touch target centered at `point` strictly inside the tile horizontally (`0...size.width`)
    /// and within the tile's curve band vertically so a node or bend handle can never steal touches
    /// from an adjacent clip across a split cut or from a neighbouring row.
    static func clampedHitRect(
        centeredAt point: CGPoint,
        hitSize: CGFloat,
        in size: CGSize
    ) -> CGRect {
        guard size.width > 0, size.height > 0 else { return .zero }
        let half = hitSize / 2
        let minX = max(0, point.x - half)
        let maxX = min(size.width, point.x + half)
        let minY = max(-hitVerticalTopOverflow, point.y - half)
        let maxY = min(size.height + hitVerticalBottomOverflow, point.y + half)
        guard maxX > minX, maxY > minY else { return .zero }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// Computes non-leaking hit rects for keyframe points within one curve tile.
    /// Each rect stays inside `[0, size.width]` horizontally (never crossing a split seam into
    /// another clip) and splits horizontal space at the midpoint between neighbouring keyframes
    /// whose hit rects overlap vertically (so a narrow tile's trailing keyframe never buries its
    /// leading keyframe).
    static func keyframeHitRects(
        for points: [CGPoint],
        hitSize: CGFloat,
        in size: CGSize
    ) -> [CGRect] {
        guard size.width > 0, size.height > 0 else {
            return Array(repeating: .zero, count: points.count)
        }
        let base = points.map { clampedHitRect(centeredAt: $0, hitSize: hitSize, in: size) }
        return points.indices.map { i in
            var minX = base[i].minX
            var maxX = base[i].maxX
            let minY = base[i].minY
            let maxY = base[i].maxY
            let pt = points[i]

            for j in points.indices where j != i {
                guard base[j].minY < maxY && base[j].maxY > minY else { continue }
                let other = points[j]
                if other.x < pt.x {
                    minX = max(minX, (other.x + pt.x) / 2)
                } else if other.x > pt.x {
                    maxX = min(maxX, (pt.x + other.x) / 2)
                }
            }

            guard maxX > minX else { return base[i] }
            return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        }
    }

    /// The whole curve as a polyline in normalized `(time, value)`, following bends.
    /// `lane.keyframes` must already be sorted by time so segment indices line up.
    static func curvePoints(_ lane: ClipParamLane) -> [(time: Double, value: Double)] {
        let keyframes = lane.keyframes
        guard let first = keyframes.first else { return [] }
        var points: [(time: Double, value: Double)] = [(first.time, first.value)]
        for index in 0..<max(keyframes.count - 1, 0) {
            let a = keyframes[index]
            let b = keyframes[index + 1]
            if abs(CurveBend.clamped(a.bend)) < 1e-6 {
                points.append((b.time, b.value))
            } else {
                points.append(contentsOf: lane.sampledSegment(at: index, count: samplesPerSegment).dropFirst())
            }
        }
        return points
    }
}

private struct TimelineParamCurveView: View {
    let lane: ClipParamLane
    let tileWidth: CGFloat
    let isExpanded: Bool
    let onSelect: () -> Void
    var onBeginDrag: () -> Void = {}
    let onUpdate: (ClipParamLane, Bool) -> Void
    var onEndDrag: () -> Void = {}

    @State private var draggedKeyframeID: String?
    /// ID of the keyframe whose outgoing segment is being bent, so one drag is one undo step.
    @State private var draggedBendID: String?
    /// Handle value minus finger value when the bend drag began; see `TimelineCurveBendUI.grabOffset`.
    @State private var bendGrabOffset: Double = 0

    private var curveHeight: CGFloat { isExpanded ? 74 : 26 }
    private var keyframeDotSize: CGFloat { isExpanded ? 12 : 8 }

    private static let keyframeHitSize: CGFloat = 34
    private static let bendHandleSize: CGFloat = 9
    private static let bendHitSize: CGFloat = 30
    /// A finger wobbles a few points during a tap; below this a touch on a handle stays a tap,
    /// so a double-tap straightens instead of starting a bend.
    private static let bendDragMinimumDistance: CGFloat = 6

    /// One bend handle: the segment leaving keyframe `a` toward `b`, numbered from 1 for VoiceOver.
    private struct BendHandle: Identifiable {
        let number: Int
        let a: ParamKeyframe
        let b: ParamKeyframe
        var id: String { a.id }
    }

    private func bendHandles(_ sorted: [ParamKeyframe]) -> [BendHandle] {
        guard isExpanded, sorted.count > 1 else { return [] }
        return (0..<(sorted.count - 1)).compactMap { index in
            let a = sorted[index]
            let b = sorted[index + 1]
            guard !TimelineCurveBendUI.isFlat(a, b) else { return nil }
            return BendHandle(number: index + 1, a: a, b: b)
        }
    }

    private func point(time: Double, value: Double, in size: CGSize) -> CGPoint {
        CGPoint(x: time * size.width, y: (1 - value) * size.height)
    }

    private func nodePoint(_ keyframe: ParamKeyframe, in size: CGSize) -> CGPoint {
        let raw = point(time: keyframe.time, value: keyframe.value, in: size)
        return CGPoint(
            x: TimelineCurveBendUI.clampedNodeX(raw.x, dotSize: keyframeDotSize, width: size.width),
            y: raw.y
        )
    }

    private func handlePoint(_ handle: BendHandle, in size: CGSize) -> CGPoint {
        let mid = TimelineCurveBendUI.handlePoint(handle.a, handle.b)
        return point(time: mid.time, value: mid.value, in: size)
    }

    private func setBend(_ bend: Double, for handle: BendHandle, isFirst: Bool) {
        var next = lane
        next.setBend(bend, forSegmentStartingAt: handle.a.id)
        onUpdate(next, isFirst)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                if tileWidth >= 28 {
                    Text(lane.displayName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                if tileWidth >= 56 {
                    Spacer(minLength: 4)
                }
                if tileWidth >= 56 || tileWidth < 28 {
                    Image(systemName: lane.symbolName)
                        .font(.system(size: 11))
                        .foregroundStyle(ApexTheme.Palette.ink(0.75))
                }
            }
            .frame(maxWidth: .infinity, alignment: tileWidth < 28 ? .center : .leading)
            .frame(height: 16)
            .padding(.horizontal, tileWidth >= 56 ? 8 : (tileWidth >= 28 ? 4 : 2))
            .padding(.top, 5)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)

            GeometryReader { geo in
                let size = geo.size
                let sorted = lane.keyframes.sorted { $0.time < $1.time }
                let sortedLane: ClipParamLane = {
                    var copy = lane
                    copy.keyframes = sorted
                    return copy
                }()
                let curve = TimelineCurveBendUI.curvePoints(sortedLane).map { point(time: $0.time, value: $0.value, in: size) }
                let handles = bendHandles(sorted)
                let handleEntries = handles.map { handle -> (handle: BendHandle, point: CGPoint, hitRect: CGRect) in
                    let pt = handlePoint(handle, in: size)
                    let rect = TimelineCurveBendUI.clampedHitRect(centeredAt: pt, hitSize: Self.bendHitSize, in: size)
                    return (handle, pt, rect)
                }
                let nodePoints = sorted.map { nodePoint($0, in: size) }
                let nodeHitRects = TimelineCurveBendUI.keyframeHitRects(
                    for: nodePoints,
                    hitSize: Self.keyframeHitSize,
                    in: size
                )
                ZStack(alignment: .topLeading) {
                    // Green filled gradient under automation curve (follows bends)
                    Path { p in
                        guard let first = curve.first, let last = curve.last else { return }
                        p.move(to: CGPoint(x: first.x, y: size.height))
                        for pt in curve { p.addLine(to: pt) }
                        p.addLine(to: CGPoint(x: last.x, y: size.height))
                        p.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [ApexTheme.Palette.activeTab.opacity(0.35), ApexTheme.Palette.activeTab.opacity(0.03)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    // Crisp green curve stroke (follows bends)
                    Path { p in
                        guard let first = curve.first else { return }
                        p.move(to: first)
                        for pt in curve.dropFirst() { p.addLine(to: pt) }
                    }
                    .stroke(ApexTheme.Palette.activeTab, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

                    // Hollow round bend handles at the middle of each non-flat segment (expanded only).
                    // Drawn before the keyframe nodes so a node wins where the two overlap on short segments.
                    ForEach(handleEntries, id: \.handle.id) { entry in
                        let handle = entry.handle
                        let pt = entry.point
                        let rect = entry.hitRect
                        Color.clear
                            .frame(width: rect.width, height: rect.height)
                            .overlay {
                                Circle()
                                    .fill(ApexTheme.Palette.panel)
                                    .overlay(Circle().stroke(ApexTheme.Palette.activeTab, lineWidth: 1.5))
                                    .frame(width: Self.bendHandleSize, height: Self.bendHandleSize)
                                    .offset(x: pt.x - rect.midX, y: pt.y - rect.midY)
                                    .allowsHitTesting(false)
                            }
                            .contentShape(Rectangle())
                            .position(x: rect.midX, y: rect.midY)
                            // Double-tap straightens the segment; the single tap is swallowed so it never
                            // reaches the background tap that adds a point.
                            .onTapGesture(count: 2) {
                                guard abs(handle.a.bend) >= 1e-6 else { return }
                                setBend(0, for: handle, isFirst: true)
                            }
                            .onTapGesture(count: 1) {}
                            .gesture(
                                DragGesture(minimumDistance: Self.bendDragMinimumDistance)
                                    .onChanged { val in
                                        let height = Double(max(size.height, 1))
                                        let isFirst = draggedBendID != handle.id
                                        var grab = bendGrabOffset
                                        if isFirst {
                                            // Keep the handle under the finger where it was grabbed: the
                                            // touch area is far larger than the drawn handle.
                                            grab = TimelineCurveBendUI.grabOffset(
                                                handle.a, handle.b,
                                                grabbedAt: 1.0 - Double(val.startLocation.y) / height
                                            )
                                            bendGrabOffset = grab
                                            draggedBendID = handle.id
                                            onSelect()
                                            onBeginDrag()
                                        }
                                        let fingerValue = 1.0 - Double(val.location.y) / height
                                        let bend = TimelineCurveBendUI.bend(handle.a, handle.b, draggedTo: fingerValue + grab)
                                        setBend(bend, for: handle, isFirst: isFirst)
                                    }
                                    .onEnded { _ in
                                        if draggedBendID != nil {
                                            draggedBendID = nil
                                            onEndDrag()
                                        }
                                    }
                            )
                            .accessibilityElement()
                            .accessibilityLabel("Bend, segment \(handle.number)")
                            .accessibilityValue(TimelineCurveBendUI.accessibilityValue(forBend: handle.a.bend))
                            .accessibilityAdjustableAction { direction in
                                let step: Double
                                switch direction {
                                case .increment: step = TimelineCurveBendUI.accessibilityStep
                                case .decrement: step = -TimelineCurveBendUI.accessibilityStep
                                @unknown default: return
                                }
                                setBend(TimelineCurveBendUI.steppedBend(handle.a.bend, by: step), for: handle, isFirst: true)
                            }
                    }

                    // Draggable square keyframe nodes (hit rects stay strictly inside this tile)
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { index, kf in
                        let pt = nodePoints[index]
                        let rect = nodeHitRects[index]
                        Color.clear
                            .frame(width: rect.width, height: rect.height)
                            .overlay {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(ApexTheme.Palette.activeTab)
                                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(ApexTheme.Palette.shade(0.5), lineWidth: 1))
                                    .frame(width: keyframeDotSize, height: keyframeDotSize)
                                    .offset(x: pt.x - rect.midX, y: pt.y - rect.midY)
                                    .allowsHitTesting(false)
                            }
                            .contentShape(Rectangle())
                            .position(x: rect.midX, y: rect.midY)
                            .onTapGesture {
                                if !isExpanded { onSelect() }
                            }
                            .gesture(
                                DragGesture(minimumDistance: 1)
                                    .onChanged { val in
                                        let isFirst = draggedKeyframeID != kf.id
                                        if isFirst {
                                            draggedKeyframeID = kf.id
                                            onSelect()
                                            onBeginDrag()
                                        }
                                        let nx = SlotAdjustParams.clamp(Double(val.location.x / max(size.width, 1)), 0.0...1.0)
                                        let ny = SlotAdjustParams.clamp(1.0 - Double(val.location.y / max(size.height, 1)), 0.0...1.0)
                                        var next = lane
                                        if let idx = next.keyframes.firstIndex(where: { $0.id == kf.id }) {
                                            let isEndpoint = idx == 0 || idx == next.keyframes.count - 1
                                            next.keyframes[idx].time = isEndpoint ? next.keyframes[idx].time : nx
                                            next.keyframes[idx].value = ny
                                            next.keyframes.sort { $0.time < $1.time }
                                            onUpdate(next, isFirst)
                                        }
                                    }
                                    .onEnded { _ in
                                        if draggedKeyframeID != nil {
                                            draggedKeyframeID = nil
                                            onEndDrag()
                                        }
                                    }
                            )
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { loc in
                    if !isExpanded {
                        onSelect()
                        return
                    }
                    // Belt and braces: a tap that lands on a handle or keyframe node never adds a point,
                    // even if gesture arbitration hands it to the background.
                    if handleEntries.contains(where: { $0.hitRect.contains(loc) }) { return }
                    if nodeHitRects.contains(where: { $0.contains(loc) }) { return }
                    let nx = SlotAdjustParams.clamp(Double(loc.x / max(size.width, 1)), 0.02...0.98)
                    let ny = SlotAdjustParams.clamp(1.0 - Double(loc.y / max(size.height, 1)), 0.0...1.0)
                    var next = lane
                    // Explicit value: the point lands where tapped and other segments keep their bends.
                    next.insertKeyframe(time: nx, value: ny)
                    onUpdate(next, true)
                }
            }
            .frame(height: curveHeight)
            .padding(.bottom, 6)
        }
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isExpanded ? ApexTheme.Palette.activeTab : ApexTheme.Palette.wash(0.12), lineWidth: 1)
        )
    }
}

// MARK: - Add to Timeline Sheet (Music + Scenes)

private struct AddToTimelineSheet: View {
    let scenes: [SceneCardModel]
    let onImportMusic: () -> Void
    let onAppendScene: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Add to Timeline")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.ink)
                    .padding(.top, 14)

                Button(action: onImportMusic) {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(ApexTheme.Palette.action)
                                .frame(width: 62, height: 40)
                            Image(systemName: "music.note")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(ApexTheme.Palette.onAction)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Music")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(ApexTheme.Palette.ink)
                            Text("Import an audio file")
                                .font(.system(size: 12))
                                .foregroundStyle(ApexTheme.Palette.textSecondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "plus.circle")
                            .font(.system(size: 20))
                            .foregroundStyle(ApexTheme.Palette.activeTabOnSurface)
                    }
                    .padding(12)
                    .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(ApexPressStyle())

                ForEach(scenes) { scene in
                    Button { onAppendScene(scene.id) } label: {
                        HStack(spacing: 14) {
                            Group {
                                if let img = scene.thumbnail {
                                    Image(uiImage: img).resizable().scaledToFill()
                                } else {
                                    ShowSceneColor.color(scene.colorIndex).opacity(0.6)
                                }
                            }
                            .frame(width: 62, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(scene.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ApexTheme.Palette.ink)
                                Text("\(scene.visualCount) visual\(scene.visualCount == 1 ? "" : "s")")
                                    .font(.system(size: 12))
                                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "plus.circle")
                                .font(.system(size: 20))
                                .foregroundStyle(ApexTheme.Palette.activeTabOnSurface)
                        }
                        .padding(12)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(ApexPressStyle())
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background(ApexTheme.Palette.raised.ignoresSafeArea())
    }
}

// MARK: - Duration Wheel Picker Sheet (Exact Lazy Lighting `Edit` modal)

private struct ClipDurationPickerSheet: View {
    let initialTicks: Int64
    let onCommit: (Int64) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var hours: Int
    @State private var minutes: Int
    @State private var seconds: Int

    init(initialTicks: Int64, onCommit: @escaping (Int64) -> Void) {
        self.initialTicks = initialTicks
        self.onCommit = onCommit
        let total = max(1, Int(ShowTime.seconds(initialTicks).rounded()))
        _hours = State(initialValue: total / 3600)
        _minutes = State(initialValue: (total % 3600) / 60)
        _seconds = State(initialValue: total % 60)
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("Duration")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(ApexTheme.Palette.ink)
                .padding(.top, 16)

            HStack(spacing: 0) {
                Picker("Hours", selection: $hours) {
                    ForEach(0..<10, id: \.self) { Text("\($0) h").tag($0) }
                }
                .pickerStyle(.wheel)
                Picker("Minutes", selection: $minutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) m").tag($0) }
                }
                .pickerStyle(.wheel)
                Picker("Seconds", selection: $seconds) {
                    ForEach(0..<60, id: \.self) { Text("\($0) s").tag($0) }
                }
                .pickerStyle(.wheel)
            }
            .frame(height: 170)

            Button {
                let totalSec = max(1, hours * 3600 + minutes * 60 + seconds)
                onCommit(Int64(totalSec) * ShowTime.ticksPerSecond)
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.onAction)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(ApexPressStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .background(ApexTheme.Palette.raised.ignoresSafeArea())
    }
}

// MARK: - Color Picker & Add Param Lane Sheets

private struct SceneColorSheetID: Identifiable { let id: String }

private struct ClipColorPickerSheet: View {
    let selectedIndex: Int
    let onPick: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Scene Color")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(ApexTheme.Palette.ink)
                .padding(.top, 16)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                ForEach(0..<ShowSceneColor.count, id: \.self) { idx in
                    Button { onPick(idx) } label: {
                        Circle()
                            .fill(ShowSceneColor.color(idx))
                            .frame(width: 44, height: 44)
                            .overlay {
                                if ShowSceneColor.wrapped(selectedIndex) == idx {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(ApexTheme.Palette.stageInk)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(ShowSceneColor.name(idx))
                }
            }
            .padding(.horizontal, 24)
            Spacer(minLength: 0)
        }
        .background(ApexTheme.Palette.raised.ignoresSafeArea())
    }
}

private struct AddParamLaneSheet: View {
    let onPick: (TimelineParamKind) -> Void

    var body: some View {
        NavigationStack {
            List(TimelineParamKind.allCases) { param in
                Button { onPick(param) } label: {
                    Label(param.displayName, systemImage: param.symbolName)
                        .foregroundStyle(ApexTheme.Palette.ink)
                }
                .listRowBackground(ApexTheme.Palette.panel)
            }
            .scrollContentBackground(.hidden)
            .background(ApexTheme.Palette.base)
            .navigationTitle("Animate Parameter")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct AddEffectLaneSheet: View {
    let onPick: (EffectCurveTarget) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(PostFXKind.allCases) { kind in
                    Section {
                        ForEach(kind.curveDials) { dial in
                            Button { onPick(EffectCurveTarget(kind: kind, key: dial.key)) } label: {
                                Text(dial.label).foregroundStyle(ApexTheme.Palette.ink)
                            }
                            .accessibilityLabel("\(kind.displayName) \(dial.label)")
                            .listRowBackground(ApexTheme.Palette.panel)
                        }
                    } header: {
                        Label(kind.displayName, systemImage: kind.symbolName)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(ApexTheme.Palette.base)
            .navigationTitle("Animate Effect")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct DimWhenDisabledStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.35)
    }
}

/// Frames (in the timeline's root space) that the floating `+` must not cover.
private struct FloatingButtonObstacleKey: PreferenceKey {
    static let defaultValue: [CGRect] = []
    static func reduce(value: inout [CGRect], nextValue: () -> [CGRect]) {
        value.append(contentsOf: nextValue())
    }
}

private extension View {
    /// Reports this view's on-screen frame so the floating `+` steps aside rather than covering it.
    /// Apply before any `.offset` so the reported frame includes it.
    func floatingButtonObstacle(in space: String, when active: Bool = true) -> some View {
        background(GeometryReader { geo in
            Color.clear.preference(
                key: FloatingButtonObstacleKey.self,
                value: active ? [geo.frame(in: .named(space))] : []
            )
        })
    }
}
