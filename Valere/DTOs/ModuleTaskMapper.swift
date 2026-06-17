//
//  ModuleTaskMapper.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

enum ModuleTaskMapper {
    static func map(_ dto: ModuleTaskDTO) -> ModuleTask {
        ModuleTask(
            id: dto.id,
            moduleID: dto.moduleId,
            day: dto.day,
            title: dto.title,
            description: dto.description,
            xpReward: dto.xpReward,
            orderIndex: dto.orderIndex,
            isRequired: dto.isRequired,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
