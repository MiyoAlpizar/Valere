//
//  FetchModuleDetailUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchModuleDetailUseCase {
    private let repository: ModulesRepositoryProtocol

    init(repository: ModulesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(moduleID: UUID) async throws -> ModuleDetail {
        async let module = repository.fetchModule(id: moduleID)
        async let lessons = repository.fetchLessons(moduleID: moduleID)
        async let tasks = repository.fetchTasks(moduleID: moduleID)

        return try await ModuleDetail(
            module: module,
            lessons: lessons,
            tasks: tasks
        )
    }
}
