import OSLog
import SwiftUI
import UIKit

private let displayLog = Logger(subsystem: "com.apexmapper.ios", category: "ExternalDisplay")

/// Root hosting controller for the main iPhone/iPad editor scene.
///
/// On iOS 27+, apps linked against the iOS 27 SDK must explicitly register an external
/// non-interactive scene accessory (`UISceneAccessory.externalNonInteractive`) so UIKit
/// connects `ExternalDisplaySceneDelegate` instead of falling back to system Screen Mirroring.
final class MainEditorHostingController: UIHostingController<RootEditorView> {
    #if compiler(>=6.4)
    private var externalDisplayAccessoryRegistration: AnyObject?
    #endif

    var hasExternalDisplayAccessoryRegistration: Bool {
        #if compiler(>=6.4)
        return externalDisplayAccessoryRegistration != nil
        #else
        return false
        #endif
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        registerExternalDisplayAccessoryIfNeeded()
        // Mirroring, recording or a capture card counts as output (docs/paywall.md).
        publishSceneCaptureState()
        registerForTraitChanges([UITraitSceneCaptureState.self]) { (self: Self, _: UITraitCollection) in
            self.publishSceneCaptureState()
        }
    }

    /// This window is output when it is captured (mirroring, recording, a capture card), when Stage Manager
    /// has put it on a screen other than the device's own, or when the app runs on a Mac.
    private func publishSceneCaptureState() {
        let captured = traitCollection.sceneCaptureState == .active
        let onOtherScreen = view.window?.windowScene.map { !Self.isDeviceScreen($0.screen) } ?? false
        let isOutput = captured || onOtherScreen || ProcessInfo.processInfo.isiOSAppOnMac
        ProjectStore.shared.setEditorWindow(ObjectIdentifier(self), isOutput: isOutput)
    }

    @available(iOS, deprecated: 16.0, message: "UIScreen.main is the only public way to name the built-in screen")
    private static func isDeviceScreen(_ screen: UIScreen) -> Bool {
        screen === UIScreen.main
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Moving the window to another screen resizes it, so this catches Stage Manager moves.
        publishSceneCaptureState()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        ProjectStore.shared.setEditorWindow(ObjectIdentifier(self), isOutput: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        registerExternalDisplayAccessoryIfNeeded()
        publishSceneCaptureState()
    }

    private func registerExternalDisplayAccessoryIfNeeded() {
        #if compiler(>=6.4)
        guard #available(iOS 27.0, *) else { return }
        if let existing = externalDisplayAccessoryRegistration as? UISceneAccessoryRegistration {
            if !existing.isEnabled {
                existing.isEnabled = true
            }
            return
        }
        let configuration = UISceneConfiguration(
            name: "External Display Scene",
            sessionRole: .windowExternalDisplayNonInteractive
        )
        configuration.delegateClass = ExternalDisplaySceneDelegate.self
        let accessory = UISceneAccessory.externalNonInteractive(sceneConfiguration: configuration)
        let registration = registerSceneAccessory(accessory)
        registration.isEnabled = true
        externalDisplayAccessoryRegistration = registration
        displayLog.info("Registered iOS 27 external display scene accessory (available=\(registration.isAvailable), enabled=\(registration.isEnabled))")
        #endif
    }
}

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
        window.rootViewController = MainEditorHostingController(rootView: rootView)
        window.overrideUserInterfaceStyle = ApexTheme.userInterfaceStyle
        window.makeKeyAndVisible()
        self.window = window
    }

    // Transient overlays such as Control Center must not stop the show.
    // The shared store handles actual backgrounding and audio interruptions.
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
        let hostingController = UIHostingController(rootView: projectionView)
        hostingController.view.backgroundColor = .black

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = hostingController
        window.backgroundColor = .black
        window.overrideUserInterfaceStyle = .dark
        window.makeKeyAndVisible()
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

    func sceneWillEnterForeground(_ scene: UIScene) {
        guard let windowScene = scene as? UIWindowScene else { return }
        windowScene.screen.overscanCompensation = .none
        publishResolution(for: windowScene)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        guard let windowScene = scene as? UIWindowScene else { return }
        publishResolution(for: windowScene)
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
        displayLog.info("External display scene disconnected")
        Task { @MainActor in
            ProjectStore.shared.setExternalDisplayConnected(false, resolution: nil)
        }
    }

    private func publishResolution(for windowScene: UIWindowScene) {
        let resolution = Self.pixelResolution(for: windowScene)
        displayLog.info("External display connected at \(Int(resolution.width))x\(Int(resolution.height))")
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
