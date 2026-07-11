//
//  AppCoordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

@MainActor
final class AppCoordinator: Coordinator {
    var navigationController: UINavigationController?

    private let window: UIWindow
    private let authService: AuthService
    private let profileService: ProfileService
    private let appSession: AppSession
    private var authCoordinator: AuthCoordinator?

    convenience init(window: UIWindow) {
        let authService = AuthService()
        let profileService = ProfileService()
        let appSession = AppSession(
            authService: authService,
            profileService: profileService,
            modulesRepository: SupabaseModulesRepository(),
            progressRepository: SupabaseUserProgressRepository(),
            badgesRepository: BadgesRepository(),
            subscriptionManager: StoreKitSubscriptionManager()
        )
        self.init(window: window, authService: authService, profileService: profileService, appSession: appSession)
    }

    init(window: UIWindow, authService: AuthService, profileService: ProfileService, appSession: AppSession) {
        self.window = window
        self.authService = authService
        self.profileService = profileService
        self.appSession = appSession
    }

    func start() {
        ThemeApplier.apply()
        appSession.startSubscriptionObservation()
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
                _ = await appSession.refresh()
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
            guard let self else { return }
            Task {
                _ = await self.appSession.refresh()
                self.showMainApp()
            }
        }
        self.authCoordinator = authCoordinator
        authCoordinator.start()

        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }

    private func showMainApp() {
        authCoordinator = nil
        let tabBarController = MainTabBarController(appSession: appSession)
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
        appSession.clear()
        UIView.transition(with: window, duration: 0.3, options: [.transitionCrossDissolve, .allowAnimatedContent]) {
            self.showAuthFlow()
        }
    }
}

extension Notification.Name {
    static let valereDidRequestLogout = Notification.Name("valereDidRequestLogout")
}
