//
//  CompleteTaskUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct CompleteTaskUseCase {
    private let modulesRepository: ModulesRepositoryProtocol
    private let progressRepository: UserProgressRepositoryProtocol
    private let badgesRepository: BadgesRepositoryProtocol
    private let levelsRepository: LevelsRepositoryProtocol
    private let subscriptionStatusProvider: SubscriptionStatusProviderProtocol
    private let firstTaskBadgeCondition = "complete_first_task"

    init(
        modulesRepository: ModulesRepositoryProtocol,
        progressRepository: UserProgressRepositoryProtocol,
        badgesRepository: BadgesRepositoryProtocol,
        levelsRepository: LevelsRepositoryProtocol,
        subscriptionStatusProvider: SubscriptionStatusProviderProtocol
    ) {
        self.modulesRepository = modulesRepository
        self.progressRepository = progressRepository
        self.badgesRepository = badgesRepository
        self.levelsRepository = levelsRepository
        self.subscriptionStatusProvider = subscriptionStatusProvider
    }

    func execute(userID: UUID, taskID: UUID) async throws {
        let completedAt = Date()
        let task = try await modulesRepository.fetchTask(id: taskID)
        let module = try await modulesRepository.fetchModule(id: task.moduleID)
        let unlockRule = try await modulesRepository.fetchUnlockRule(moduleID: task.moduleID)
        if unlockRule?.requiresSubscription == true {
            try await validatePremiumAccess()
        }
        let tasks = try await modulesRepository.fetchTasks(moduleID: task.moduleID)
        let currentProgress = try await progressRepository.fetchTaskProgress(userID: userID, moduleID: task.moduleID)
        let todayProgress = try await progressRepository.fetchTaskProgress(
            userID: userID,
            moduleID: task.moduleID,
            progressDate: completedAt
        )

        guard !todayProgress.contains(where: { $0.status == .completed }) else {
            throw RepositoryError.validation("Ya completaste tu misión de hoy. Vuelve mañana.")
        }

        let availability = ModuleDailyProgressRules.availability(
            for: task,
            tasks: tasks,
            progress: currentProgress,
            today: completedAt
        )

        guard availability == .unlocked else {
            throw RepositoryError.validation("Esta misión aún está bloqueada.")
        }

        try await progressRepository.upsertTaskProgress(
            userID: userID,
            moduleID: task.moduleID,
            taskID: taskID,
            status: .completed,
            progressDate: completedAt,
            completedAt: completedAt
        )

        let profile = try await progressRepository.fetchProfile(userID: userID)
        let updatedXP = profile.currentXP + task.xpReward
        let updatedLevel = try await resolveLevelNumber(forXP: updatedXP)

        try await progressRepository.updateProfile(
            userID: userID,
            currentXP: updatedXP,
            currentLevel: updatedLevel,
            currentStreak: max(profile.currentStreak, 1)
        )

        try await updateModuleProgressIfNeeded(
            userID: userID,
            module: module,
            tasks: tasks,
            currentProgress: currentProgress,
            completedTask: task,
            completedAt: completedAt
        )
        try? await unlockFirstStepBadgeIfNeeded(userID: userID)
    }

    private func resolveLevelNumber(forXP xp: Int) async throws -> Int {
        let levels = try await levelsRepository.fetchLevels()
        let matchingLevel = levels
            .filter { level in
                xp >= level.minXP && level.maxXP.map { xp <= $0 } ?? true
            }
            .max { $0.levelNumber < $1.levelNumber }

        return matchingLevel?.levelNumber ?? 1
    }

    private func updateModuleProgressIfNeeded(
        userID: UUID,
        module: ValereModule,
        tasks: [ModuleTask],
        currentProgress: [UserTaskProgress],
        completedTask: ModuleTask,
        completedAt: Date
    ) async throws {
        let requiredTaskIDs = Set(tasks.filter(\.isRequired).map(\.id))
        let existingModuleProgress = try await progressRepository
            .fetchModuleProgress(userID: userID)
            .first { $0.moduleID == module.id }
        let startedAt = existingModuleProgress?.startedAt ?? completedAt

        guard !requiredTaskIDs.isEmpty else {
            try await progressRepository.upsertModuleProgress(
                userID: userID,
                moduleID: module.id,
                status: .inProgress,
                startedAt: startedAt,
                completedAt: nil
            )
            return
        }

        var completedTaskIDs = Set(currentProgress.filter { $0.status == .completed }.map(\.taskID))
        completedTaskIDs.insert(completedTask.id)

        let daysSinceStarted = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: startedAt),
            to: Calendar.current.startOfDay(for: completedAt)
        ).day.map { $0 + 1 } ?? 1
        let hasMinimumDays = daysSinceStarted >= module.minimumDays
        let hasCompletedRequiredTasks = requiredTaskIDs.isSubset(of: completedTaskIDs)
        let hasRequiredReflections = try await hasSavedRequiredReflections(
            userID: userID,
            moduleID: module.id,
            tasks: tasks
        )
        let isCompleted = hasCompletedRequiredTasks && hasMinimumDays && hasRequiredReflections
        let status: UserProgressStatus = isCompleted ? .completed : .inProgress

        try await progressRepository.upsertModuleProgress(
            userID: userID,
            moduleID: module.id,
            status: status,
            startedAt: startedAt,
            completedAt: isCompleted ? completedAt : nil
        )

        if isCompleted {
            try await unlockNextModuleIfAllowed(userID: userID, completedModule: module, completedAt: completedAt)
        }
    }

    private func hasSavedRequiredReflections(
        userID: UUID,
        moduleID: UUID,
        tasks: [ModuleTask]
    ) async throws -> Bool {
        var requiredQuestionIDs = Set<UUID>()

        for task in tasks where task.isRequired {
            let questions: [TaskReflectionQuestion]

            do {
                questions = try await progressRepository.fetchTaskReflectionQuestions(taskID: task.id)
            } catch {
                questions = try await progressRepository.fetchTaskReflectionQuestions(moduleID: moduleID, day: task.day)
            }

            requiredQuestionIDs.formUnion(questions.filter(\.isRequired).map(\.id))
        }

        guard !requiredQuestionIDs.isEmpty else {
            return true
        }

        let savedQuestionIDs = Set(
            try await progressRepository
                .fetchTaskReflectionAnswers(userID: userID, moduleID: moduleID)
                .map(\.questionId)
        )

        return requiredQuestionIDs.isSubset(of: savedQuestionIDs)
    }

    private func unlockNextModuleIfAllowed(userID: UUID, completedModule: ValereModule, completedAt: Date) async throws {
        let modules = try await modulesRepository.fetchActiveModules()
        guard let nextModule = modules
            .filter({ $0.orderIndex > completedModule.orderIndex })
            .sorted(by: { $0.orderIndex < $1.orderIndex })
            .first else {
            return
        }

        let unlockRule = try await modulesRepository.fetchUnlockRule(moduleID: nextModule.id)
        if unlockRule?.requiresSubscription == true {
            guard subscriptionStatusProvider.premiumAccessDecision() == .allowed else { return }
        }

        let progress = try await progressRepository.fetchModuleProgress(userID: userID)
        guard !progress.contains(where: { $0.moduleID == nextModule.id && $0.status != .locked }) else {
            return
        }

        try await progressRepository.upsertModuleProgress(
            userID: userID,
            moduleID: nextModule.id,
            status: .unlocked,
            startedAt: nil,
            completedAt: nil
        )
    }

    private func validatePremiumAccess() async throws {
        switch subscriptionStatusProvider.premiumAccessDecision() {
        case .allowed:
            return
        case .loginRequired:
            throw RepositoryError.authenticationRequired
        case .subscriptionRequired:
            throw RepositoryError.premiumAccessRequired
        case .statusLoading:
            throw RepositoryError.subscriptionStatusLoading
        case .verificationFailed:
            throw RepositoryError.subscriptionStatusUnavailable
        }
    }

    private func unlockFirstStepBadgeIfNeeded(userID: UUID) async throws {
        let unlockedBadgeIDs = Set(try await badgesRepository.fetchUserBadges(userID: userID).map(\.badgeID))
        let badges = try await badgesRepository.fetchBadges()

        guard let firstStepBadge = badges.first(where: { $0.unlockCondition == firstTaskBadgeCondition }),
              !unlockedBadgeIDs.contains(firstStepBadge.id) else {
            return
        }

        try await badgesRepository.unlockBadge(userID: userID, badgeID: firstStepBadge.id)
    }
}
