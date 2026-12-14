import SwiftUI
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

    var body: some View {
        // Placeholder until the pad lands; keeps the integration branch compiling.
        Text("Slide pad")
            .frame(maxWidth: .infinity, minHeight: 46)
    }
}
