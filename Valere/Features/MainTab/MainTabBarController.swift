//
//  MainTabBarController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class MainTabBarController: UITabBarController {
    private let dataProvider: MockDataProvider

    init(dataProvider: MockDataProvider) {
        self.dataProvider = dataProvider
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [
            makeNavigationController(
                rootViewController: HomeViewController(dataProvider: dataProvider),
                title: "Inicio",
                imageName: ValereIcon.home
            ),
            makeNavigationController(
                rootViewController: ModulesViewController(modules: dataProvider.modules),
                title: "Módulos",
                imageName: ValereIcon.modules
            ),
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

        return UINavigationController(rootViewController: rootViewController)
    }
}
