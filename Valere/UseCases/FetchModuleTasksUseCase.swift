//
//  FetchModuleTasksUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchModuleTasksUseCase {
    private let repository: ModuleTasksRepositoryProtocol

    init(repository: ModuleTasksRepositoryProtocol) {
        self.repository = repository
    }

    func execute(moduleId: UUID) async throws -> [ModuleTask] {
        try await repository.fetchTasks(moduleId: moduleId)
    }
}
