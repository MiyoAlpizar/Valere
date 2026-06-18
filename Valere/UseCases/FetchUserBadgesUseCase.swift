//
//  FetchUserBadgesUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchUserBadgesUseCase {
    private let repository: BadgesRepositoryProtocol

    init(repository: BadgesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(userID: UUID) async throws -> [UserBadge] {
        try await repository.fetchUserBadges(userID: userID)
    }
}
