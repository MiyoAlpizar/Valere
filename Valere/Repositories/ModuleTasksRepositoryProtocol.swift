//
//  ModuleTasksRepositoryProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol ModuleTasksRepositoryProtocol {
    func fetchTasks(moduleId: UUID) async throws -> [ModuleTask]
}
