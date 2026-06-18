//
//  UserBadgeDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserBadgeDTO: Decodable {
    let id: UUID
    let userId: UUID
    let badgeId: UUID
    let unlockedAt: Date
    let createdAt: Date
}

struct UserBadgeInsertDTO: Encodable {
    let userId: UUID
    let badgeId: UUID
}
