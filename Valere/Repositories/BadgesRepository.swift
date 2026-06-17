//
//  BadgesRepository.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

final class BadgesRepository: BadgesRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchBadges() async throws -> [Badge] {
        let dtos: [BadgeDTO] = try await apiClient.request(SupabaseEndpoint.badges())
        return try dtos.map { try $0.toDomain() }
    }
}
