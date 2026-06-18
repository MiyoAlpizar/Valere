//
//  FetchModulesUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchModulesUseCase {
    private let repository: ModulesRepositoryProtocol

    init(repository: ModulesRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [ValereModule] {
        try await repository.fetchModules()
    }
}
