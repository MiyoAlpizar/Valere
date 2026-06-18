//
//  UserProgressRepositoryProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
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
    func fetchTaskProgress(userID: UUID, moduleID: UUID) async throws -> [UserTaskProgress]
    func fetchTaskProgress(userID: UUID, moduleID: UUID, progressDate: Date) async throws -> [UserTaskProgress]
    func upsertTaskProgress(
        userID: UUID,
        moduleID: UUID,
        taskID: UUID,
        status: UserProgressStatus,
        progressDate: Date,
        completedAt: Date?
    ) async throws
    func fetchReflections(userID: UUID, moduleID: UUID) async throws -> [UserReflection]
    func saveReflection(userID: UUID, moduleID: UUID, taskDay: Int, questionID: UUID, answer: String) async throws
    func fetchTaskReflectionQuestions(taskID: UUID) async throws -> [TaskReflectionQuestion]
    func fetchTaskReflectionQuestions(moduleID: UUID, day: Int) async throws -> [TaskReflectionQuestion]
    func fetchTaskReflectionAnswers(userID: UUID, moduleID: UUID) async throws -> [UserTaskReflectionAnswerDTO]
    func upsertTaskReflectionAnswers(_ answers: [UserTaskReflectionAnswerUpsertDTO]) async throws
}
