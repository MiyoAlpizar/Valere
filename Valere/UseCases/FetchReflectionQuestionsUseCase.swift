//
//  FetchReflectionQuestionsUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchReflectionQuestionsUseCase {
    private let repository: ModulesRepositoryProtocol

    init(repository: ModulesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(moduleID: UUID, day: Int) async throws -> [ReflectionQuestion] {
        guard day > 0 else {
            throw RepositoryError.validation("El dia de la tarea debe ser mayor a cero.")
        }

        return try await repository.fetchReflectionQuestions(moduleID: moduleID, day: day)
    }
}
