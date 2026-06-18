//
//  MainTabBarController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class MainTabBarController: UITabBarController {
    private let dataProvider: MockDataProvider
    private let modulesCoordinator: ModulesCoordinator

    init(dataProvider: MockDataProvider) {
        self.dataProvider = dataProvider
        self.modulesCoordinator = ModulesCoordinator(userID: dataProvider.currentUser.id)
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
                rootViewController: HomeViewController(dataProvider: dataProvider),
                title: "Inicio",
                imageName: ValereIcon.home
            ),
            
            modulesCoordinator.navigationController ?? UINavigationController(),
            
            makeNavigationController(
                rootViewController: AchievementsViewController(badges: dataProvider.badges),
                title: "Logros",
                imageName: ValereIcon.achievements
            ),
            
            makeNavigationController(
                rootViewController: ProfileViewController(user: dataProvider.currentUser),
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
