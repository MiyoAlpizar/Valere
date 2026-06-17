//
//  UserProgressRepositoryProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol UserProgressRepositoryProtocol {
    func fetchProfile(userID: UUID) async throws -> UserProfile
    func updateProfile(userID: UUID, currentXP: Int?, currentLevel: Int?, currentStreak: Int?) async throws
    func fetchModuleProgress(userID: UUID) async throws -> [UserModuleProgress]
    func upsertModuleProgress(
        userID: UUID,
        moduleID: UUID,
        status: UserProgressStatus,
        startedAt: Date?,
        completedAt: Date?
    ) async throws
    func fetchTaskProgress(userID: UUID) async throws -> [UserTaskProgress]
    func upsertTaskProgress(userID: UUID, taskID: UUID, status: UserProgressStatus, completedAt: Date?) async throws
    func saveReflection(userID: UUID, moduleID: UUID, taskDay: Int, questionID: UUID, answer: String) async throws
}
