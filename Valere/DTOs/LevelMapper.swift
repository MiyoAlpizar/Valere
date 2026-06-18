//
//  LevelMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum LevelMapper {
    static func map(_ dto: LevelDTO) -> LevelDefinition {
        LevelDefinition(
            id: dto.id,
            levelNumber: dto.levelNumber,
            title: dto.title,
            minXP: dto.minXp,
            maxXP: dto.maxXp,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
