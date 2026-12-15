import Combine
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Unit tests set the entitlement themselves and must never reach StoreKit.
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil {
            EntitlementStore.shared.$entitlement
                .receive(on: DispatchQueue.main)
                .assign(to: &ProjectStore.shared.$entitlement)
            EntitlementStore.shared.start()
        }
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        // On iOS 17+, wired and wireless projection use the same non-interactive role.
        if connectingSceneSession.role == .windowExternalDisplayNonInteractive {
            let config = UISceneConfiguration(
                name: "External Display Scene",
                sessionRole: connectingSceneSession.role
            )
            config.delegateClass = ExternalDisplaySceneDelegate.self
            return config
        }

        let config = UISceneConfiguration(
            name: "Main Scene",
            sessionRole: connectingSceneSession.role
        )
        config.delegateClass = MainSceneDelegate.self
        return config
    }
}
