import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import ApexCore

/// 2D direction pad for the Slide effect, shared by the Classic and Focus effects panels.
///
/// Contract (do not change the initializer without updating `PlayEffectsPanel`):
/// - `speedX` / `speedY` are the stored `params["speed"]` / `params["speedY"]`, each in `-1...1`.
/// - The puck shows the direction the picture moves on screen: right = picture moves right,
///   up = picture moves up. Because the shader samples `uv + time * speed`, that means
///   puck x = `-speedX` and puck y (up positive) = `+speedY`.
/// - `onEditingChanged(true)` fires once when a gesture starts and `(false)` when it ends, so the
///   caller can group the whole gesture into one undo step.
/// - `onChange(speedX, speedY)` reports stored values, already dead-zoned and axis-snapped.
struct SlideDirectionPadView: View {
    let speedX: Double
    let speedY: Double
    let onEditingChanged: (Bool) -> Void
    let onChange: (_ speedX: Double, _ speedY: Double) -> Void

    /// True while an undo group is open for a drag that has changed the velocity.
    @State private var isDragging = false
    /// True while a touch is down on the pad (set on the first change, cleared on end or cancel).
    @State private var touchInProgress = false
    /// True once the current touch has travelled past the tap slop and counts as a drag.
    @State private var touchIsDrag = false
    @State private var tapTracker = SlidePadTapTracker()
    @GestureState private var dragGestureActive = false

    private let padHeight: CGFloat = 156
    private let padInset: CGFloat = 16

    private var statusLabel: String {
        SlidePadMath.label(forSpeedX: speedX, speedY: speedY)
    }

