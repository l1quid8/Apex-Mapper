import SwiftUI
import ApexCore


/// Show timeline under the preview: transport, zoomable ruler with playhead, clip track and clip toolbar.
struct ShowTimelineView: View {
    let state: ShowViewState
    let actions: ShowActions

    @State private var pointsPerSecond: CGFloat = ShowTimelineMath.defaultPointsPerSecond
    @GestureState private var pinchScale: CGFloat = 1
    @State private var selectedClipID: String?
    @State private var errorMessage: String?

    // Trim session (one gesture = one begin/end pair).
    @State private var trimSession: TrimSession?
    @GestureState private var trimActive = false
    // Move session.
    @State private var moveSession: MoveSession?
    @GestureState private var moveActive = false

    private struct TrimSession { let clipID: String; let originalDuration: Int64; var lastSent: Int64 }
    private struct MoveSession { let clipID: String; let fromIndex: Int; var translation: CGFloat }

    private let leadingInset: CGFloat = ApexTheme.Space.l
    private let trailingPadding: CGFloat = 120
    private let rulerHeight: CGFloat = 28
    private let trackHeight: CGFloat = 56
    private static let trackSpace = "showTimelineTrack"

    private var pps: CGFloat {
        // Bound the scrollable surface even when importing exceptionally long shows.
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
            Divider().overlay(ApexTheme.Palette.hairline)
            timelineScroller
            Divider().overlay(ApexTheme.Palette.hairline)
            if let clip = selectedClip, let index = state.clips.firstIndex(where: { $0.id == clip.id }) {
                HStack(spacing: 4) {
                    iconButton("arrow.left", label: "Move clip earlier") { actions.moveClip(clip.id, index - 1) }
                        .disabled(index == 0)
                    iconButton("arrow.right", label: "Move clip later") { actions.moveClip(clip.id, index + 1) }
                        .disabled(index + 1 >= state.clips.count)
                    Spacer()
                    iconButton("minus.circle", label: "Shorten by half a second") {
                        actions.trimClip(clip.id, max(ShowTimelineMath.minimumClipTicks, clip.durationTicks - 300))
                    }
                    .disabled(clip.durationTicks <= ShowTimelineMath.minimumClipTicks)
                    Text(ShowTime.timecode(clip.durationTicks))
                        .font(ApexTheme.numberFont(14))
                        .lineLimit(1)
                        .accessibilityLabel("Clip duration")
                    iconButton("plus.circle", label: "Extend by half a second") {
                        extend(clip)
                    }
                    Spacer()
                    iconButton("xmark", label: "Deselect clip") { selectedClipID = nil }
                }
                .padding(.horizontal, 8)
            } else {
                HStack {
                    Text(state.clips.isEmpty ? "No clips yet" : "Tap to edit · Hold to reorder")
                        .font(.footnote)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                    Spacer()
                    history
                }
                .padding(.horizontal, 12)
            }
            clipToolbar
        }
        .background(ApexTheme.Palette.panel)
        .alert("Can't Split Clip", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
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

    // MARK: Transport

    private var transportBar: some View {
        HStack(spacing: ApexTheme.Space.xs) {
            iconButton("backward.end.fill", label: "Restart", action: actions.restart)
            iconButton(state.transport.isPlaying ? "pause.fill" : "play.fill",
                       label: state.transport.isPlaying ? "Pause" : "Play",
                       tint: ApexTheme.Palette.action) {
                state.transport.isPlaying ? actions.pause() : actions.play()
            }
            .disabled(state.clips.isEmpty)
            iconButton("repeat", label: "Loop",
                       tint: state.transport.isLooping ? ApexTheme.Palette.activeTab : ApexTheme.Palette.textSecondary) {
                actions.setLooping(!state.transport.isLooping)
            }
            .accessibilityValue(state.transport.isLooping ? "On" : "Off")
            .accessibilityAddTraits(state.transport.isLooping ? .isSelected : [])

            Spacer(minLength: ApexTheme.Space.s)

            HStack(spacing: 4) {
                Text(ShowTime.timecode(state.transport.playheadTicks))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Text("/")
                    .foregroundStyle(ApexTheme.Palette.textTertiary)
                Text(ShowTime.timecode(totalTicks))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            .font(.system(size: 14, weight: .medium, design: .monospaced))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Time")
            .accessibilityValue("\(ShowTime.timecode(state.transport.playheadTicks)) of \(ShowTime.timecode(totalTicks))")
        }
        .padding(.horizontal, ApexTheme.Space.s)
    }

    private func iconButton(_ systemImage: String, label: String, tint: Color = ApexTheme.Palette.textPrimary,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(DimWhenDisabledStyle())
        .accessibilityLabel(label)
    }

    // MARK: Scroller

    private var timelineScroller: some View {
        GeometryReader { geo in
            let contentWidth = max(geo.size.width,
                                   ShowTimelineMath.x(forTicks: totalTicks, pointsPerSecond: pps,
                                                      leadingInset: leadingInset) + trailingPadding)
            let pageWidth = max(geo.size.width * 0.75, 160)
            let pages = max(1, Int(ceil(contentWidth / pageWidth)))
            let currentPage = min(pages - 1, Int(ShowTimelineMath.width(
                forTicks: state.transport.playheadTicks, pointsPerSecond: pps) / pageWidth))
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    ZStack(alignment: .topLeading) {
                        VStack(spacing: 0) {
                            ruler(width: contentWidth, pageWidth: pageWidth, pages: pages)
                            track(width: contentWidth)
                        }
                        playhead
                    }
                    .frame(width: contentWidth, alignment: .leading)
                }
                .onChange(of: currentPage) { _, page in
                    if state.transport.isPlaying || state.transport.playheadTicks == 0 {
                        proxy.scrollTo(page, anchor: .leading)
                    }
                }
                .onChange(of: state.transport.isPlaying, initial: true) { _, playing in
                    if playing || state.transport.playheadTicks > 0 { proxy.scrollTo(currentPage, anchor: .leading) }
                }
                .simultaneousGesture(
                    MagnifyGesture()
                        .updating($pinchScale) { value, scale, _ in scale = value.magnification }
                        .onEnded { value in
                            pointsPerSecond = ShowTimelineMath.clampedZoom(pointsPerSecond * value.magnification)
                        }
                )
            }
        }
        .frame(height: rulerHeight + trackHeight + ApexTheme.Space.m * 2)
    }

