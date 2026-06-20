//
//  Profile.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

struct Profile: Identifiable {
    let id: UUID
    let email: String
    let displayName: String?
    let avatarURL: URL?
    let currentXP: Int
    let currentLevel: Int
    let currentStreak: Int
    let accessStatus: AccessStatus
    let trialStartedAt: Date?
    let trialEndsAt: Date?
    let appleOriginalTransactionID: String?
    let appleLatestTransactionID: String?
    let appleProductID: String?
    let subscriptionSyncedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}
