//
//  ModulesRepositoryProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol ModulesRepositoryProtocol {
    func fetchModules() async throws -> [Module]
}
