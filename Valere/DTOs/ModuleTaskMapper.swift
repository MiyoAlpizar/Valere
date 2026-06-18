//
//  ModuleTaskMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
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
            objective: dto.objective,
            howToComplete: dto.howToComplete ?? dto.legacyInstructions,
            examples: dto.examples,
            xpReward: dto.xpReward,
            orderIndex: dto.orderIndex,
            isRequired: dto.isRequired,
            minimumFeedbackCharacters: dto.minimumFeedbackCharacters,
            isActive: dto.isActive,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
