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
            RemoteControls(tab: tab, state: state, remote: remote, generation: remote.gestureCancelGeneration)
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

// A second control must never borrow another finger's sequence or end its drag.
struct RemoteDrag {
    enum Target: Equatable {
        case move(whole: Bool), xy(Int), opacity, intensity(String), seek

        var type: String {
            switch self {
            case .move: "move"
            case .xy: "xy"
            case .opacity: "opacity"
            case .intensity: "intensity"
            case .seek: "seek"
            }
        }
    }

    let id = UUID().uuidString
    let origin: RemoteSnapshot
    let target: Target
    var sequence = 0
    var latest: [String: Any] = [:]

    mutating func packet(for control: Target, revision: Int, values: [String: Any], final: Bool) -> [String: Any]? {
        guard target == control, origin.revision == revision else { return nil }
        latest = values
        var data = values
        switch control {
        case .move(let whole): data["whole"] = whole
        case .xy(let index): data["pair"] = index
        case .intensity(let effect): data["effect"] = effect
        case .opacity, .seek: break
        }
        data["gesture"] = id
        data["seq"] = sequence
        data["final"] = final
        sequence += 1
        return data
    }
}

private struct RemoteControls: View {
    typealias Palette = FocusTheme.Palette
    let tab: FocusTab
    let state: RemoteSnapshot
    @ObservedObject var remote: RemoteSession
    let generation: UInt64
    @Environment(\.verticalSizeClass) private var height
    @State private var mode = "Warp"
    @State private var precision = false
    @State private var snap = true
    @State private var pair = FocusXYPair.color
    @State private var transition = "Cut"
    @State private var preview = 0.33
    @State private var showFX = false
    @State private var editing: RemoteSnapshot.Clip?
    @State private var drag: RemoteDrag?
    @GestureState private var moving = false
    @State private var liveParams: SlotAdjustParams?
    private let corners = ["Top left", "Top right", "Bottom right", "Bottom left"]

    private func send(_ type: String, _ values: [String: Any] = [:], origin: RemoteSnapshot? = nil) {
        let s = origin ?? state
        guard remote.canEdit, generation == remote.gestureCancelGeneration,
            remote.snapshot?["revision"] as? Int == s.revision else { return }
        var command: [String: Any] = [
            "type": type, "revision": s.revision, "corner": s.index,
            "scene": s.active, "layer": s.layer ?? "", "surface": s.surface ?? "",
        ]
        command.merge(values) { _, new in new }
        remote.send(command)
    }

    private func sample(_ target: RemoteDrag.Target, _ values: [String: Any], final: Bool = false) {
        var current = drag ?? RemoteDrag(origin: state, target: target)
        guard let data = current.packet(for: target, revision: state.revision, values: values, final: final)
        else { return }
        send(target.type, data, origin: current.origin)
        drag = final ? nil : current
    }

    private func finish(_ target: RemoteDrag.Target) {
        guard let drag, drag.target == target else { return }
        sample(target, drag.latest, final: true)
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
            drag = nil
            liveParams = nil
        }
        .onDisappear { if let drag { finish(drag.target) } }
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
        .scrollDisabled(moving || drag?.target.type == "xy")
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
                        .updating($moving) { _, active, _ in active = true }
                        .onChanged { move($0.translation, box.size, false) }
                        .onEnded { move($0.translation, box.size, true) })
            }
            .id(state.revision)
            .onChange(of: moving) { _, active in
                if !active, let drag, case .move = drag.target { finish(drag.target) }
            }
            .frame(height: height == .compact ? 124 : 155)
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
        let target = drag?.target ?? .move(whole: mode == "Position")
        guard case .move = target else { return }
        sample(target, ["x": x, "y": y, "snap": snap && !precision], final: final)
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
            let xy = RemoteDrag.Target.xy(FocusXYPair.allCases.firstIndex(of: pair) ?? 0)
            FocusXYPadView(
                selectedPair: $pair, params: liveParams ?? state.params?.value ?? .default,
                update: { params, discrete in
                    let point = pair.normalizedPoint(from: params)
                    guard drag == nil || drag?.target == xy else { return }
                    liveParams = discrete ? nil : params
                    sample(xy, ["x": point.x, "y": point.y], final: discrete)
                }, end: { finish(xy) }
            )
            .id(state.revision)
            .frame(height: 246)
            amountSlider("Opacity", target: .opacity, value: state.opacity ?? 1)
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
                                    "Intensity", target: .intensity(effect.kind), value: effect.amount)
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

    private func amountSlider(_ label: String, target: RemoteDrag.Target, value: Double) -> some View {
        let amount =
            drag?.target == target ? drag?.latest["amount"] as? Double ?? value : value
        return HStack {
            Text(label)
            Slider(
                value: Binding(
                    get: { amount },
                    set: {
                        sample(target, ["amount": $0])
                    }), in: 0...1, onEditingChanged: { editing in if !editing { finish(target) } }
            )
            .id(state.revision)
            .onDisappear { finish(target) }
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
                        get: { drag?.latest["ticks"] as? Double ?? Double(state.ticks) },
                        set: { value in
                            sample(.seek, ["ticks": value])
                        }), in: 0...Double(state.duration),
                    onEditingChanged: { editing in
                        if !editing { finish(.seek) }
                    }
                )
                .id(state.revision)
                .onDisappear { finish(.seek) }
                .accessibilityLabel("Playhead")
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
