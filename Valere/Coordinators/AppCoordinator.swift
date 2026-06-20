//
//  AppCoordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class AppCoordinator: Coordinator {
    var navigationController: UINavigationController?

    private let window: UIWindow
    private let dataProvider: MockDataProvider
    private let authService: AuthService
    private let profileService: ProfileService
    private var authCoordinator: AuthCoordinator?

    init(
        window: UIWindow,
        dataProvider: MockDataProvider = MockDataProvider(),
        authService: AuthService = AuthService(),
        profileService: ProfileService = ProfileService()
    ) {
        self.window = window
        self.dataProvider = dataProvider
        self.authService = authService
        self.profileService = profileService
    }

    func start() {
        ThemeApplier.apply()
        observeLogoutRequests()
        showLaunchScreen()

        Task { [weak self] in
            await self?.routeInitialFlow()
        }
    }

    private func routeInitialFlow() async {
        if let user = await authService.getCurrentUser() {
            do {
                _ = try await profileService.fetchCurrentProfile(userId: user.id)
                showMainApp()
            } catch {
                showAuthFlow()
            }
        } else {
            showAuthFlow()
        }
    }

    private func showLaunchScreen() {
        let viewController = UIViewController()
        viewController.view.backgroundColor = Theme.Colors.backgroundPrimary
        let loadingView = ValereLoadingView()
        viewController.view.addSubview(loadingView)
        loadingView.startAnimating()

        NSLayoutConstraint.activate([
            loadingView.centerXAnchor.constraint(equalTo: viewController.view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: viewController.view.centerYAnchor)
        ])

        window.rootViewController = viewController
        window.makeKeyAndVisible()
    }

    private func showAuthFlow() {
        let navigationController = UINavigationController()
        let authCoordinator = AuthCoordinator(navigationController: navigationController)
        authCoordinator.onFinish = { [weak self] in
            self?.showMainApp()
        }
        self.authCoordinator = authCoordinator
        authCoordinator.start()

        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }

    private func showMainApp() {
        authCoordinator = nil
        let tabBarController = MainTabBarController(dataProvider: dataProvider)
        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
    }

    private func observeLogoutRequests() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLogoutRequest),
            name: .valereDidRequestLogout,
            object: nil
        )
    }

    @objc private func handleLogoutRequest() {
        UIView.transition(with: window, duration: 0.3, options: [.transitionCrossDissolve, .allowAnimatedContent]) {
            self.showAuthFlow()
        }
    }
}

extension Notification.Name {
    static let valereDidRequestLogout = Notification.Name("valereDidRequestLogout")
}
