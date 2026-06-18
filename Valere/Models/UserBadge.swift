//
//  UserBadge.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserBadge: Identifiable {
    let id: UUID
    let userID: UUID
    let badgeID: UUID
    let unlockedAt: Date
    let createdAt: Date
}
