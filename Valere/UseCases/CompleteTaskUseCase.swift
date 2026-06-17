//
//  CompleteTaskUseCase.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct CompleteTaskUseCase {
    private let modulesRepository: ModulesRepositoryProtocol
    private let progressRepository: UserProgressRepositoryProtocol
    private let badgesRepository: BadgesRepositoryProtocol
    private let levelsRepository: LevelsRepositoryProtocol
    private let firstTaskBadgeCondition = "complete_first_task"

    init(
        modulesRepository: ModulesRepositoryProtocol,
        progressRepository: UserProgressRepositoryProtocol,
        badgesRepository: BadgesRepositoryProtocol,
        levelsRepository: LevelsRepositoryProtocol
    ) {
        self.modulesRepository = modulesRepository
        self.progressRepository = progressRepository
        self.badgesRepository = badgesRepository
        self.levelsRepository = levelsRepository
    }

    func execute(userID: UUID, taskID: UUID) async throws {
        let completedAt = Date()
        let task = try await modulesRepository.fetchTask(id: taskID)

        try await progressRepository.upsertTaskProgress(
            userID: userID,
            taskID: taskID,
            status: .completed,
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

        try await updateModuleProgressIfNeeded(userID: userID, task: task, completedAt: completedAt)
        try await unlockFirstStepBadgeIfNeeded(userID: userID)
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

    private func updateModuleProgressIfNeeded(userID: UUID, task: ModuleTask, completedAt: Date) async throws {
        let tasks = try await modulesRepository.fetchTasks(moduleID: task.moduleID)
        let requiredTaskIDs = Set(tasks.filter(\.isRequired).map(\.id))

        guard !requiredTaskIDs.isEmpty else {
            try await progressRepository.upsertModuleProgress(
                userID: userID,
                moduleID: task.moduleID,
                status: .inProgress,
                startedAt: completedAt,
                completedAt: nil
            )
            return
        }

        let completedTaskIDs = Set(
            try await progressRepository
                .fetchTaskProgress(userID: userID)
                .filter { $0.status == .completed }
                .map(\.taskID)
        )

        let status: UserProgressStatus = requiredTaskIDs.isSubset(of: completedTaskIDs) ? .completed : .inProgress

        try await progressRepository.upsertModuleProgress(
            userID: userID,
            moduleID: task.moduleID,
            status: status,
            startedAt: completedAt,
            completedAt: status == .completed ? completedAt : nil
        )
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
