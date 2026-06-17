//
//  ModulesRepository.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

final class ModulesRepository: ModulesRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchModules() async throws -> [Module] {
        let dtos: [ModuleDTO] = try await apiClient.request(SupabaseEndpoint.modules())
        return try dtos.map { try $0.toDomain() }
    }
}
