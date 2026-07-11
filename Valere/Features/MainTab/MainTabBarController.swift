//
//  MainTabBarController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class MainTabBarController: UITabBarController {
    private let appSession: AppSession
    private let modulesCoordinator: ModulesCoordinator

    init(appSession: AppSession) {
        self.appSession = appSession
        self.modulesCoordinator = ModulesCoordinator(appSession: appSession)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        AppTabBar.apply(to: tabBar)
        modulesCoordinator.start()

        viewControllers = [
            makeNavigationController(
                rootViewController: HomeViewController(viewModel: HomeViewModel(appSession: appSession)),
                title: "Inicio",
                imageName: ValereIcon.home
            ),
            
            modulesCoordinator.navigationController ?? UINavigationController(),
            
            makeNavigationController(
                rootViewController: AchievementsViewController(viewModel: AchievementsViewModel(appSession: appSession)),
                title: "Logros",
                imageName: ValereIcon.achievements
            ),
            
            makeNavigationController(
                rootViewController: ProfileViewController(viewModel: ProfileViewModel(appSession: appSession)),
                title: "Perfil",
                imageName: ValereIcon.profile
            )
        ]
    }

    private func makeNavigationController(
        rootViewController: UIViewController,
        title: String,
        imageName: String
    ) -> UINavigationController {
        rootViewController.title = title
        rootViewController.tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: imageName),
            selectedImage: UIImage(systemName: imageName)
        )

        let navigationController = UINavigationController(rootViewController: rootViewController)
        navigationController.navigationBar.prefersLargeTitles = true
        rootViewController.navigationItem.largeTitleDisplayMode = .automatic
        return navigationController
    }
}
