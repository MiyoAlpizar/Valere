//
//  ModulesCoordinator.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ModulesCoordinator: Coordinator {
    var navigationController: UINavigationController?

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
    }

    func start() {
        navigationController?.navigationBar.prefersLargeTitles = false

        let repository = SupabaseModulesRepository()
        let useCase = FetchModulesUseCase(repository: repository)
        let viewModel = ModulesViewModel(fetchModulesUseCase: useCase)
        let viewController = ModulesViewController(viewModel: viewModel)

        viewController.onModuleSelected = { [weak self] module in
            self?.showModuleDetail(module)
        }

        viewController.title = "Módulos"
        let tabBarItem = UITabBarItem(
            title: "Módulos",
            image: UIImage(systemName: ValereIcon.modules),
            selectedImage: UIImage(systemName: ValereIcon.modules)
        )

        navigationController?.setViewControllers([viewController], animated: false)
        navigationController?.tabBarItem = tabBarItem
    }

    private func showModuleDetail(_ module: ValereModule) {
        let detailViewController = ModuleDetailViewController(module: module)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
}