    // Separate pages keep the backing stores small and provide stable scroll targets.
    private func ruler(width: CGFloat, pageWidth: CGFloat, pages: Int) -> some View {
        let major = ShowTimelineMath.majorTickInterval(pointsPerSecond: pps)
        let minor = major <= 1 ? major / 2 : (major == 2 ? 1 : major / 5)
        return LazyHStack(spacing: 0) {
            ForEach(0..<pages, id: \.self) { page in
                rulerPage(page: page, totalWidth: width, pageWidth: pageWidth, major: major, minor: minor)
            }
        }
        .frame(width: width, height: rulerHeight + ApexTheme.Space.m)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if state.transport.isPlaying { actions.pause() }
                    actions.seek(ShowTimelineMath.ticks(forX: value.location.x, pointsPerSecond: pps,
                                                        leadingInset: leadingInset, totalTicks: totalTicks))
                }
        )
        .accessibilityElement()
        .accessibilityLabel("Playhead")
        .accessibilityValue(ShowTime.timecode(state.transport.playheadTicks))
        .accessibilityHint("Swipe up or down to move one second. Drag to scrub.")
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
        let first = max(0, Int(floor((Double(origin - leadingInset) - 80.0) / tickSpacing)))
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
                context.stroke(line, with: .color(.white.opacity(isMajor ? 0.65 : 0.32)), lineWidth: 1)
                if isMajor {
                    let label = Text(ShowTimelineMath.rulerLabel(seconds: seconds))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundColor(ApexTheme.Palette.textSecondary)
                    context.draw(label, at: CGPoint(x: x + 3, y: 2), anchor: .topLeading)
                }
            }
        }
        .frame(width: pageSpan)
        .id(page)
    }

    private var playhead: some View {
        let x = ShowTimelineMath.x(forTicks: state.transport.playheadTicks, pointsPerSecond: pps,
                                   leadingInset: leadingInset)
        return ZStack(alignment: .top) {
            Rectangle()
                .fill(ApexTheme.Palette.live)
                .frame(width: 2)
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 10))
                .foregroundStyle(ApexTheme.Palette.live)
                .offset(y: rulerHeight - 4)
        }
        .frame(width: 12, height: rulerHeight + trackHeight + ApexTheme.Space.m * 2)
        .offset(x: x - 6)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Track

    private func track(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if state.clips.isEmpty {
                Text("Tap Add clip to start your show.")
                    .font(.footnote)
                    .foregroundStyle(ApexTheme.Palette.textTertiary)
                    .frame(height: trackHeight)
                    .padding(.leading, leadingInset)
            }
            ForEach(Array(state.clips.enumerated()), id: \.element.id) { index, clip in
                clipBlock(clip, index: index)
            }
        }
        .frame(width: width, height: trackHeight, alignment: .topLeading)
        .padding(.bottom, ApexTheme.Space.m)
        .coordinateSpace(name: Self.trackSpace)
        .contentShape(Rectangle())
        .onTapGesture { selectedClipID = nil }
    }

    private func scene(for clip: TimelineClipModel) -> SceneCardModel? {
        state.scenes.first { $0.id == clip.sceneID }
    }

    @ViewBuilder
    private func clipBlock(_ clip: TimelineClipModel, index: Int) -> some View {
        let scene = scene(for: clip)
        let colour = ShowSceneColor.color(scene?.colorIndex ?? 0)
        let isSelected = clip.id == selectedClipID
        let isMoving = moveSession?.clipID == clip.id
        let width = max(4, ShowTimelineMath.width(forTicks: clip.durationTicks, pointsPerSecond: pps))
        let x = ShowTimelineMath.x(forTicks: clip.startTicks, pointsPerSecond: pps, leadingInset: leadingInset)
            + (isMoving ? moveSession?.translation ?? 0 : 0)

        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 6)
                .fill(colour.opacity(isSelected ? 0.95 : 0.7))
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(isSelected ? Color.white : Color.black.opacity(0.35), lineWidth: isSelected ? 2 : 1)
            Text(scene?.name ?? "Missing scene")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .shadow(color: .black, radius: 1)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .padding(.trailing, isSelected ? 14 : 0)
                .frame(width: width, alignment: .leading)
                .clipped()
            if isSelected { trimHandle(clip, width: width) }
        }
        .frame(width: width, height: trackHeight)
        .scaleEffect(isMoving ? 1.04 : 1)
        .shadow(color: .black.opacity(isMoving ? 0.5 : 0), radius: 6)
        .zIndex(isMoving ? 2 : (isSelected ? 1 : 0))
        .contentShape(Rectangle())
        .onTapGesture { selectedClipID = clip.id }
        .gesture(moveGesture(clip, index: index))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(scene?.name ?? "Missing scene") clip \(index + 1) of \(state.clips.count)")
        .accessibilityValue("\(ShowTimelineMath.spokenDuration(clip.durationTicks)), starts at \(ShowTime.timecode(clip.startTicks))")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityHint("Double-tap to select. Use actions to move, trim or split.")
        .accessibilityAction { selectedClipID = clip.id }
        .accessibilityAction(named: "Move left") {
            if index > 0 { editing { actions.moveClip(clip.id, index - 1) } }
        }
        .accessibilityAction(named: "Move right") {
            if index < state.clips.count - 1 { editing { actions.moveClip(clip.id, index + 1) } }
        }
        .accessibilityAction(named: "Trim longer by 0.5 seconds") {
            editing { extend(clip) }
        }
        .accessibilityAction(named: "Trim shorter by 0.5 seconds") {
            let shorter = max(ShowTimelineMath.minimumClipTicks,
                              clip.durationTicks - ShowTimelineMath.accessibilityTrimStepTicks)
            if shorter != clip.durationTicks { editing { actions.trimClip(clip.id, shorter) } }
        }
        .accessibilityAction(named: "Split at playhead") { split(clip) }
        // Move the hit region together with the block, including all its gestures.
        .offset(x: x)
        .id(clip.id)
    }

    private func trimHandle(_ clip: TimelineClipModel, width: CGFloat) -> some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            ZStack {
                Color.clear
                Capsule()
                    .fill(Color.white)
                    .frame(width: 4, height: trackHeight * 0.5)
            }
            .frame(width: 22, height: ApexTheme.minTarget)
            // Widen the touch area past the visible edge to reach 44 pt.
            .contentShape(Rectangle().inset(by: -11))
            .highPriorityGesture(trimGesture(clip))
            .accessibilityHidden(true)
        }
        .frame(width: width)
    }

    // MARK: Gestures

    private func trimGesture(_ clip: TimelineClipModel) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named(Self.trackSpace))
            .updating($trimActive) { _, active, _ in active = true }
            .onChanged { value in
                if trimSession == nil {
                    actions.beginTimelineEdit()
                    trimSession = TrimSession(clipID: clip.id, originalDuration: clip.durationTicks,
                                              lastSent: clip.durationTicks)
                }
                guard var session = trimSession else { return }
                let duration = ShowTimelineMath.trimmedDuration(original: session.originalDuration,
                                                                translation: value.translation.width,
                                                                pointsPerSecond: pps)
                if duration != session.lastSent {
                    actions.trimClip(session.clipID, duration)
                    session.lastSent = duration
                    trimSession = session
                }
            }
            .onEnded { _ in finishTrim() }
    }

    private func extend(_ clip: TimelineClipModel) {
        let (next, overflow) = clip.durationTicks.addingReportingOverflow(ShowTimelineMath.accessibilityTrimStepTicks)
        if !overflow { actions.trimClip(clip.id, next) }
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
        let target = ShowTimelineMath.reorderTargetIndex(draggingIndex: session.fromIndex,
                                                         translation: session.translation,
                                                         clips: state.clips, pointsPerSecond: pps)
        if target != session.fromIndex { actions.moveClip(session.clipID, target) }
        actions.endTimelineEdit()
    }

    /// Wraps a discrete edit (VoiceOver action or toolbar) in one undo entry.
    private func editing(_ body: () -> Void) {
        actions.beginTimelineEdit()
        body()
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

    // MARK: Clip toolbar

    private var clipToolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.xs) {
                if let clip = selectedClip {
                    let canSplit = ShowTimelineMath.canSplit(clip, at: state.transport.playheadTicks)
                    toolbarButton("Split", systemImage: "scissors") { split(clip) }
                        .disabled(!canSplit)
                        .accessibilityHint(canSplit ? "Splits the clip at the playhead" : "Move the playhead inside the clip first")
                    toolbarButton("Duplicate", systemImage: "plus.square.on.square") { actions.duplicateClip(clip.id) }
                    toolbarButton("Remove", systemImage: "trash", tint: ApexTheme.Palette.destructive) {
                        actions.removeClip(clip.id)
                        selectedClipID = nil
                    }
                    toolbarButton("Open Scene", systemImage: "slider.horizontal.3") { actions.openClipScene(clip.id) }
                    if let uses = scene(for: clip)?.useCount, uses > 1 {
                        toolbarButton("Make Unique (\(uses) uses share this scene)", systemImage: "square.on.square.dashed") {
                            actions.makeUnique(clip.id)
                        }
                        .accessibilityHint("Edits to this scene currently change \(uses) clips. Gives this clip its own copy.")
                    }
                } else {
                    Text("Pinch to zoom · Drag the ruler to scrub")
                        .font(.footnote)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .padding(.horizontal, 8)
                }
                if selectedClip != nil {
                    history
                }
            }
            .padding(.horizontal, ApexTheme.Space.s)
        }
        .frame(height: ApexTheme.minTarget + ApexTheme.Space.s)
    }

    private var history: some View {
        HStack(spacing: 2) {
            iconButton("arrow.uturn.backward", label: "Undo timeline edit", action: actions.undo)
                .disabled(!state.canUndo)
                .opacity(state.canUndo ? 1 : 0.35)
            iconButton("arrow.uturn.forward", label: "Redo timeline edit", action: actions.redo)
                .disabled(!state.canRedo)
                .opacity(state.canRedo ? 1 : 0.35)
        }
        .background(ApexTheme.Palette.raised, in: Capsule())
    }

    private func toolbarButton(_ title: String, systemImage: String, tint: Color = ApexTheme.Palette.textPrimary,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(tint)
                .padding(.horizontal, ApexTheme.Space.m)
                .frame(minHeight: ApexTheme.minTarget)
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s))
                .contentShape(Rectangle())
        }
        .buttonStyle(DimWhenDisabledStyle())
    }
}

private struct DimWhenDisabledStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(isEnabled ? (configuration.isPressed ? 0.6 : 1) : 0.35)
    }
}

#if DEBUG
private struct TimelinePreviewHarness: View {
    @State private var model = ShowPreviewModel()
    @State private var showScenes = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                let active = model.state.scenes.first { $0.id == model.state.activeSceneID }
                SceneChip(name: active?.name ?? "No Scene", colorIndex: active?.colorIndex ?? 0) { showScenes = true }
                Spacer()
            }
            .padding(ApexTheme.Space.s)
            ApexTheme.Palette.stage
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .overlay(Text("Preview").foregroundStyle(ApexTheme.Palette.textTertiary))
            ShowTimelineView(state: model.state, actions: model.actions)
            Spacer()
        }
        .background(ApexTheme.Palette.base)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showScenes) {
            ScenesSheet(state: model.state, actions: model.actions)
        }
    }
}

#Preview("Timeline") {
    TimelinePreviewHarness()
}

#Preview("Timeline empty") {
    ShowTimelineView(state: ShowViewState(scenes: ShowFixtures.state.scenes, activeSceneID: "scene-a",
                                      clips: [], transport: TransportState()),
                 actions: ShowActions())
        .preferredColorScheme(.dark)
}
#endif
