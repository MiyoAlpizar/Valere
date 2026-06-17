//
//  ModuleMapper.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

enum ModuleMapper {
    static func map(_ dto: ModuleDTO) -> ValereModule {
        ValereModule(
            id: dto.id,
            title: dto.title,
            subtitle: dto.subtitle,
            description: dto.description,
            orderIndex: dto.orderIndex,
            isActive: dto.isActive,
            requiredLevel: dto.requiredLevel,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
