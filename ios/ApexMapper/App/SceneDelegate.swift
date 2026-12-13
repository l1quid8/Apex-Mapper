import SwiftUI
import UIKit

final class MainSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let rootView = RootEditorView(store: ProjectStore.shared)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: rootView)
        window.overrideUserInterfaceStyle = .dark
        window.makeKeyAndVisible()
        self.window = window
    }

    func sceneWillResignActive(_ scene: UIScene) {
        ProjectStore.shared.handlePlaybackInterruption()
        ProjectStore.shared.flushRecoverySave()
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        ProjectStore.shared.handlePlaybackInterruption()
        ProjectStore.shared.flushRecoverySave()
    }
}

final class ExternalDisplaySceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private weak var connectedWindowScene: UIWindowScene?
    private var screenModeObserver: NSObjectProtocol?

    deinit {
        if let screenModeObserver {
            NotificationCenter.default.removeObserver(screenModeObserver)
        }
    }

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        self.connectedWindowScene = windowScene
        // Disable TV/projector overscan inset so mapped quads reach the true framebuffer edges.
        windowScene.screen.overscanCompensation = .none

        let projectionView = ExternalProjectionView(store: ProjectStore.shared)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: projectionView)
        window.backgroundColor = .black
        window.isHidden = false
        self.window = window

        publishResolution(for: windowScene)

        if let screenModeObserver {
            NotificationCenter.default.removeObserver(screenModeObserver)
        }
        screenModeObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.modeDidChangeNotification,
            object: windowScene.screen,
            queue: .main
        ) { [weak self] _ in
            guard let self, let activeScene = self.connectedWindowScene else { return }
            self.publishResolution(for: activeScene)
        }
    }

    func windowScene(
        _ windowScene: UIWindowScene,
        didUpdate previousCoordinateSpace: UICoordinateSpace,
        interfaceOrientation previousInterfaceOrientation: UIInterfaceOrientation,
        traitCollection previousTraitCollection: UITraitCollection
    ) {
        publishResolution(for: windowScene)
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        if let screenModeObserver {
            NotificationCenter.default.removeObserver(screenModeObserver)
            self.screenModeObserver = nil
        }
        connectedWindowScene = nil
        window = nil
        Task { @MainActor in
            ProjectStore.shared.setExternalDisplayConnected(false, resolution: nil)
        }
    }

    private func publishResolution(for windowScene: UIWindowScene) {
        let resolution = Self.pixelResolution(for: windowScene)
        Task { @MainActor in
            ProjectStore.shared.setExternalDisplayConnected(true, resolution: resolution)
        }
    }

    /// Computes oriented physical pixel dimensions matching the external display's Metal drawable.
    private static func pixelResolution(for windowScene: UIWindowScene) -> CGSize {
        let bounds = windowScene.coordinateSpace.bounds.size
        let scale = windowScene.screen.scale
        let scaledWidth = (bounds.width * scale).rounded()
        let scaledHeight = (bounds.height * scale).rounded()
        if scaledWidth > 0, scaledHeight > 0 {
            return CGSize(width: scaledWidth, height: scaledHeight)
        }
        let native = windowScene.screen.nativeBounds.size
        return CGSize(width: native.width.rounded(), height: native.height.rounded())
    }
}
