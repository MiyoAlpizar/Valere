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
    case loaded(ModuleTasksPresentation)
    case error(String)
}

enum MissionStatus {
    case completed
    case currentAvailable
    case locked
}

struct MissionPresentation {
    let task: ModuleTask
    let dayText: String
    let title: String
    let description: String
    let xpText: String
    let status: MissionStatus
    let actionText: String
    let lockedMessage: String
}

struct ModuleTasksPresentation {
    let moduleTitle: String
    let progressSubtitle: String
    let contextMessage: String
    let contextSymbolName: String
    let completedMissionsCount: Int
    let totalMissionsCount: Int
    let currentMissionIndex: Int
    let currentMissionStatus: MissionStatus
    let missions: [MissionPresentation]

    var progressFraction: Float {
        guard totalMissionsCount > 0 else { return 0 }
        return Float(completedMissionsCount) / Float(totalMissionsCount)
    }
}

final class ModuleTasksViewModel {
    var onStateChange: ((ModuleTasksViewState) -> Void)?

    private let module: ValereModule
    private let fetchModuleTasksUseCase: FetchModuleTasksUseCase
    private let progressRepository: UserProgressRepositoryProtocol?
    private let authService: AuthService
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
        userID: UUID? = nil,
        authService: AuthService = AuthService()
    ) {
        self.module = module
        self.fetchModuleTasksUseCase = fetchModuleTasksUseCase
        self.progressRepository = progressRepository
        self.userID = userID
        self.authService = authService
    }

    func loadTasks() {
        state = .loading

        Task { [weak self] in
            guard let self else { return }

            do {
                let tasks = try await fetchModuleTasksUseCase.execute(moduleId: module.id)
                let progress = try await fetchProgressIfAvailable()
                applyProgressSummary(tasks: tasks, progress: progress)
                state = .loaded(makePresentation(tasks: tasks))
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }

    func availability(for task: ModuleTask, tasks: [ModuleTask]) -> ModuleTaskAvailability {
        ModuleDailyProgressRules.availability(for: task, tasks: tasks, progress: taskProgress)
    }

    private func fetchProgressIfAvailable() async throws -> [UserTaskProgress] {
        let resolvedUserID: UUID?
        if let userID {
            resolvedUserID = userID
        } else {
            resolvedUserID = await authService.getCurrentUser()?.id
        }

        guard let resolvedUserID, let progressRepository else {
            return []
        }

        return try await progressRepository.fetchTaskProgress(userID: resolvedUserID, moduleID: module.id)
    }

    private func applyProgressSummary(tasks: [ModuleTask], progress: [UserTaskProgress]) {
        taskProgress = progress
        let summary = ModuleDailyProgressRules.summary(tasks: tasks, progress: progress)
        completedDays = summary.completedDays
        currentAvailableDay = summary.currentAvailableDay
        canCompleteToday = summary.canCompleteToday
        nextAvailableDate = summary.nextAvailableDate
    }

    private func makePresentation(tasks: [ModuleTask]) -> ModuleTasksPresentation {
        let sortedTasks = tasks.sorted { $0.day < $1.day }
        let completedTaskIDs = Set(taskProgress.filter { $0.status == .completed }.map(\.taskID))
        let completedCount = sortedTasks.filter { completedTaskIDs.contains($0.id) }.count
        let totalCount = sortedTasks.count
        let currentIndex = min(max(currentAvailableDay, 1), max(totalCount, 1))
        let statusByTaskID = Dictionary(uniqueKeysWithValues: sortedTasks.map { task in
            (task.id, missionStatus(from: availability(for: task, tasks: sortedTasks)))
        })
        let nextLockedDay = canCompleteToday ? nil : sortedTasks
            .first(where: { statusByTaskID[$0.id] == .locked })?
            .day

        let missions = sortedTasks.map { task in
            let availability = availability(for: task, tasks: sortedTasks)
            let status = statusByTaskID[task.id] ?? missionStatus(from: availability)
            return MissionPresentation(
                task: task,
                dayText: "Día \(task.day)",
                title: task.title,
                description: task.description,
                xpText: "+\(task.xpReward) XP",
                status: status,
                actionText: actionText(for: status),
                lockedMessage: lockedMessage(for: task, status: status, nextLockedDay: nextLockedDay)
            )
        }
        let currentStatus = missions.first(where: { $0.task.day == currentIndex })?.status ?? .locked

        return ModuleTasksPresentation(
            moduleTitle: module.title,
            progressSubtitle: "Día \(currentIndex) de \(max(totalCount, 1))",
            contextMessage: contextMessage(totalCount: totalCount, completedCount: completedCount, missions: missions),
            contextSymbolName: contextSymbolName(totalCount: totalCount, completedCount: completedCount, missions: missions),
            completedMissionsCount: completedCount,
            totalMissionsCount: totalCount,
            currentMissionIndex: currentIndex,
            currentMissionStatus: currentStatus,
            missions: missions
        )
    }

    private func missionStatus(from availability: ModuleTaskAvailability) -> MissionStatus {
        switch availability {
        case .completed:
            return .completed
        case .unlocked:
            return .currentAvailable
        case .locked:
            return .locked
        }
    }

    private func actionText(for status: MissionStatus) -> String {
        switch status {
        case .completed:
            return "Ver resumen"
        case .currentAvailable:
            return "Comenzar"
        case .locked:
            return canCompleteToday ? "Bloqueada" : "Mañana"
        }
    }

    private func lockedMessage(for task: ModuleTask, status: MissionStatus, nextLockedDay: Int?) -> String {
        guard status == .locked else {
            return ""
        }

        if task.day == nextLockedDay {
            return "Se desbloquea mañana"
        }

        return "Bloqueada"
    }

    private func contextMessage(totalCount: Int, completedCount: Int, missions: [MissionPresentation]) -> String {
        guard totalCount > 0 else {
            return "No hay misiones disponibles."
        }

        guard !taskProgress.isEmpty else {
            return "Comienza tu primera misión."
        }

        if completedCount >= totalCount {
            return "Módulo completado. Buen trabajo."
        }

        if !canCompleteToday {
            return "Misión de hoy completada. La siguiente se desbloquea mañana."
        }

        if missions.contains(where: { $0.status == .currentAvailable }) {
            return "Tienes una misión disponible para hoy."
        }

        return "La siguiente misión se desbloquea mañana."
    }

    private func contextSymbolName(totalCount: Int, completedCount: Int, missions: [MissionPresentation]) -> String {
        if totalCount > 0, completedCount >= totalCount {
            return "checkmark.seal.fill"
        }

        if !canCompleteToday {
            return "clock.fill"
        }

        if missions.contains(where: { $0.status == .currentAvailable }) {
            return "bolt.fill"
        }

        return "sparkles"
    }
}
