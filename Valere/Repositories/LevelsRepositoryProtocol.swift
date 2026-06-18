//
//  LevelsRepositoryProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol LevelsRepositoryProtocol {
    func fetchLevels() async throws -> [LevelDefinition]
}
