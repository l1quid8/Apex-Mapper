import ApexCore
import SwiftUI

// A read-only control surface. Never import a desktop snapshot into ProjectStore,
// write mobile recovery, or use mobile media as a fallback.
struct RemoteSnapshot: Decodable {
    struct Point: Decodable { let x, y: Double }
    struct Surface: Decodable, Identifiable {
        let id, name: String
        let points: [Point]
    }
    struct Entry: Decodable, Identifiable {
        let id, name: String
        let visible: Bool?
    }
    struct Source: Decodable { let kind, name, title: String }
    struct Effect: Decodable {
        let kind, label: String
        let enabled: Bool
        let amount: Double
    }
    struct Clip: Decodable, Identifiable {
        let id, sceneID: String
        let durationTicks: Int
    }
    struct Parameters: Decodable {
        let hue, saturation, speed, density, brightness, glow: Double
        var value: SlotAdjustParams {
            SlotAdjustParams(
                speed: speed, density: density, glow: glow, hue: hue,
                saturation: saturation, brightness: brightness)
        }
    }
    let project, active: String
    let revision, ticks, duration: Int
    let output: Point
    let undo, redo, playing, loop: Bool
    let surfaces: [Surface]
    let surface, layer, clip, audio: String?
    let layers, scenes: [Entry]
    let sources: [Source]
    let effects: [Effect]
    let params: Parameters?
    let masks: [String]?
    let inverse: Bool?
    let opacity: Double?
    let clips: [Clip]
    let corner: Int
    var selected: Surface? { surfaces.first { $0.id == surface } }
    var index: Int { (0..<4).contains(corner) ? corner : 0 }
    var point: Point? {
        guard let points = selected?.points, points.indices.contains(index) else { return nil }
        return points[index]
    }
    func sceneName(_ id: String) -> String { scenes.first { $0.id == id }?.name ?? "Scene" }

    static func decode(_ raw: [String: Any]?) -> Self? {
        guard let raw, JSONSerialization.isValidJSONObject(raw),
            let data = try? JSONSerialization.data(withJSONObject: raw),
            let value = try? JSONDecoder().decode(Self.self, from: data),
            value.output.x > 0, value.output.y > 0
        else { return nil }
        return value
    }
}

struct RemoteWorkspaceView: View {
    let tab: FocusTab
    @ObservedObject private var remote = RemoteSession.shared

    var body: some View {
        if let state = RemoteSnapshot.decode(remote.snapshot) {
            RemoteControls(tab: tab, state: state, remote: remote)
                .id([remote.selectedID ?? "", remote.state, String(remote.gestureCancelGeneration), tab.rawValue])
                .disabled(!remote.canEdit)
                .opacity(remote.canEdit ? 1 : 0.52)
        } else {
            ContentUnavailableView(
                "Waiting for desktop", systemImage: "desktopcomputer",
                description: Text(remote.message))
        }
    }
}

private struct RemoteControls: View {
    typealias Palette = FocusTheme.Palette
    let tab: FocusTab
    let state: RemoteSnapshot
    @ObservedObject var remote: RemoteSession
    @Environment(\.verticalSizeClass) private var height
    @State private var mode = "Warp"
    @State private var precision = false
    @State private var snap = true
    @State private var pair = FocusXYPair.color
    @State private var transition = "Cut"
    @State private var preview = 0.33
    @State private var showFX = false
    @State private var editing: RemoteSnapshot.Clip?
    @State private var drag: Drag?
    @State private var liveParams: SlotAdjustParams?
    @State private var scrub: Double?
    @GestureState private var mapDragging = false
    private let corners = ["Top left", "Top right", "Bottom right", "Bottom left"]

    // Freeze target, gesture origin and revision at touch-down. A late finger
    // event must never use a fresh target after an edit, transfer or reconnect.
    struct Drag {
        let id = UUID().uuidString
        let type: String
        let origin: RemoteSnapshot
        var sequence = 0
        var latest: [String: Any] = [:]
    }

    private func send(_ type: String, _ values: [String: Any] = [:], origin: RemoteSnapshot? = nil) {
        guard remote.canEdit else { return }
        let s = origin ?? state
        var command: [String: Any] = [
            "type": type, "revision": s.revision, "corner": s.index,
            "scene": s.active, "layer": s.layer ?? "", "surface": s.surface ?? "",
        ]
        command.merge(values) { _, new in new }
        remote.send(command)
    }

