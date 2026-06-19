//
//  ModulesCoordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModulesCoordinator: Coordinator {
    var navigationController: UINavigationController?
    private let userID: UUID

    init(userID: UUID, navigationController: UINavigationController = UINavigationController()) {
        self.userID = userID
        self.navigationController = navigationController
    }

    func start() {
        navigationController?.navigationBar.prefersLargeTitles = true

        let repository = SupabaseModulesRepository()
        let useCase = FetchModulesUseCase(repository: repository)
        let viewModel = ModulesViewModel(fetchModulesUseCase: useCase)
        let viewController = ModulesViewController(viewModel: viewModel)

        viewController.onModuleSelected = { [weak self] module in
            self?.showModuleDetail(module)
        }

        viewController.title = "Módulos"
        viewController.navigationItem.largeTitleDisplayMode = .automatic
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
        detailViewController.navigationItem.largeTitleDisplayMode = .never
        detailViewController.onStartTapped = { [weak self] module in
            self?.showModuleTasks(module)
        }

        navigationController?.pushViewController(detailViewController, animated: true)
    }

    private func showModuleTasks(_ module: ValereModule) {
        let repository = SupabaseModuleTasksRepository()
        let useCase = FetchModuleTasksUseCase(repository: repository)
        let viewModel = ModuleTasksViewModel(module: module, fetchModuleTasksUseCase: useCase)
        let viewController = ModuleTasksViewController(module: module, viewModel: viewModel)
        viewController.navigationItem.largeTitleDisplayMode = .never

        viewController.onTaskSelected = { [weak self] task in
            self?.showTaskDetail(task)
        }

        navigationController?.pushViewController(viewController, animated: true)
    }

    private func showTaskDetail(_ task: ModuleTask) {
        Task { [weak self] in
            let detailedTask: ModuleTask
            do {
                detailedTask = try await SupabaseModulesRepository().fetchTask(id: task.id)
            } catch {
                detailedTask = task
            }

            await MainActor.run {
                self?.pushTaskDetail(detailedTask)
            }
        }
    }

    private func pushTaskDetail(_ task: ModuleTask) {
        let viewController = TaskDetailViewController(task: task)
        viewController.navigationItem.largeTitleDisplayMode = .never

        viewController.onCompleteTapped = { [weak self] task in
            self?.showDailyReflection(task)
        }

        navigationController?.pushViewController(viewController, animated: true)
    }

    private func showDailyReflection(_ task: ModuleTask) {
        let modulesRepository = SupabaseModulesRepository()
        let progressRepository = SupabaseUserProgressRepository()
        let badgesRepository = BadgesRepository()
        let levelsRepository = SupabaseLevelsRepository()
        let fetchQuestionsUseCase = FetchTaskReflectionQuestionsUseCase(repository: progressRepository)
        let saveAnswersUseCase = SaveTaskReflectionAnswersUseCase(repository: progressRepository)
        let completeTaskUseCase = CompleteTaskUseCase(
            modulesRepository: modulesRepository,
            progressRepository: progressRepository,
            badgesRepository: badgesRepository,
            levelsRepository: levelsRepository
        )
        let viewController = DailyReflectionViewController(
            task: task,
            userID: userID,
            fetchQuestionsUseCase: fetchQuestionsUseCase,
            saveAnswersUseCase: saveAnswersUseCase,
            completeTaskUseCase: completeTaskUseCase
        )
        viewController.navigationItem.largeTitleDisplayMode = .never
        viewController.onCompleted = { [weak self] in
            self?.navigationController?.popToRootViewController(animated: true)
        }
        navigationController?.pushViewController(viewController, animated: true)
    }
}
