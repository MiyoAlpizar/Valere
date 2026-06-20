//
//  BadgesRepository.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseBadgesRepository: BadgesRepositoryProtocol {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared, sessionService: SessionService = .shared) {
        do {
            let config = try provider.config()
            let apiClient = SupabaseAPIClient(
                configuration: config.networkConfiguration,
                tokenProvider: SessionTokenProvider(sessionService: sessionService)
            )
            self.init(apiClient: apiClient)
        } catch {
            self.init(apiClient: FailingBadgesAPIClient(error: error))
        }
    }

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

private final class FailingBadgesAPIClient: APIClientProtocol {
    private let error: Error

    init(error: Error) {
        self.error = error
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        throw error
    }

    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T {
        throw error
    }

    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws {
        throw error
    }
}
