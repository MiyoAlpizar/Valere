//
//  SupabaseModuleTasksRepository.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseModuleTasksRepository: ModuleTasksRepositoryProtocol {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared) {
        do {
            self.init(apiClient: try provider.client())
        } catch {
            self.init(apiClient: FailingModuleTasksAPIClient(error: error))
        }
    }

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchTasks(moduleId: UUID) async throws -> [ModuleTask] {
        do {
            let dtos: [ModuleTaskDTO] = try await apiClient.request(ModulesEndpoint.tasks(moduleID: moduleId))
            return dtos.map(ModuleTaskMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }
}

private final class FailingModuleTasksAPIClient: APIClientProtocol {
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
