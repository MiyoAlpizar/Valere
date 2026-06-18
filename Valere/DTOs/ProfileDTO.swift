//
//  ProfileDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ProfileDTO: Decodable {
    let id: UUID
    let email: String
    let displayName: String?
    let avatarUrl: String?
    let currentXp: Int
    let currentLevel: Int
    let currentStreak: Int
    let createdAt: Date
    let updatedAt: Date
}

struct ProfileUpdateDTO: Encodable {
    let currentXp: Int?
    let currentLevel: Int?
    let currentStreak: Int?

    init(currentXp: Int? = nil, currentLevel: Int? = nil, currentStreak: Int? = nil) {
        self.currentXp = currentXp
        self.currentLevel = currentLevel
        self.currentStreak = currentStreak
    }
}