    private func sample(_ type: String, _ values: [String: Any], final: Bool = false) {
        // A fresh target or a desktop revision bump (its gesture timed out) invalidates the
        // open gesture: start over at seq 0 instead of reusing a stale origin.
        if let open = drag, open.type != type || open.origin.revision != state.revision {
            drag = nil
        }
        var current = drag ?? Drag(type: type, origin: state)
        var data = values
        data["gesture"] = current.id
        data["seq"] = current.sequence
        data["final"] = final
        send(type, data, origin: current.origin)
        current.latest = values
        current.sequence += 1
        drag = final ? nil : current
    }

    private func finish(_ type: String) {
        if let drag { sample(type, drag.latest, final: true) }
        liveParams = nil
    }

    var body: some View {
        GeometryReader { box in
            if height == .compact || box.size.width > box.size.height {
                HStack(spacing: 12) {
                    monitor.frame(width: box.size.width * 0.4)
                    deck
                }
            } else {
                VStack(spacing: 8) {
                    monitor.frame(height: max(80, box.size.height * preview))
                    deck
                }
            }
        }
        .padding(.horizontal, 10)
        .tint(Palette.voltSurface)
        .onChange(of: state.revision) { _, _ in
            // The desktop already closed its side of the gesture. Drop ours so the next
            // frame starts a clean gesture instead of replaying a stale revision.
            liveParams = nil
            drag = nil
            scrub = nil
        }
    }

