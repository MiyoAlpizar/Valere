//
//  FetchBadgesUseCase.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct FetchBadgesUseCase {
    private let repository: BadgesRepositoryProtocol

    init(repository: BadgesRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [Badge] {
        try await repository.fetchBadges()
    }
}
