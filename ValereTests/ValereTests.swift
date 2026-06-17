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

    @Test func modulesRepositoryMapsDTOsWithoutNetwork() async throws {
        let moduleID = UUID()
        let missionID = UUID()
        let apiClient = MockAPIClient(response: [
            ModuleDTO(
                id: moduleID,
                title: "Claridad",
                subtitle: "Dirección y enfoque.",
                progress: 0.5,
                missions: [
                    MissionDTO(
                        id: missionID,
                        title: "Intención diaria",
                        description: "Define una acción concreta.",
                        isCompleted: false,
                        points: 20
                    )
                ]
            )
        ])
        let repository = ModulesRepository(apiClient: apiClient)

        let modules = try await repository.fetchModules()

        #expect(modules.count == 1)
        #expect(modules.first?.id == moduleID)
        #expect(modules.first?.missions.first?.id == missionID)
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
