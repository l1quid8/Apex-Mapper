import SwiftUI

/// How long the launch splash stays on screen.
///
/// iOS shows `LaunchScreen.storyboard` only until the app draws its first frame — a few
/// hundred milliseconds on a modern phone — so the logo flashes past before you can read it.
/// `LaunchSplashView` repeats the storyboard exactly and holds it for `hold` seconds, then
/// fades into the editor over `fade` seconds. Both values are asserted by the brand test.
enum SplashTiming {
    /// Seconds the splash is fully visible, including the short logo reveal.
    static let hold: TimeInterval = 1.6
    /// Seconds the splash takes to fade into the editor.
    static let fade: TimeInterval = 0.4
    /// Total seconds from launch to the editor being fully visible.
    static var total: TimeInterval { hold + fade }
}

/// Logo geometry copied from `LaunchScreen.storyboard`.
///
/// The hand-off from the system launch screen to this view is only seamless while these
/// match the storyboard, so `testLaunchSplashMatchesLaunchStoryboardLogo` asserts they do.
enum LaunchSplashMetrics {
    static let logoWidth: CGFloat = 200
    static let logoHeight: CGFloat = 194
    /// How far the logo grows during the reveal.
    static let logoRevealScale: CGFloat = 0.94
    static let revealDuration: TimeInterval = 0.45
}

/// A continuation of the launch screen that lingers long enough to read, then fades out.
///
/// Set `animate` to false when the app's animation preference is off; the splash still holds
/// for `SplashTiming.hold` but the logo appears and the fade happens instantly. Reduce Motion
/// has the same effect.
struct LaunchSplashView: View {
    var animate: Bool = true
    var onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var logoRevealed = false
    @State private var fading = false

    private var animates: Bool { animate && !reduceMotion }

    var body: some View {
        ZStack {
            Color("LaunchBackground")
                .ignoresSafeArea()
            Image("ApexMapperLogo")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: LaunchSplashMetrics.logoWidth, height: LaunchSplashMetrics.logoHeight)
                .scaleEffect(animates && !logoRevealed ? LaunchSplashMetrics.logoRevealScale : 1)
                .opacity(animates && !logoRevealed ? 0 : 1)
        }
        .opacity(fading ? 0 : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Apex Mapper")
        .task { await run() }
    }

    private func run() async {
        if animates {
            withAnimation(.easeOut(duration: LaunchSplashMetrics.revealDuration)) {
                logoRevealed = true
            }
        } else {
            logoRevealed = true
        }

        do {
            try await Task.sleep(for: .seconds(SplashTiming.hold))
        } catch {
            // The view went away before the hold finished; nothing left to do.
            return
        }

        let fadeDuration = animates ? SplashTiming.fade : 0
        withAnimation(animates ? .easeInOut(duration: fadeDuration) : nil) {
            fading = true
        }
        if fadeDuration > 0 {
            do {
                try await Task.sleep(for: .seconds(fadeDuration))
            } catch {
                return
            }
        }
        onFinished()
    }
}
