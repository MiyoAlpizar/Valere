//
//  FetchLevelsUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchLevelsUseCase {
    private let repository: LevelsRepositoryProtocol

    init(repository: LevelsRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [LevelDefinition] {
        try await repository.fetchLevels()
    }
}
