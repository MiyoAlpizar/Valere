//
//  ModulesCoordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModulesCoordinator: Coordinator {
    var navigationController: UINavigationController?
    private let appSession: AppSession
    private let authService: AuthService
    private var authCoordinator: AuthCoordinator?

    init(
        appSession: AppSession,
        navigationController: UINavigationController = UINavigationController(),
        authService: AuthService = AuthService()
    ) {
        self.appSession = appSession
        self.navigationController = navigationController
        self.authService = authService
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
        let progressRepository = SupabaseUserProgressRepository()
        let viewModel = ModuleTasksViewModel(
            module: module,
            fetchModuleTasksUseCase: useCase,
            progressRepository: progressRepository,
            userID: appSession.authUser?.id,
            authService: authService
        )
        let viewController = ModuleTasksViewController(module: module, viewModel: viewModel)
        viewController.navigationItem.largeTitleDisplayMode = .never

        viewController.onTaskSelected = { [weak self] task in
            self?.showTaskDetail(task)
        }
        viewController.onTaskSummarySelected = { [weak self] task in
            self?.showTaskSummary(task)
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
            self?.beginTaskCompletion(task)
        }

        navigationController?.pushViewController(viewController, animated: true)
    }

    private func beginTaskCompletion(_ task: ModuleTask) {
        Task { [weak self] in
            guard let self else { return }

            if let user = appSession.authUser {
                await MainActor.run {
                    self.showDailyReflection(task, userID: user.id)
                }
                return
            }

            await MainActor.run {
                self.presentAuthRequiredFlow(for: task)
            }
        }
    }

    private func presentAuthRequiredFlow(for task: ModuleTask) {
        let authNavigationController = UINavigationController()
        authNavigationController.modalPresentationStyle = .fullScreen

        let authCoordinator = AuthCoordinator(
            navigationController: authNavigationController,
            allowsGuestAccess: false
        )
        authCoordinator.onFinish = { [weak self, weak authNavigationController] in
            guard let self else { return }
            Task {
                _ = await self.appSession.refresh()
                authNavigationController?.dismiss(animated: true) {
                    self.authCoordinator = nil
                    self.beginTaskCompletion(task)
                }
            }
        }

        self.authCoordinator = authCoordinator
        authCoordinator.start()
        navigationController?.present(authNavigationController, animated: true)
    }

    private func showDailyReflection(_ task: ModuleTask, userID: UUID) {
        let viewController = makeDailyReflectionViewController(task: task, userID: userID, mode: .completion)
        viewController.onCompleted = { [weak self] in
            self?.returnToModuleTasksAndRefresh()
        }
        navigationController?.pushViewController(viewController, animated: true)
    }

    private func showTaskSummary(_ task: ModuleTask) {
        Task { [weak self] in
            guard let self else { return }

            if let user = appSession.authUser {
                await MainActor.run {
                    let viewController = TaskDetailViewController(task: task, mode: .summary)
                    viewController.navigationItem.largeTitleDisplayMode = .never
                    viewController.onSummaryTapped = { [weak self] task in
                        let summaryViewController = self?.makeDailyReflectionViewController(
                            task: task,
                            userID: user.id,
                            mode: .summary
                        )
                        guard let summaryViewController else { return }
                        self?.navigationController?.pushViewController(summaryViewController, animated: true)
                    }
                    self.navigationController?.pushViewController(viewController, animated: true)
                }
                return
            }

            await MainActor.run {
                self.presentAuthRequiredFlow(for: task)
            }
        }
    }

    private func makeDailyReflectionViewController(
        task: ModuleTask,
        userID: UUID,
        mode: DailyReflectionMode
    ) -> DailyReflectionViewController {
        let modulesRepository = SupabaseModulesRepository()
        let progressRepository = SupabaseUserProgressRepository()
        let badgesRepository = BadgesRepository()
        let levelsRepository = SupabaseLevelsRepository()
        let fetchQuestionsUseCase = FetchTaskReflectionQuestionsUseCase(repository: progressRepository)
        let fetchAnswersUseCase = FetchTaskReflectionAnswersUseCase(repository: progressRepository)
        let saveAnswersUseCase = SaveTaskReflectionAnswersUseCase(repository: progressRepository)
        let completeTaskUseCase = CompleteTaskUseCase(
            modulesRepository: modulesRepository,
            progressRepository: progressRepository,
            badgesRepository: badgesRepository,
            levelsRepository: levelsRepository,
            subscriptionStatusProvider: AppSessionSubscriptionStatusProvider(session: appSession)
        )
        let viewController = DailyReflectionViewController(
            task: task,
            userID: userID,
            mode: mode,
            fetchQuestionsUseCase: fetchQuestionsUseCase,
            fetchAnswersUseCase: fetchAnswersUseCase,
            saveAnswersUseCase: saveAnswersUseCase,
            completeTaskUseCase: completeTaskUseCase
        )
        viewController.navigationItem.largeTitleDisplayMode = .never
        return viewController
    }

    private func returnToModuleTasksAndRefresh() {
        Task { await appSession.refresh() }
        guard let navigationController else { return }

        if let tasksViewController = navigationController.viewControllers
            .reversed()
            .first(where: { $0 is ModuleTasksViewController }) as? ModuleTasksViewController {
            navigationController.popToViewController(tasksViewController, animated: true)
            tasksViewController.reloadTasks()
        } else {
            navigationController.popToRootViewController(animated: true)
        }
    }
}
