//
//  AuthProfileDTO.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

struct AuthProfileDTO: Codable {
    let id: UUID
    let email: String
    let displayName: String?
    let avatarUrl: String?
    let currentXp: Int
    let currentLevel: Int
    let currentStreak: Int
    let accessStatus: String
    let trialStartedAt: Date?
    let trialEndsAt: Date?
    let appleOriginalTransactionId: String?
    let appleLatestTransactionId: String?
    let appleProductId: String?
    let subscriptionSyncedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}

struct ProfileInsertDTO: Encodable {
    let id: UUID
    let email: String
    let displayName: String
    let currentXp: Int
    let currentLevel: Int
    let currentStreak: Int
    let accessStatus: String
    let trialStartedAt: Date
    let trialEndsAt: Date
}

struct AuthProfileUpdateDTO: Encodable {
    let displayName: String?
    let avatarUrl: String?
    let currentXp: Int
    let currentLevel: Int
    let currentStreak: Int
    let accessStatus: String
    let trialStartedAt: Date?
    let trialEndsAt: Date?
    let appleOriginalTransactionId: String?
    let appleLatestTransactionId: String?
    let appleProductId: String?
    let subscriptionSyncedAt: Date?
}

enum AuthProfileMapper {
    static func map(_ dto: AuthProfileDTO) -> Profile {
        Profile(
            id: dto.id,
            email: dto.email,
            displayName: dto.displayName,
            avatarURL: dto.avatarUrl.flatMap(URL.init(string:)),
            currentXP: dto.currentXp,
            currentLevel: dto.currentLevel,
            currentStreak: dto.currentStreak,
            accessStatus: AccessStatus(rawValue: dto.accessStatus) ?? .guest,
            trialStartedAt: dto.trialStartedAt,
            trialEndsAt: dto.trialEndsAt,
            appleOriginalTransactionID: dto.appleOriginalTransactionId,
            appleLatestTransactionID: dto.appleLatestTransactionId,
            appleProductID: dto.appleProductId,
            subscriptionSyncedAt: dto.subscriptionSyncedAt,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
