import SwiftUI

/// How long the launch splash stays on screen.
///
/// iOS shows `LaunchScreen.storyboard` only until the app draws its first frame — a few
/// hundred milliseconds on a modern phone — and cannot animate it. So the storyboard is just
/// the launch background, and `LaunchSplashView` takes over on the same background: the logo
/// builds itself over `SplashLogoArtwork.buildDuration`, stays up until `hold` seconds have
/// passed, then fades into the editor over `fade` seconds. The brand tests assert all three.
enum SplashTiming {
    /// Seconds the splash is fully visible, including the logo building itself.
    static let hold: TimeInterval = 2.0
    /// Seconds the splash takes to fade into the editor.
    static let fade: TimeInterval = 0.4
    /// Total seconds from launch to the editor being fully visible.
    static var total: TimeInterval { hold + fade }
    /// Seconds the finished logo stays up to be read before the fade starts.
    static var readable: TimeInterval { hold - SplashLogoArtwork.buildDuration }
}

/// The size the splash logo is drawn at, in points.
enum LaunchSplashMetrics {
    static let logoWidth: CGFloat = 200
    static let logoHeight: CGFloat = 194
}

/// The launch splash: the logo builds itself, lingers long enough to read, then fades out.
///
/// Set `animate` to false when the app's animation preference is off; the splash still holds
/// for `SplashTiming.hold` but shows the finished logo at once and the fade happens instantly.
/// Reduce Motion has the same effect.
struct LaunchSplashView: View {
    var animate: Bool = true
    var onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var buildStart: Date?
    @State private var built = false
    @State private var fading = false

    private var animates: Bool { animate && !reduceMotion }

    var body: some View {
        ZStack {
            Color("LaunchBackground")
                .ignoresSafeArea()
            logo
                .frame(width: LaunchSplashMetrics.logoWidth, height: LaunchSplashMetrics.logoHeight)
        }
        .opacity(fading ? 0 : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Apex Mapper")
        .task { await run() }
    }

    @ViewBuilder
    private var logo: some View {
        if animates && !built {
            TimelineView(.animation) { timeline in
                // Nothing is drawn until the build has a start time, so it never skips ahead.
                SplashLogoFrame(time: buildStart.map { timeline.date.timeIntervalSince($0) } ?? 0)
            }
        } else {
            SplashLogoFrame(time: .infinity)
        }
    }

    private func run() async {
        let build = animates ? SplashLogoArtwork.buildDuration : 0
        buildStart = Date()

        do {
            try await Task.sleep(for: .seconds(build))
            // Stop redrawing every frame once the logo is finished.
            built = true
            try await Task.sleep(for: .seconds(SplashTiming.hold - build))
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
