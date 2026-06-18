//
//  FetchTaskReflectionQuestionsUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 18/06/26.
//

import Foundation

struct FetchTaskReflectionQuestionsUseCase {
    private let repository: UserProgressRepositoryProtocol

    init(repository: UserProgressRepositoryProtocol) {
        self.repository = repository
    }

    func execute(taskID: UUID) async throws -> [TaskReflectionQuestion] {
        try await repository.fetchTaskReflectionQuestions(taskID: taskID)
    }

    func execute(task: ModuleTask) async throws -> [TaskReflectionQuestion] {
        do {
            return try await repository.fetchTaskReflectionQuestions(taskID: task.id)
        } catch {
            return try await repository.fetchTaskReflectionQuestions(moduleID: task.moduleID, day: task.day)
        }
    }
}
