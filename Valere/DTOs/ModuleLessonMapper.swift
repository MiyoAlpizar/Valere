//
//  ModuleLessonMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ModuleLessonMapper {
    static func map(_ dto: ModuleLessonDTO) -> ModuleLesson {
        ModuleLesson(
            id: dto.id,
            moduleID: dto.moduleId,
            title: dto.title,
            content: dto.content,
            orderIndex: dto.orderIndex,
            lessonType: ModuleLesson.LessonType(rawValue: dto.lessonType) ?? .text,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
