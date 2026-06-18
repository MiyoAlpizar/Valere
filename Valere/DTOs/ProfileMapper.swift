//
//  ProfileMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ProfileMapper {
    static func map(_ dto: ProfileDTO) -> UserProfile {
        UserProfile(
            id: dto.id,
            email: dto.email,
            displayName: dto.displayName,
            avatarURL: dto.avatarUrl.flatMap(URL.init(string:)),
            currentXP: dto.currentXp,
            currentLevel: dto.currentLevel,
            currentStreak: dto.currentStreak,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
