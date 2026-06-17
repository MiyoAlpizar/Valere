//
//  BadgesRepositoryProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol BadgesRepositoryProtocol {
    func fetchBadges() async throws -> [Badge]
}
