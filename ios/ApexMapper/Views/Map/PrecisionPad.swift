import SwiftUI
import ApexCore

/// What the precision pad moves: one corner, or the whole selected quad.
enum PrecisionTarget: Hashable {
    case corner(Int)
    case wholeQuad

    var cornerIndex: Int? {
        if case .corner(let i) = self { return i }
        return nil
    }
}

/// Corner nudge pad: one output-pixel steps (via `normalizedNudgeDelta`), repeat on hold, one undo
/// entry per press, live monospaced readout in output pixels.
struct PrecisionPad: View {
    @ObservedObject var store: ProjectStore
    @Binding var target: PrecisionTarget

    /// Whether the current press has already recorded its undo snapshot.
    @State private var pressPushedUndo = false

    private static let cornerNames = ["TL", "TR", "BR", "BL"]
    private static let cornerSpoken = ["top left", "top right", "bottom right", "bottom left"]

    var body: some View {
        HStack(alignment: .center, spacing: ApexTheme.Space.m) {
            VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
                ApexSectionLabel("Precision")
                targetPicker
                readout
            }
            Spacer(minLength: 0)
            dPad
        }
        .padding(ApexTheme.Space.m)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
    }

    private var targetPicker: some View {
        HStack(spacing: 4) {
            ForEach(0..<4, id: \.self) { i in
                targetButton(title: Self.cornerNames[i], value: .corner(i), spoken: "Corner \(Self.cornerSpoken[i])")
            }
            targetButton(title: "All", value: .wholeQuad, spoken: "Whole quad")
        }
    }

    private func targetButton(title: String, value: PrecisionTarget, spoken: String) -> some View {
        let isOn = target == value
        return Button { target = value } label: {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(isOn ? Color.black : ApexTheme.Palette.textPrimary)
                .frame(width: 40, height: ApexTheme.minTarget)
                .background(
                    isOn ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised,
                    in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var pixelScale: (x: Double, y: Double) {
        let d = store.normalizedNudgeDelta(pixelStep: 1)
        return (d.dx > 0 ? 1 / d.dx : 0, d.dy > 0 ? 1 / d.dy : 0)
    }

    private var readout: some View {
        let scale = pixelScale
        let point: NormalizedPoint? = {
            guard let warp = store.selectedWarp, warp.points.count == 4 else { return nil }
            switch target {
            case .corner(let i): return warp.points[i]
            case .wholeQuad: return QuadTransformMath.centroid(warp.points)
            }
        }()
        let x = (point?.x ?? 0) * scale.x
        let y = (point?.y ?? 0) * scale.y
        return HStack(spacing: ApexTheme.Space.m) {
            readoutValue("X", x)
            readoutValue("Y", y)
            Text("\(Int(scale.x.rounded()))×\(Int(scale.y.rounded())) px")
                .font(ApexTheme.numberFont(11))
                .foregroundStyle(ApexTheme.Palette.textTertiary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(format: "Position x %.1f, y %.1f pixels", x, y))
    }

    private func readoutValue(_ axis: String, _ value: Double) -> some View {
        HStack(spacing: 4) {
            Text(axis)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            Text(String(format: "%.1f", value))
                .font(ApexTheme.numberFont(14))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .frame(minWidth: 56, alignment: .leading)
        }
    }

    private var dPad: some View {
        VStack(spacing: 2) {
            arrow("chevron.up", label: "Nudge up", dx: 0, dy: -1)
            HStack(spacing: 2) {
                arrow("chevron.left", label: "Nudge left", dx: -1, dy: 0)
                Color.clear.frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                arrow("chevron.right", label: "Nudge right", dx: 1, dy: 0)
            }
            arrow("chevron.down", label: "Nudge down", dx: 0, dy: 1)
        }
    }

    private func arrow(_ systemImage: String, label: String, dx: Double, dy: Double) -> some View {
        RepeatPressButton(
            systemImage: systemImage,
            accessibilityLabel: label,
            onBegin: { pressPushedUndo = false },
            onStep: { step(dx: dx, dy: dy) }
        )
    }

    /// One output pixel in the given direction. The first real change of a press records undo.
    private func step(dx: Double, dy: Double) {
        guard let warp = store.selectedWarp, warp.points.count == 4 else { return }
        let unit = store.normalizedNudgeDelta(pixelStep: 1)
        let ndx = dx * unit.dx
        let ndy = dy * unit.dy
        let rect = store.document.mapping.canvasRect
        switch target {
        case .corner(let i):
            guard let next = QuadTransformMath.nudgedCorner(warp.points, index: i, dx: ndx, dy: ndy, in: rect) else { return }
            recordUndoIfNeeded()
            QuadEdit.setPoints(next, warpID: warp.warpID, store: store)
        case .wholeQuad:
            let before = warp.points
            let clamped = ProjectionGeometry.clampedTranslation(points: before, deltaX: ndx, deltaY: ndy, to: rect)
            guard abs(clamped.deltaX) > 1e-12 || abs(clamped.deltaY) > 1e-12 else { return }
            recordUndoIfNeeded()
            store.translateWarp(warpID: warp.warpID, deltaX: ndx, deltaY: ndy, baselinePoints: before)
        }
    }

    private func recordUndoIfNeeded() {
        guard !pressPushedUndo else { return }
        store.pushUndoSnapshot()
        pressPushedUndo = true
    }
}

/// Square arrow key that fires once on touch-down, then repeats while held.
struct RepeatPressButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let onBegin: () -> Void
    let onStep: () -> Void

    @State private var repeatTask: Task<Void, Never>?
    @State private var isPressed = false

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(isPressed ? Color.black : ApexTheme.Palette.textPrimary)
            .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
            .background(
                isPressed ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised,
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isPressed else { return }
                        isPressed = true
                        onBegin()
                        onStep()
                        repeatTask?.cancel()
                        repeatTask = Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(380))
                            while !Task.isCancelled {
                                onStep()
                                try? await Task.sleep(for: .milliseconds(50))
                            }
                        }
                    }
                    .onEnded { _ in stop() }
            )
            .onDisappear { stop() }
            .accessibilityElement()
            .accessibilityLabel(accessibilityLabel)
            .accessibilityHint("Moves one output pixel")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                onBegin()
                onStep()
            }
    }

    private func stop() {
        isPressed = false
        repeatTask?.cancel()
        repeatTask = nil
    }
}
