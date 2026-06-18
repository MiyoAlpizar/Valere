//
//  ModuleTasksViewModel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ModuleTasksViewState {
    case idle
    case loading
    case loaded([ModuleTask])
    case error(String)
}

final class ModuleTasksViewModel {
    var onStateChange: ((ModuleTasksViewState) -> Void)?

    private let module: ValereModule
    private let fetchModuleTasksUseCase: FetchModuleTasksUseCase
    private let progressRepository: UserProgressRepositoryProtocol?
    private let userID: UUID?
    private var taskProgress: [UserTaskProgress] = []
    private(set) var completedDays = 0
    private(set) var currentAvailableDay = 1
    private(set) var canCompleteToday = true
    private(set) var nextAvailableDate: Date?
    private(set) var state: ModuleTasksViewState = .idle {
        didSet {
            onStateChange?(state)
        }
    }

    init(
        module: ValereModule,
        fetchModuleTasksUseCase: FetchModuleTasksUseCase,
        progressRepository: UserProgressRepositoryProtocol? = nil,
        userID: UUID? = nil
    ) {
        self.module = module
        self.fetchModuleTasksUseCase = fetchModuleTasksUseCase
        self.progressRepository = progressRepository
        self.userID = userID
    }

    func loadTasks() {
        state = .loading

        Task { [weak self] in
            guard let self else { return }

            do {
                let tasks = try await fetchModuleTasksUseCase.execute(moduleId: module.id)
                let progress = try await fetchProgressIfAvailable()
                applyProgressSummary(tasks: tasks, progress: progress)
                state = .loaded(tasks)
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }

    func availability(for task: ModuleTask, tasks: [ModuleTask]) -> ModuleTaskAvailability {
        ModuleDailyProgressRules.availability(for: task, tasks: tasks, progress: taskProgress)
    }

    private func fetchProgressIfAvailable() async throws -> [UserTaskProgress] {
        guard let userID, let progressRepository else {
            return []
        }

        return try await progressRepository.fetchTaskProgress(userID: userID, moduleID: module.id)
    }

    private func applyProgressSummary(tasks: [ModuleTask], progress: [UserTaskProgress]) {
        taskProgress = progress
        let summary = ModuleDailyProgressRules.summary(tasks: tasks, progress: progress)
        completedDays = summary.completedDays
        currentAvailableDay = summary.currentAvailableDay
        canCompleteToday = summary.canCompleteToday
        nextAvailableDate = summary.nextAvailableDate
    }
}
