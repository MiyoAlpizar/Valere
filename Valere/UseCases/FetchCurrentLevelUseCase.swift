//
//  FetchCurrentLevelUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchCurrentLevelUseCase {
    private let repository: LevelsRepositoryProtocol

    init(repository: LevelsRepositoryProtocol) {
        self.repository = repository
    }

    func execute(currentXP: Int) async throws -> LevelDefinition {
        let levels = try await repository.fetchLevels()

        if let level = levels.first(where: { currentXP >= $0.minXP && ($0.maxXP.map { currentXP <= $0 } ?? true) }) {
            return level
        }

        throw RepositoryError.notFound
    }
}