    private var monitor: some View {
        VStack(spacing: 4) {
            HStack {
                Text(state.project).lineLimit(1)
                Spacer()
                Button("Undo", systemImage: "arrow.uturn.backward") { send("undo") }.disabled(!state.undo)
                Button("Redo", systemImage: "arrow.uturn.forward") { send("redo") }.disabled(!state.redo)
            }
            .labelStyle(.iconOnly).buttonStyle(.bordered)
            Canvas { context, size in
                for surface in state.surfaces where surface.points.count == 4 {
                    let selected = state.surface == surface.id
                    let vertices = surface.points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                    var path = Path()
                    path.addLines(vertices)
                    path.closeSubpath()
                    context.fill(path, with: .color(selected ? Palette.cyan.opacity(0.20) : .white.opacity(0.08)))
                    context.stroke(
                        path, with: .color(selected ? Palette.cyan : .white.opacity(0.6)), lineWidth: 1.5)
                    if selected {
                        for (i, p) in vertices.enumerated() {
                            let dot = Path(ellipseIn: CGRect(x: p.x - 5, y: p.y - 5, width: 10, height: 10))
                            context.fill(dot, with: .color(i == state.index ? Palette.volt : .white))
                        }
                    }
                }
            }
            .aspectRatio(state.output.x / state.output.y, contentMode: .fit)
            .accessibilityLabel("Desktop geometry, " + (state.selected?.name ?? "No surface"))
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private var deck: some View {
        ScrollView {
            VStack(spacing: 10) {
                switch tab {
                case .map: map
                case .play: play
                case .show: show
                }
            }.padding(12)
        }
        .background(Palette.deckCard, in: RoundedRectangle(cornerRadius: FocusTheme.Radius.deck))
        .buttonStyle(.bordered)
        .font(.subheadline.weight(.medium))
    }

    @ViewBuilder private var map: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(state.surfaces) { surface in
                    Button(surface.name) { send("surface", ["surface": surface.id]) }
                        .tint(surface.id == state.surface ? Palette.voltSurface : Palette.textSecondary)
                }
            }
        }
        if let point = state.point {
            Picker("Tool", selection: $mode) {
                ForEach(["Position", "Warp", "Mask"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented)
            if mode == "Mask" {
                Text(state.layers.first { $0.id == state.layer }?.name ?? "No active layer")
                Button(state.masks?.contains(state.surface ?? "") == true ? "Remove mask" : "Use surface as mask") {
                    send("mask")
                }
                Button(state.inverse == true ? "Restore mask" : "Invert mask") { send("inverse") }
            }
            HStack {
                Menu(corners[state.index]) {
                    ForEach(corners.indices, id: \.self) { i in
                        Button(corners[i]) { send("corner", ["corner": i]) }
                    }
                }
                Spacer()
                Text(String(format: "%.0f × %.0f px", point.x * state.output.x, point.y * state.output.y))
                    .font(.caption.monospacedDigit())
            }
            GeometryReader { box in
                ZStack {
                    RoundedRectangle(cornerRadius: 18).fill(Palette.chip)
                    Image(systemName: "scope").font(.title2).foregroundStyle(Palette.voltSurface)
                    Text(mode == "Position" ? "Drag to move surface" : "Drag to move corner")
                        .font(.caption).foregroundStyle(Palette.textSecondary).offset(y: 38)
                }
                .contentShape(Rectangle())
                .highPriorityGesture(
                    DragGesture(minimumDistance: 0)
                        .updating($mapDragging) { _, active, _ in active = true }
                        .onChanged { move($0.translation, box.size, false) }
                        .onEnded { move($0.translation, box.size, true) })
            }
            .frame(height: height == .compact ? 124 : 155)
            // A stolen pan cancels the gesture without `onEnded`, so close the gesture here.
            .onChange(of: mapDragging) { _, active in
                if !active { finish("move") }
            }
            HStack {
                Button("Snap") { snap.toggle() }.tint(snap ? Palette.voltSurface : Palette.textSecondary)
                if precision {
                    ForEach(["left", "up", "down", "right"], id: \.self) { direction in
                        Button("Nudge " + direction, systemImage: "arrow." + direction) {
                            let dx = direction == "left" ? -1 : direction == "right" ? 1 : 0
                            let dy = direction == "up" ? -1 : direction == "down" ? 1 : 0
                            send("nudge", ["x": dx, "y": dy, "whole": mode == "Position"])
                        }.labelStyle(.iconOnly).controlSize(.small)
                    }
                }
                Spacer(minLength: 0)
                Button(precision ? "1 px" : "Precision") { precision.toggle() }
            }
        } else {
            Text("Select a desktop surface")
        }
    }

    private func move(_ delta: CGSize, _ size: CGSize, _ final: Bool) {
        guard let origin = (drag?.origin ?? state).point else { return }
        let gain = precision ? 0.08 : 1.0
        let x = origin.x + gain * delta.width / max(1, size.width)
        let y = origin.y + gain * delta.height / max(1, size.height)
        sample("move", ["x": x, "y": y, "snap": snap && !precision, "whole": mode == "Position"], final: final)
    }

    @ViewBuilder private var play: some View {
        if let layer = state.layers.first(where: { $0.id == state.layer }) {
            HStack {
                Menu {
                    ForEach(state.sources.indices, id: \.self) { index in
                        let source = state.sources[index]
                        Button(source.title) { send("source", ["name": source.name, "kind": source.kind]) }
                    }
                } label: {
                    Label(layer.name, systemImage: "photo.on.rectangle").lineLimit(1)
                }
                Spacer()
                Menu {
                    ForEach(state.layers) { item in
                        Button(item.name, systemImage: item.id == layer.id ? "checkmark" : "square") {
                            send("layer", ["layer": item.id])
                        }
                    }
                    Divider()
                    Button(layer.visible == true ? "Hide layer" : "Show layer") { send("visibility") }
                } label: {
                    Label("Layers", systemImage: "square.3.layers.3d").labelStyle(.iconOnly)
                }
                Button("FX") { showFX = true }
            }
            FocusXYPadView(
                selectedPair: $pair, params: liveParams ?? state.params?.value ?? .default,
                update: { params, discrete in
                    let point = pair.normalizedPoint(from: params)
                    let index = FocusXYPair.allCases.firstIndex(of: pair) ?? 0
                    liveParams = discrete ? nil : params
                    sample("xy", ["pair": index, "x": point.x, "y": point.y], final: discrete)
                }, end: { finish("xy") }
            )
            .frame(height: 246)
            amountSlider("Opacity", type: "opacity", value: state.opacity ?? 1)
                .sheet(isPresented: $showFX) {
                    NavigationStack {
                        List(state.effects, id: \.kind) { effect in
                            Toggle(
                                effect.label,
                                isOn: Binding(
                                    get: { effect.enabled },
                                    set: { _ in send("fx", ["effect": effect.kind]) }))
                            if effect.enabled {
                                amountSlider(
                                    "Intensity", type: "intensity", value: effect.amount, effect: effect.kind)
                            }
                        }
                        .navigationTitle("Effects")
                        .toolbar { Button("Done") { showFX = false } }
                    }
                }
        } else {
            Text("Select a layer on the desktop")
        }
    }

    private func amountSlider(_ label: String, type: String, value: Double, effect: String = "") -> some View {
        let amount =
            drag?.latest["effect"] as? String == effect ? drag?.latest["amount"] as? Double ?? value : value
        return HStack {
            Text(label)
            Slider(
                value: Binding(
                    get: { amount },
                    set: {
                        sample(type, ["amount": $0, "effect": effect])
                    }), in: 0...1, onEditingChanged: { editing in if !editing { finish(type) } }
            )
            .accessibilityLabel(label)
            Text(amount, format: .percent.precision(.fractionLength(0))).monospacedDigit()
        }
    }

    private var show: some View {
        VStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(state.scenes) { scene in
                        Button(scene.name) { send("recall", ["id": scene.id, "transition": transition]) }
                            .tint(scene.id == state.active ? Palette.voltSurface : Palette.textSecondary)
                    }
                }
            }
            HStack {
                Button("Start", systemImage: "backward.end.fill") { send("seek", ["ticks": 0]) }
                Button(state.playing ? "Pause" : "Play", systemImage: state.playing ? "pause.fill" : "play.fill") {
                    send("playing", ["on": !state.playing])
                }
                Text(String(format: "%02d:%04.1f", state.ticks / 36000, Double(state.ticks % 36000) / 600))
                    .font(.body.monospacedDigit())
                Button("Loop", systemImage: "repeat") { send("loop", ["on": !state.loop]) }
                    .tint(state.loop ? Palette.voltSurface : Palette.textSecondary)
                Spacer()
                Menu {
                    ForEach(state.scenes) { scene in
                        Button(scene.name) { send("append", ["id": scene.id]) }
                    }
                } label: {
                    Label("Add clip", systemImage: "plus")
                }
                .disabled(state.scenes.isEmpty)
            }.labelStyle(.iconOnly)
            if state.duration > 0 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(state.clips) { clip in
                            Button {
                                editing = clip
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(state.sceneName(clip.sceneID)).lineLimit(1)
                                    Text(String(format: "%.1f s", Double(clip.durationTicks) / 600)).font(.caption)
                                }.frame(width: min(220, max(72, Double(clip.durationTicks) / 90)))
                            }
                            .tint(clip.id == state.clip ? Palette.voltSurface : Palette.textSecondary)
                        }
                    }
                }
                if let audio = state.audio { Label(audio, systemImage: "waveform").lineLimit(1) }
                Slider(
                    value: Binding(
                        get: { scrub ?? Double(state.ticks) },
                        set: { value in
                            scrub = value
                            // Gesture-tagged so a scrub coalesces like the other drags.
                            sample("seek", ["ticks": value])
                        }), in: 0...Double(state.duration),
                    onEditingChanged: { editing in
                        if !editing {
                            finish("seek")
                            scrub = nil
                        }
                    }
                ).accessibilityLabel("Playhead")
            } else {
                Text("Use + to add a scene to the timeline.").foregroundStyle(Palette.textSecondary)
            }
            Picker("Transition", selection: $transition) {
                ForEach(["Cut", "Fade", "Dissolve"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented)
            if height != .compact {
                HStack {
                    Text("Preview size")
                    Slider(value: $preview, in: 0.2...0.46).accessibilityLabel("Preview size")
                }
            }
        }
        .sheet(item: $editing) { clip in
            RemoteClipEditor(clip: clip, scenes: state.scenes) { id, ticks in
                send("clip", ["id": clip.id, "sceneID": id, "ticks": ticks])
            }
        }
    }
}

private struct RemoteClipEditor: View {
    let clip: RemoteSnapshot.Clip
    let scenes: [RemoteSnapshot.Entry]
    let save: (String, Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var sceneID = ""
    @State private var ticks = 0

    var body: some View {
        NavigationStack {
            Form {
                Picker("Scene", selection: $sceneID) {
                    ForEach(scenes) { scene in Text(scene.name).tag(scene.id) }
                }
                Stepper(
                    String(format: "Duration %.1f s", Double(ticks) / 600), value: $ticks, in: 60...2_160_000,
                    step: 60)
            }.navigationTitle("Edit clip")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            save(sceneID, ticks)
                            dismiss()
                        }
                    }
                }
                .onAppear {
                    sceneID = clip.sceneID
                    ticks = clip.durationTicks
                }
        }.presentationDetents([.medium])
    }
}
