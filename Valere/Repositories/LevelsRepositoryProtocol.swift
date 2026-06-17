//
//  LevelsRepositoryProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol LevelsRepositoryProtocol {
    func fetchLevels() async throws -> [LevelDefinition]
}
