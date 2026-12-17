import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import ApexCore

/// Dual-axis parameter pair controlled by the Focus Play XY pad.
enum FocusXYPair: String, CaseIterable, Identifiable {
    case color = "Color"
    case motion = "Motion"
    case light = "Light"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .color: return "paintpalette"
        case .motion: return "waveform.path"
        case .light: return "sun.max"
        }
    }

    var horizontalTitle: String {
        switch self {
        case .color: return "Hue"
        case .motion: return "Speed"
        case .light: return "Brightness"
        }
    }

    var verticalTitle: String {
        switch self {
        case .color: return "Saturation"
        case .motion: return "Density"
        case .light: return "Glow"
        }
    }

    /// Reads normalized `[0, 1]` X/Y pad coordinates from a slot's `SlotAdjustParams`.
    func normalizedPoint(from params: SlotAdjustParams) -> CGPoint {
        switch self {
        case .color:
            return CGPoint(x: params.hue, y: params.saturation)
        case .motion:
            return CGPoint(x: (params.speed + 1.0) * 0.5, y: params.density)
        case .light:
            return CGPoint(x: params.brightness, y: params.glow)
        }
    }

    /// Writes normalized `[0, 1]` X/Y pad coordinates back into `SlotAdjustParams`.
    func apply(x: Double, y: Double, to params: inout SlotAdjustParams) {
        let cx = SlotAdjustParams.clamp(x, 0.0...1.0)
        let cy = SlotAdjustParams.clamp(y, 0.0...1.0)
        switch self {
        case .color:
            params.hue = cx
            params.saturation = cy
        case .motion:
            params.speed = cx * 2.0 - 1.0
            params.density = cy
        case .light:
            params.brightness = cx
            params.glow = cy
        }
    }

    /// Steps the active XY pair by normalized `(dx, dy)` deltas with clamping (used by VoiceOver actions).
    func stepped(dx: Double, dy: Double, from params: SlotAdjustParams) -> SlotAdjustParams {
        let current = normalizedPoint(from: params)
        var updated = params
        apply(x: Double(current.x) + dx, y: Double(current.y) + dy, to: &updated)
        return updated
    }

    /// Resets only the two parameters belonging to this XY pair back to their defaults.
    func reset(in params: inout SlotAdjustParams) {
        let pt = normalizedPoint(from: .default)
        apply(x: Double(pt.x), y: Double(pt.y), to: &params)
    }

    func formattedX(from params: SlotAdjustParams) -> String {
        switch self {
        case .color:
            return "\(Int((params.hue * 360.0).rounded()))°"
        case .motion:
            return "\(Int((params.speed * 100.0).rounded()))%"
        case .light:
            return "\(Int((params.brightness * 100.0).rounded()))%"
        }
    }

    func formattedY(from params: SlotAdjustParams) -> String {
        switch self {
        case .color:
            return "\(Int((params.saturation * 100.0).rounded()))%"
        case .motion:
            return "\(Int((params.density * 100.0).rounded()))%"
        case .light:
            return "\(Int((params.glow * 100.0).rounded()))%"
        }
    }
}

/// Centerpiece 2D XY instrument for Focus Play (`Color`, `Motion`, `Light`).
struct FocusXYPadView: View {
    @Binding var selectedPair: FocusXYPair
    let params: SlotAdjustParams
    let begin: () -> Void
    let update: (SlotAdjustParams, Bool) -> Void
    let end: () -> Void

    init(store: ProjectStore, selectedPair: Binding<FocusXYPair>) {
        _selectedPair = selectedPair
        params = store.activeSlot?.adjustParams ?? .default
        begin = { store.beginUndoGroup() }
        update = { next, discrete in
            store.updateActiveSlotAdjust(recordUndo: discrete) { $0 = next }
        }
        end = { store.endUndoGroup() }
    }

    init(selectedPair: Binding<FocusXYPair>, params: SlotAdjustParams,
         update: @escaping (SlotAdjustParams, Bool) -> Void, end: @escaping () -> Void) {
        _selectedPair = selectedPair
        self.params = params
        self.update = update
        self.end = end
        begin = {}
    }

