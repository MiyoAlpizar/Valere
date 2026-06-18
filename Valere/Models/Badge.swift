//
//  Badge.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct Badge: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let systemImageName: String
    let isUnlocked: Bool
    let unlockCondition: String?
    let xpReward: Int

    init(
        id: UUID,
        title: String,
        description: String,
        systemImageName: String,
        isUnlocked: Bool,
        unlockCondition: String? = nil,
        xpReward: Int = 0
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.systemImageName = systemImageName
        self.isUnlocked = isUnlocked
        self.unlockCondition = unlockCondition
        self.xpReward = xpReward
    }
}