    private var isStopped: Bool {
        abs(speedX) < 0.005 && abs(speedY) < 0.005
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerRow
            padSurface
        }
        .padding(12)
        .background(Color.white.opacity(0.03), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
        .onChange(of: dragGestureActive) { _, active in
            if !active {
                handleGestureInactive()
            }
        }
        .onDisappear {
            handleGestureInactive()
        }
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            Text("Direction")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
            Spacer(minLength: 4)
            Text(statusLabel)
                .font(ApexTheme.numberFont(13))
                .foregroundStyle(isStopped ? ApexTheme.Palette.textSecondary : ApexTheme.Palette.action)
        }
    }

    private var padSurface: some View {
        GeometryReader { geo in
            padCanvas(size: geo.size)
        }
        .frame(maxWidth: .infinity)
        .frame(height: padHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Slide direction")
        .accessibilityValue(statusLabel)
        .accessibilityHint("Drag to set scroll direction and speed. Double-tap to stop.")
        .accessibilityAction(named: "Nudge left") { applyNudge(dx: -0.05, dy: 0) }
        .accessibilityAction(named: "Nudge right") { applyNudge(dx: 0.05, dy: 0) }
        .accessibilityAction(named: "Nudge up") { applyNudge(dx: 0, dy: 0.05) }
        .accessibilityAction(named: "Nudge down") { applyNudge(dx: 0, dy: -0.05) }
        .accessibilityAction(named: "Stop") { applyStop() }
    }

    private func padCanvas(size: CGSize) -> some View {
        let puck = SlidePadMath.puckPoint(
            forSpeedX: speedX,
            speedY: speedY,
            in: (Double(size.width), Double(size.height)),
            inset: Double(padInset)
        )
        let puckCG = CGPoint(x: puck.x, y: puck.y)
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)

        return ZStack {
            padBackdrop
            dotGrid
            centerGuides(size: size, center: center)
            vectorLine(from: center, to: puckCG)
            directionChevrons
            puckView(at: puckCG)
            bottomHint
        }
        .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(
                    isDragging ? ApexTheme.Palette.action.opacity(0.65) : ApexTheme.Palette.hairline,
                    lineWidth: isDragging ? 1.5 : 1
                )
        )
        .contentShape(Rectangle())
        .highPriorityGesture(dragGesture(for: size))
    }

    private var padBackdrop: some View {
        RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
            .fill(ApexTheme.Palette.panel)
    }

    private var dotGrid: some View {
        Canvas { ctx, size in
            let step: CGFloat = 16
            var x: CGFloat = step
            while x < size.width {
                var y: CGFloat = step
                while y < size.height {
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: x - 0.75, y: y - 0.75, width: 1.5, height: 1.5)),
                        with: .color(Color.white.opacity(0.18))
                    )
                    y += step
                }
                x += step
            }
        }
        .allowsHitTesting(false)
    }

    private func centerGuides(size: CGSize, center: CGPoint) -> some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: center.x, y: 0))
                path.addLine(to: CGPoint(x: center.x, y: size.height))
                path.move(to: CGPoint(x: 0, y: center.y))
                path.addLine(to: CGPoint(x: size.width, y: center.y))
            }
            .stroke(ApexTheme.Palette.textTertiary.opacity(0.65), lineWidth: 1)

            Circle()
                .stroke(ApexTheme.Palette.textTertiary.opacity(0.5), lineWidth: 1)
                .frame(width: 12, height: 12)
                .position(center)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func vectorLine(from center: CGPoint, to puck: CGPoint) -> some View {
        if !isStopped {
            Path { path in
                path.move(to: center)
                path.addLine(to: puck)
            }
            .stroke(ApexTheme.Palette.action.opacity(0.45), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .allowsHitTesting(false)
        }
    }

    private var directionChevrons: some View {
        ZStack {
            Image(systemName: "chevron.up")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 5)
            Image(systemName: "chevron.down")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 5)
            Image(systemName: "chevron.left")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .padding(.leading, 6)
            Image(systemName: "chevron.right")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 6)
        }
        .font(.system(size: 9, weight: .semibold))
        .foregroundStyle(ApexTheme.Palette.textTertiary)
        .allowsHitTesting(false)
    }

    private func puckView(at point: CGPoint) -> some View {
        ZStack {
            Circle()
                .fill(ApexTheme.Palette.action.opacity(isDragging ? 0.30 : 0.18))
                .frame(width: isDragging ? 34 : 28, height: isDragging ? 34 : 28)
            Circle()
                .fill(isStopped ? ApexTheme.Palette.raised : ApexTheme.Palette.action)
                .frame(width: 18, height: 18)
                .overlay(
                    Circle()
                        .stroke(
                            isStopped ? ApexTheme.Palette.textSecondary : ApexTheme.Palette.onAction.opacity(0.85),
                            lineWidth: 1.5
                        )
                )
            Circle()
                .fill(isStopped ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.onAction)
                .frame(width: 5, height: 5)
        }
        .position(point)
        .allowsHitTesting(false)
    }

    private var bottomHint: some View {
        Text("Double-tap to stop")
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(ApexTheme.Palette.textTertiary)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, 8)
            .padding(.bottom, 5)
            .allowsHitTesting(false)
    }

    private func dragGesture(for size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($dragGestureActive) { _, state, _ in
                state = true
            }
            .onChanged { value in
                handleDragChanged(value: value, size: size)
            }
            .onEnded { value in
                handleDragEnded(value: value)
            }
    }

    private var currentVelocity: (speedX: Double, speedY: Double) {
        (speedX, speedY)
    }

    /// A touch only edits once it moves past the tap slop, so a tap (or the first tap of a
    /// double-tap) never sets a direction. The undo group opens lazily, on the first value that
    /// actually differs, so a drag that changes nothing leaves no empty undo step.
    private func handleDragChanged(value: DragGesture.Value, size: CGSize) {
        if !touchInProgress {
            touchInProgress = true
            touchIsDrag = false
        }
        if !touchIsDrag {
            guard SlidePadTapTracker.isDrag(
                translationX: Double(value.translation.width),
                translationY: Double(value.translation.height)
            ) else { return }
            touchIsDrag = true
        }
        let speeds = SlidePadMath.speeds(
            forPoint: (Double(value.location.x), Double(value.location.y)),
            in: (Double(size.width), Double(size.height)),
            inset: Double(padInset)
        )
        if !isDragging {
            guard !SlidePadMath.isSameVelocity(speeds, currentVelocity) else { return }
            isDragging = true
            onEditingChanged(true)
        }
        onChange(speeds.speedX, speeds.speedY)
    }

    private func handleDragEnded(value: DragGesture.Value) {
        let wasDrag = touchIsDrag || SlidePadTapTracker.isDrag(
            translationX: Double(value.translation.width),
            translationY: Double(value.translation.height)
        )
        touchInProgress = false
        touchIsDrag = false
        finishDragIfNeeded()
        let isDoubleTap = tapTracker.registerRelease(
            x: Double(value.location.x),
            y: Double(value.location.y),
            time: Date().timeIntervalSinceReferenceDate,
            wasDrag: wasDrag
        )
        if isDoubleTap {
            applyStop()
        }
    }

    /// Runs when the gesture ends or is cancelled (for example by a system interruption).
    private func handleGestureInactive() {
        // A cancelled touch never reaches onEnded. Clearing the touch here is safe in either
        // order: onEnded falls back to the translation to decide tap vs drag. The tap tracker is
        // left alone so a pending first tap still expires on its own after 0.35 s.
        touchInProgress = false
        touchIsDrag = false
        finishDragIfNeeded()
    }

    private func finishDragIfNeeded() {
        guard isDragging else { return }
        isDragging = false
        onEditingChanged(false)
    }

    /// Stops the scroll as one undo step; does nothing when already stopped.
    private func applyStop() {
        finishDragIfNeeded()
        guard !SlidePadMath.isSameVelocity((0, 0), currentVelocity) else { return }
        onEditingChanged(true)
        onChange(0.0, 0.0)
        onEditingChanged(false)
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    private func applyNudge(dx: Double, dy: Double) {
        finishDragIfNeeded()
        let next = SlidePadMath.nudged(speedX: speedX, speedY: speedY, visualDX: dx, visualDY: dy)
        guard !SlidePadMath.isSameVelocity(next, currentVelocity) else { return }
        onEditingChanged(true)
        onChange(next.speedX, next.speedY)
        onEditingChanged(false)
    }
}
