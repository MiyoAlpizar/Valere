//
//  SupabaseLevelsRepository.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseLevelsRepository: LevelsRepositoryProtocol {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared) {
        do {
            self.init(apiClient: try provider.client())
        } catch {
            self.init(apiClient: FailingLevelsAPIClient(error: error))
        }
    }

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchLevels() async throws -> [LevelDefinition] {
        do {
            let dtos: [LevelDTO] = try await apiClient.request(LevelsEndpoint.levels())
            return dtos.map(LevelMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }
}

private final class FailingLevelsAPIClient: APIClientProtocol {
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
