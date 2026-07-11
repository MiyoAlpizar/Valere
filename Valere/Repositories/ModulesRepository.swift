//
//  ModulesRepository.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseModulesRepository: ModulesRepositoryProtocol {
    private let apiClient: APIClientProtocol

    convenience init(provider: SupabaseClientProvider = .shared) {
        do {
            self.init(apiClient: try provider.client())
        } catch {
            self.init(apiClient: FailingAPIClient(error: error))
        }
    }

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchModules() async throws -> [ValereModule] {
        try await fetchActiveModules()
    }

    func fetchActiveModules() async throws -> [ValereModule] {
        do {
            let dtos: [ModuleDTO] = try await apiClient.request(ModulesEndpoint.activeModules())
            return dtos.map(ModuleMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchModule(id: UUID) async throws -> ValereModule {
        do {
            let dtos: [ModuleDTO] = try await apiClient.request(ModulesEndpoint.module(id: id))
            guard let dto = dtos.first else {
                throw RepositoryError.notFound
            }
            return ModuleMapper.map(dto)
        } catch let error as RepositoryError {
            throw error
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchLessons(moduleID: UUID) async throws -> [ModuleLesson] {
        do {
            let dtos: [ModuleLessonDTO] = try await apiClient.request(ModulesEndpoint.lessons(moduleID: moduleID))
            return dtos.map(ModuleLessonMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTasks(moduleID: UUID) async throws -> [ModuleTask] {
        do {
            let dtos: [ModuleTaskDTO] = try await apiClient.request(ModulesEndpoint.tasks(moduleID: moduleID))
            return dtos.map(ModuleTaskMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchTask(id: UUID) async throws -> ModuleTask {
        do {
            let dtos: [ModuleTaskDTO] = try await apiClient.request(ModulesEndpoint.task(id: id))
            guard let dto = dtos.first else {
                throw RepositoryError.notFound
            }
            return ModuleTaskMapper.map(dto)
        } catch let error as RepositoryError {
            throw error
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchUnlockRule(moduleID: UUID) async throws -> ModuleUnlockRule? {
        do {
            let dtos: [ModuleUnlockRuleDTO] = try await apiClient.request(ModulesEndpoint.unlockRule(moduleID: moduleID))
            return dtos.first.map(ModuleUnlockRuleMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchReflectionQuestions(moduleID: UUID) async throws -> [ReflectionQuestion] {
        do {
            let dtos: [ReflectionQuestionDTO] = try await apiClient.request(
                ModulesEndpoint.reflectionQuestions(moduleID: moduleID)
            )
            return dtos.map(ReflectionQuestionMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }

    func fetchReflectionQuestions(moduleID: UUID, day: Int) async throws -> [ReflectionQuestion] {
        do {
            let dtos: [ReflectionQuestionDTO] = try await apiClient.request(
                ModulesEndpoint.reflectionQuestions(moduleID: moduleID, day: day)
            )
            return dtos.map(ReflectionQuestionMapper.map)
        } catch {
            throw RepositoryError.map(error)
        }
    }
}

typealias ModulesRepository = SupabaseModulesRepository

private final class FailingAPIClient: APIClientProtocol {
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
