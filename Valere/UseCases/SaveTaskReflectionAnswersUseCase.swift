//
//  SaveTaskReflectionAnswersUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 18/06/26.
//

import Foundation

struct SaveTaskReflectionAnswersUseCase {
    private let repository: UserProgressRepositoryProtocol

    init(repository: UserProgressRepositoryProtocol) {
        self.repository = repository
    }

    func execute(_ answers: [UserTaskReflectionAnswerUpsertDTO]) async throws {
        try await repository.upsertTaskReflectionAnswers(answers)
    }
}
