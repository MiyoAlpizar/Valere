//
//  User.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct User: Identifiable {
    let id: UUID
    let name: String
    let currentLevel: Level
    let completedMissions: Int
    let streakDays: Int
    let earnedBadgeIDs: [UUID]
}
