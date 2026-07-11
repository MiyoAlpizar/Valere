//
//  ModulesRepositoryProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol ModulesRepositoryProtocol {
    func fetchModules() async throws -> [ValereModule]
    func fetchActiveModules() async throws -> [ValereModule]
    func fetchModule(id: UUID) async throws -> ValereModule
    func fetchLessons(moduleID: UUID) async throws -> [ModuleLesson]
    func fetchTasks(moduleID: UUID) async throws -> [ModuleTask]
    func fetchTask(id: UUID) async throws -> ModuleTask
    func fetchUnlockRule(moduleID: UUID) async throws -> ModuleUnlockRule?
    func fetchReflectionQuestions(moduleID: UUID) async throws -> [ReflectionQuestion]
    func fetchReflectionQuestions(moduleID: UUID, day: Int) async throws -> [ReflectionQuestion]
}
