//
//  FetchTaskReflectionAnswersUseCase.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

struct FetchTaskReflectionAnswersUseCase {
    private let repository: UserProgressRepositoryProtocol

    init(repository: UserProgressRepositoryProtocol) {
        self.repository = repository
    }

    func execute(userID: UUID, moduleID: UUID, taskID: UUID) async throws -> [UserTaskReflectionAnswerDTO] {
        let answers = try await repository.fetchTaskReflectionAnswers(userID: userID, moduleID: moduleID)
        return answers.filter { $0.taskId == taskID }
    }
}
