//
//  SaveReflectionUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct SaveReflectionUseCase {
    private let repository: UserProgressRepositoryProtocol

    init(repository: UserProgressRepositoryProtocol) {
        self.repository = repository
    }

    func execute(userID: UUID, moduleID: UUID, taskDay: Int, questionID: UUID, answer: String) async throws {
        let trimmedAnswer = answer.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedAnswer.isEmpty else {
            throw RepositoryError.validation("La respuesta de reflexion no puede estar vacia.")
        }

        guard taskDay > 0 else {
            throw RepositoryError.validation("El dia de la tarea debe ser mayor a cero.")
        }

        try await repository.saveReflection(
            userID: userID,
            moduleID: moduleID,
            taskDay: taskDay,
            questionID: questionID,
            answer: trimmedAnswer
        )
    }
}
