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

    init(window: UIWindow, dataProvider: MockDataProvider = MockDataProvider()) {
        self.window = window
        self.dataProvider = dataProvider
    }

    func start() {
        ThemeApplier.apply()

        let tabBarController = MainTabBarController(dataProvider: dataProvider)
        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
    }
}
