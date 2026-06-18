//
//  BadgesRepositoryProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol BadgesRepositoryProtocol {
    func fetchBadges() async throws -> [Badge]
    func fetchUserBadges(userID: UUID) async throws -> [UserBadge]
    func unlockBadge(userID: UUID, badgeID: UUID) async throws
}
