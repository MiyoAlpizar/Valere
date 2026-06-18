//
//  SupabaseUserProgressRepository.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

final class SupabaseUserProgressRepository: UserProgressRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchProfile(userID: UUID) async throws -> UserProfile {
        do {
            let dtos: [ProfileDTO] = try await apiClient.request(ProgressEndpoint.profile(userID: userID))
            guard let dto = dtos.first else {
                throw RepositoryError.notFound
            }
            return ProfileMapper.map(dto)
        } catch let error as RepositoryError {
            throw error
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func updateProfile(userID: UUID, currentXP: Int?, currentLevel: Int?, currentStreak: Int?) async throws {
        let body = ProfileUpdateDTO(currentXp: currentXP, currentLevel: currentLevel, currentStreak: currentStreak)

        do {
            try await apiClient.requestNoResponse(ProgressEndpoint.updateProfile(userID: userID), body: body)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchModuleProgress(userID: UUID) async throws -> [UserModuleProgress] {
        do {
            let dtos: [UserModuleProgressDTO] = try await apiClient.request(
                ProgressEndpoint.userModuleProgress(userID: userID)
            )
            return dtos.map(ProgressMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func upsertModuleProgress(
        userID: UUID,
        moduleID: UUID,
        status: UserProgressStatus,
        startedAt: Date?,
        completedAt: Date?
    ) async throws {
        let body = UserModuleProgressUpsertDTO(
            userId: userID,
            moduleId: moduleID,
            status: status.rawValue,
            startedAt: startedAt,
            completedAt: completedAt
        )

        do {
            try await apiClient.requestNoResponse(ProgressEndpoint.upsertModuleProgress(), body: body)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTaskProgress(userID: UUID) async throws -> [UserTaskProgress] {
        do {
            let dtos: [UserTaskProgressDTO] = try await apiClient.request(ProgressEndpoint.userTaskProgress(userID: userID))
            return dtos.map(ProgressMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTaskProgress(userID: UUID, moduleID: UUID) async throws -> [UserTaskProgress] {
        do {
            let dtos: [UserTaskProgressDTO] = try await apiClient.request(
                ProgressEndpoint.userTaskProgress(userID: userID, moduleID: moduleID)
            )
            return dtos.map(ProgressMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTaskProgress(userID: UUID, moduleID: UUID, progressDate: Date) async throws -> [UserTaskProgress] {
        do {
            let dtos: [UserTaskProgressDTO] = try await apiClient.request(
                ProgressEndpoint.userTaskProgress(userID: userID, moduleID: moduleID, progressDate: progressDate)
            )
            return dtos.map(ProgressMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func upsertTaskProgress(
        userID: UUID,
        moduleID: UUID,
        taskID: UUID,
        status: UserProgressStatus,
        progressDate: Date,
        completedAt: Date?
    ) async throws {
        let body = UserTaskProgressUpsertDTO(
            userId: userID,
            moduleId: moduleID,
            taskId: taskID,
            status: status.rawValue,
            progressDate: DateOnlyFormatter.string(from: progressDate),
            feedback: nil,
            feedbackCharacterCount: nil,
            xpEarned: nil,
            completedAt: completedAt
        )

        do {
            try await apiClient.requestNoResponse(ProgressEndpoint.upsertTaskProgress(), body: body)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchReflections(userID: UUID, moduleID: UUID) async throws -> [UserReflection] {
        do {
            let dtos: [UserReflectionDTO] = try await apiClient.request(
                ProgressEndpoint.userReflections(userID: userID, moduleID: moduleID)
            )
            return dtos.map(ProgressMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func saveReflection(userID: UUID, moduleID: UUID, taskDay: Int, questionID: UUID, answer: String) async throws {
        let body = UserReflectionInsertDTO(
            userId: userID,
            moduleId: moduleID,
            taskDay: taskDay,
            questionId: questionID,
            answer: answer
        )

        do {
            try await apiClient.requestNoResponse(ProgressEndpoint.saveReflection(), body: body)
        } catch {
            throw RepositoryError.map(error)
        }
    }
}
