import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let externalRoles: Set<UISceneSession.Role> = [
            .windowExternalDisplayNonInteractive,
            UISceneSession.Role(rawValue: "UIWindowSceneSessionRoleExternalDisplay")
        ]
        if externalRoles.contains(connectingSceneSession.role) {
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
