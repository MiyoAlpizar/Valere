//
//  BadgeMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum BadgeMapper {
    static func map(_ dto: BadgeDTO, isUnlocked: Bool = false) -> Badge {
        Badge(
            id: dto.id,
            title: dto.title,
            description: dto.description,
            systemImageName: dto.iconName,
            isUnlocked: isUnlocked,
            unlockCondition: dto.unlockCondition,
            xpReward: dto.xpReward
        )
    }

    static func map(_ dto: UserBadgeDTO) -> UserBadge {
        UserBadge(
            id: dto.id,
            userID: dto.userId,
            badgeID: dto.badgeId,
            unlockedAt: dto.unlockedAt,
            createdAt: dto.createdAt
        )
    }
}
