//
//  BadgesRepository.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

final class SupabaseBadgesRepository: BadgesRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchBadges() async throws -> [Badge] {
        do {
            let dtos: [BadgeDTO] = try await apiClient.request(BadgesEndpoint.badges())
            return dtos.map { BadgeMapper.map($0) }
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchUserBadges(userID: UUID) async throws -> [UserBadge] {
        do {
            let dtos: [UserBadgeDTO] = try await apiClient.request(BadgesEndpoint.userBadges(userID: userID))
            return dtos.map(BadgeMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func unlockBadge(userID: UUID, badgeID: UUID) async throws {
        let body = UserBadgeInsertDTO(userId: userID, badgeId: badgeID)

        do {
            try await apiClient.requestNoResponse(BadgesEndpoint.unlockBadge(), body: body)
        } catch {
            throw RepositoryError.map(error)
        }
    }
}

typealias BadgesRepository = SupabaseBadgesRepository
