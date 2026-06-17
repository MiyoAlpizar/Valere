//
//  SupabaseLevelsRepository.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

final class SupabaseLevelsRepository: LevelsRepositoryProtocol {
    private let apiClient: APIClientProtocol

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