    /// Live gesture state. `@GestureState` resets on its own when a parent scroll view
    /// steals the pan and SwiftUI cancels the gesture without calling `onEnded`.
    @GestureState private var isDragging = false
    @State private var hasActiveGesture = false


    var body: some View {
        let pt = selectedPair.normalizedPoint(from: params)
        VStack(spacing: 6) {
            pairTabs
            readoutRow
            xyPlane(normalized: pt)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var pairTabs: some View {
        HStack(spacing: 4) {
            ForEach(FocusXYPair.allCases) { pair in
                let isSelected = pair == selectedPair
                Button {
                    guard !isDragging else { return }
                    selectedPair = pair
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    #endif
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: pair.symbolName)
                            .font(.system(size: 13, weight: .semibold))
                        Text(pair.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(isSelected ? FocusTheme.Palette.voltSurface : FocusTheme.Palette.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(
                        isSelected ? FocusTheme.Palette.volt.opacity(0.10) : Color.clear,
                        in: RoundedRectangle(cornerRadius: FocusTheme.Radius.chip, style: .continuous)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(pair.rawValue)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var readoutRow: some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textMuted)
                Text(selectedPair.horizontalTitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                Text(selectedPair.formattedX(from: params))
                    .font(ApexTheme.numberFont(13))
                    .foregroundStyle(ApexTheme.Palette.ink)
            }
            Spacer()
            HStack(spacing: 5) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(FocusTheme.Palette.textMuted)
                Text(selectedPair.verticalTitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(FocusTheme.Palette.textSecondary)
                Text(selectedPair.formattedY(from: params))
                    .font(ApexTheme.numberFont(13))
                    .foregroundStyle(ApexTheme.Palette.ink)
            }
        }
        .padding(.horizontal, 2)
        .frame(height: 24)
    }

    private func xyPlane(normalized pt: CGPoint) -> some View {
        GeometryReader { geo in
            let inset: CGFloat = 16
            let usableW = max(geo.size.width - inset * 2, 1)
            let usableH = max(geo.size.height - inset * 2, 1)
            let handleX = inset + pt.x * usableW
            let handleY = inset + (1.0 - pt.y) * usableH

            ZStack {
                planeBackdrop

                // Subtle 16pt dot grid
                Canvas { ctx, size in
                    let step: CGFloat = 16
                    var x: CGFloat = step
                    while x < size.width {
                        var y: CGFloat = step
                        while y < size.height {
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x - 0.75, y: y - 0.75, width: 1.5, height: 1.5)),
                                with: .color(ApexTheme.Palette.stageWash(0.24))
                            )
                            y += step
                        }
                        x += step
                    }
                }
                .allowsHitTesting(false)

                // Hairline crosshairs through active point
                Path { p in
                    p.move(to: CGPoint(x: handleX, y: 0))
                    p.addLine(to: CGPoint(x: handleX, y: geo.size.height))
                    p.move(to: CGPoint(x: 0, y: handleY))
                    p.addLine(to: CGPoint(x: geo.size.width, y: handleY))
                }
                .stroke(FocusTheme.Palette.volt.opacity(0.28), lineWidth: 1)
                .allowsHitTesting(false)

                // Tactile crosshair puck
                ZStack {
                    Circle()
                        .fill(FocusTheme.Palette.volt.opacity(isDragging ? 0.28 : 0.16))
                        .frame(width: isDragging ? 38 : 32, height: isDragging ? 38 : 32)
                    Circle()
                        .stroke(FocusTheme.Palette.volt, lineWidth: 2)
                        .frame(width: 24, height: 24)
                    Circle()
                        .fill(FocusTheme.Palette.volt)
                        .frame(width: 7, height: 7)
                }
                .position(x: handleX, y: handleY)
                .allowsHitTesting(false)
            }
            .clipShape(RoundedRectangle(cornerRadius: FocusTheme.Radius.pad, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: FocusTheme.Radius.pad, style: .continuous)
                    .stroke(ApexTheme.Palette.stageWash(isDragging ? 0.28 : 0.13), lineWidth: 1)
            )
            .contentShape(Rectangle())
            // High priority so the enclosing deck scroll view can never steal the pan and
            // cancel the drag half way through a value change.
            .highPriorityGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isDragging) { _, active, _ in active = true }
                    .onChanged { value in
                        if !hasActiveGesture {
                            hasActiveGesture = true
                            begin()
                        }
                        let nx = Double((value.location.x - inset) / usableW)
                        let ny = Double(1.0 - (value.location.y - inset) / usableH)
                        var next = params
                        selectedPair.apply(x: nx, y: ny, to: &next)
                        update(next, false)
                    }
                    .onEnded { _ in releaseGesture() }
            )
        }
        .frame(minHeight: 120)
        // A cancelled gesture resets `isDragging` without ever calling `onEnded`.
        .onChange(of: isDragging) { _, active in
            if !active { releaseGesture() }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(selectedPair.rawValue) XY pad")
        .accessibilityValue("\(selectedPair.horizontalTitle) \(selectedPair.formattedX(from: params)), \(selectedPair.verticalTitle) \(selectedPair.formattedY(from: params))")
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 0.05 : -0.05
            adjustFromAccessibility(dx: step, dy: 0)
        }
        .accessibilityAction(named: "Increase \(selectedPair.verticalTitle)") {
            adjustFromAccessibility(dx: 0, dy: 0.05)
        }
        .accessibilityAction(named: "Decrease \(selectedPair.verticalTitle)") {
            adjustFromAccessibility(dx: 0, dy: -0.05)
        }
        .accessibilityAction(named: "Reset \(selectedPair.rawValue)") {
            var next = params
            selectedPair.reset(in: &next)
            update(next, true)
        }
    }

