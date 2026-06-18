//
//  UserProfile.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserProfile: Identifiable {
    let id: UUID
    let email: String
    let displayName: String?
    let avatarURL: URL?
    let currentXP: Int
    let currentLevel: Int
    let currentStreak: Int
    let createdAt: Date
    let updatedAt: Date
}
