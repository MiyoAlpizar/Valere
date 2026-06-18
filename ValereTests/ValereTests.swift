//
//  ValereTests.swift
//  ValereTests
//
//  Created by Miyo Alpizar on 16/06/26.
//

import Foundation
import Testing
@testable import Valere

struct ValereTests {

    @Test func modulesRepositoryMapsSchemaDTOsWithoutNetwork() async throws {
        let moduleID = UUID()
        let now = Date()
        let apiClient = MockAPIClient(response: [
            ModuleDTO(
                id: moduleID,
                title: "Claridad",
                subtitle: "Dirección y enfoque.",
                description: "Define una accion concreta.",
                videoUrl: nil,
                orderIndex: 1,
                isActive: true,
                requiredLevel: 1,
                minimumDays: 7,
                createdAt: now,
                updatedAt: now
            )
        ])
        let repository = SupabaseModulesRepository(apiClient: apiClient)

        let modules = try await repository.fetchActiveModules()

        #expect(modules.count == 1)
        #expect(modules.first?.id == moduleID)
        #expect(modules.first?.title == "Claridad")
        #expect(modules.first?.requiredLevel == 1)
        #expect(modules.first?.minimumDays == 7)
    }
}

private final class MockAPIClient: APIClientProtocol {
    private let response: Any

    init(response: Any) {
        self.response = response
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        guard let response = response as? T else {
            throw NetworkError.decodingFailed
        }
        return response
    }

    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T {
        try await request(endpoint)
    }

    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws {}
}