    /// Ends the gesture exactly once, whether it ended normally or was cancelled mid-drag.
    private func releaseGesture() {
        guard hasActiveGesture else { return }
        hasActiveGesture = false
        end()
    }

    private func adjustFromAccessibility(dx: Double, dy: Double) {
        update(selectedPair.stepped(dx: dx, dy: dy, from: params), true)
    }

    @ViewBuilder
    private var planeBackdrop: some View {
        switch selectedPair {
        case .color:
            ZStack {
                LinearGradient(
                    colors: [
                        Color(hue: 0.0, saturation: 0.85, brightness: 0.45),
                        Color(hue: 0.17, saturation: 0.85, brightness: 0.45),
                        Color(hue: 0.33, saturation: 0.85, brightness: 0.45),
                        Color(hue: 0.5, saturation: 0.85, brightness: 0.45),
                        Color(hue: 0.67, saturation: 0.85, brightness: 0.45),
                        Color(hue: 0.83, saturation: 0.85, brightness: 0.45),
                        Color(hue: 1.0, saturation: 0.85, brightness: 0.45)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                LinearGradient(
                    colors: [ApexTheme.Palette.shade(0.18), Color(white: 0.14).opacity(0.88)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .motion:
            ZStack {
                LinearGradient(
                    colors: [Color(red: 14/255, green: 26/255, blue: 34/255), Color(red: 14/255, green: 17/255, blue: 22/255)],
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                )
                Canvas { ctx, size in
                    let lines = 11
                    for i in 0..<lines {
                        let frac = CGFloat(i) / CGFloat(max(lines - 1, 1))
                        let baseY = frac * size.height
                        var path = Path()
                        path.move(to: CGPoint(x: -6, y: baseY))
                        path.addCurve(
                            to: CGPoint(x: size.width + 6, y: baseY + 6),
                            control1: CGPoint(x: size.width * 0.33, y: size.height * (0.9 - frac * 0.8)),
                            control2: CGPoint(x: size.width * 0.66, y: baseY - 14)
                        )
                        ctx.stroke(path, with: .color(FocusTheme.Palette.cyan.opacity(0.14)), lineWidth: 1.2)
                    }
                }
            }
        case .light:
            ZStack {
                LinearGradient(
                    colors: [Color(red: 16/255, green: 19/255, blue: 24/255), Color(red: 58/255, green: 62/255, blue: 42/255)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                RadialGradient(
                    colors: [FocusTheme.Palette.volt.opacity(0.24), Color.clear],
                    center: .topTrailing,
                    startRadius: 10,
                    endRadius: 240
                )
            }
        }
    }
}
