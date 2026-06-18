//
//  FetchUserProgressUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchUserProgressUseCase {
    private let repository: UserProgressRepositoryProtocol

    init(repository: UserProgressRepositoryProtocol) {
        self.repository = repository
    }

    func execute(userID: UUID) async throws -> UserProgressSnapshot {
        async let profile = repository.fetchProfile(userID: userID)
        async let moduleProgress = repository.fetchModuleProgress(userID: userID)
        async let taskProgress = repository.fetchTaskProgress(userID: userID)

        return try await UserProgressSnapshot(
            profile: profile,
            moduleProgress: moduleProgress,
            taskProgress: taskProgress
        )
    }
}
