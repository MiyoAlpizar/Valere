//
//  BadgeDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct BadgeDTO: Decodable {
    let id: UUID
    let title: String
    let description: String
    let iconName: String
    let unlockCondition: String
    let xpReward: Int
    let createdAt: Date
    let updatedAt: Date
}
