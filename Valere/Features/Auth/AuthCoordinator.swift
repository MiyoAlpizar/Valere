//
//  AuthCoordinator.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class AuthCoordinator: Coordinator {
    var navigationController: UINavigationController?
    var onFinish: (() -> Void)?
    private let allowsGuestAccess: Bool

    init(navigationController: UINavigationController = UINavigationController(), allowsGuestAccess: Bool = true) {
        self.navigationController = navigationController
        self.allowsGuestAccess = allowsGuestAccess
        configureNavigationBar(navigationController)
    }

    func start() {
        showLanding()
    }

    private func showLanding() {
        let viewController = AuthLandingViewController()
        viewController.showsGuestButton = allowsGuestAccess
        viewController.onCreateAccount = { [weak self] in
            self?.showRegister()
        }
        viewController.onLogin = { [weak self] in
            self?.showLogin()
        }
        if allowsGuestAccess {
            viewController.onContinueAsGuest = { [weak self] in
                self?.onFinish?()
            }
        }

        navigationController?.setViewControllers([viewController], animated: false)
    }

    private func configureNavigationBar(_ navigationController: UINavigationController) {
        navigationController.navigationBar.tintColor = AppColors.primaryText
        navigationController.navigationBar.prefersLargeTitles = false

        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [
            .foregroundColor: AppColors.primaryText,
            .font: AppTypography.headline
        ]

        navigationController.navigationBar.standardAppearance = appearance
        navigationController.navigationBar.scrollEdgeAppearance = appearance
        navigationController.navigationBar.compactAppearance = appearance
    }

    private func showRegister() {
        let viewController = RegisterViewController()
        viewController.onRegisterSuccess = { [weak self] in
            self?.onFinish?()
        }
        viewController.onShowLogin = { [weak self] in
            self?.showLogin()
        }

        navigationController?.pushViewController(viewController, animated: true)
    }

    private func showLogin() {
        let viewController = LoginViewController()
        viewController.onLoginSuccess = { [weak self] in
            self?.onFinish?()
        }
        viewController.onShowRegister = { [weak self] in
            self?.showRegister()
        }

        navigationController?.pushViewController(viewController, animated: true)
    }
}
