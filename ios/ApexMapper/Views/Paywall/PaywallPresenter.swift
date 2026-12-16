import SwiftUI
import UIKit

/// Shows the paywall sheet in a window of its own above the editor. A SwiftUI `.sheet` on the root view
/// can't appear while another sheet is up or closing, and the shape gate often fires from inside one
/// (Add Shape, the visual browser, Focus sheets). Driven by `store.paywallReason`.
@MainActor
final class PaywallPresenter: NSObject, UIAdaptivePresentationControllerDelegate {
    static let shared = PaywallPresenter()

    private var window: UIWindow?
    private weak var store: ProjectStore?

    /// Shows the sheet while `store.paywallReason` is set and hides it once it's cleared.
    func sync(with store: ProjectStore) {
        self.store = store
        if store.paywallReason != nil {
            show(store: store)
        } else {
            hide()
        }
    }

    private func show(store: ProjectStore) {
        guard window == nil, let scene = Self.editorScene() else { return }
        let overlay = UIWindow(windowScene: scene)
        overlay.windowLevel = .normal + 1
        overlay.backgroundColor = .clear
        overlay.overrideUserInterfaceStyle = ApexTheme.userInterfaceStyle
        let root = UIViewController()
        root.view.backgroundColor = .clear
        overlay.rootViewController = root
        overlay.makeKeyAndVisible()
        window = overlay

        let host = UIHostingController(rootView: PaywallSheet(store: store, entitlements: .shared))
        host.overrideUserInterfaceStyle = ApexTheme.userInterfaceStyle
        host.presentationController?.delegate = self
        root.present(host, animated: true)
    }

    private func hide() {
        guard let overlay = window else { return }
        window = nil
        let finish = { [weak overlay] in
            guard let overlay, !overlay.isHidden else { return }
            overlay.isHidden = true
            overlay.windowScene?.windows.first { $0 !== overlay && $0.windowLevel == .normal }?.makeKey()
        }
        guard let sheet = overlay.rootViewController?.presentedViewController else {
            finish()
            return
        }
        if sheet.isBeingPresented, let coordinator = sheet.transitionCoordinator {
            // UIKit drops a dismiss issued mid-presentation, so wait for the slide-in to finish.
            coordinator.animate(alongsideTransition: nil) { _ in
                sheet.dismiss(animated: true, completion: finish)
            }
        } else if sheet.isBeingDismissed {
            if let coordinator = sheet.transitionCoordinator {
                coordinator.animate(alongsideTransition: nil) { _ in finish() }
            } else {
                finish()
            }
        } else {
            sheet.dismiss(animated: true, completion: finish)
        }
        // Never leave an invisible window over the editor, whatever UIKit does with the dismiss.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { finish() }
    }

    /// Swiped down.
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        if store?.paywallReason != nil {
            store?.paywallReason = nil
        }
        hide()
    }

    /// The foreground editor scene, never the projector's.
    private static func editorScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.session.role == .windowApplication }
        return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    }
}
