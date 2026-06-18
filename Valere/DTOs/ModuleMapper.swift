//
//  ModuleMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ModuleMapper {
    static func map(_ dto: ModuleDTO) -> ValereModule {
        ValereModule(
            id: dto.id,
            title: dto.title,
            subtitle: dto.subtitle,
            description: dto.description,
            videoURL: dto.videoUrl.flatMap(URL.init(string:)),
            orderIndex: dto.orderIndex,
            isActive: dto.isActive,
            requiredLevel: dto.requiredLevel,
            minimumDays: dto.minimumDays,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
