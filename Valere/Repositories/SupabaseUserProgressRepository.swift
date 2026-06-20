//
//  SupabaseUserProgressRepository.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseUserProgressRepository: UserProgressRepositoryProtocol {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared, sessionService: SessionService = .shared) {
        do {
            let config = try provider.config()
            let apiClient = SupabaseAPIClient(
                configuration: config.networkConfiguration,
                tokenProvider: SessionTokenProvider(sessionService: sessionService)
            )
            self.init(apiClient: apiClient)
        } catch {
            self.init(apiClient: FailingUserProgressAPIClient(error: error))
        }
    }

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

    func fetchTaskReflectionQuestions(taskID: UUID) async throws -> [TaskReflectionQuestion] {
        do {
            let dtos: [TaskReflectionQuestionDTO] = try await apiClient.request(
                ProgressEndpoint.taskReflectionQuestions(taskID: taskID)
            )
            return mapTaskReflectionQuestions(dtos)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTaskReflectionQuestions(moduleID: UUID, day: Int) async throws -> [TaskReflectionQuestion] {
        do {
            let dtos: [TaskReflectionQuestionDTO] = try await apiClient.request(
                ProgressEndpoint.taskReflectionQuestions(moduleID: moduleID, day: day)
            )
            return mapTaskReflectionQuestions(dtos)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTaskReflectionAnswers(userID: UUID, moduleID: UUID) async throws -> [UserTaskReflectionAnswerDTO] {
        do {
            let dtos: [UserTaskReflectionAnswerDTO] = try await apiClient.request(
                ProgressEndpoint.userTaskReflectionAnswers(userID: userID, moduleID: moduleID)
            )
            return dtos
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func upsertTaskReflectionAnswers(_ answers: [UserTaskReflectionAnswerUpsertDTO]) async throws {
        guard !answers.isEmpty else { return }

        do {
            try await apiClient.requestNoResponse(ProgressEndpoint.upsertTaskReflectionAnswers(), body: answers)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    private func mapTaskReflectionQuestions(_ dtos: [TaskReflectionQuestionDTO]) -> [TaskReflectionQuestion] {
        dtos
            .map(TaskReflectionQuestionMapper.map)
            .filter(\.isActive)
            .sorted {
                if $0.isGlobal != $1.isGlobal {
                    return !$0.isGlobal && $1.isGlobal
                }
                return $0.orderIndex < $1.orderIndex
            }
    }
}

private final class FailingUserProgressAPIClient: APIClientProtocol {
    private let error: Error

    init(error: Error) {
        self.error = error
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        throw error
    }

    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T {
        throw error
    }

    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws {
        throw error
    }
}
