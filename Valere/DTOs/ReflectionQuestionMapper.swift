//
//  ReflectionQuestionMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ReflectionQuestionMapper {
    static func map(_ dto: ReflectionQuestionDTO) -> ReflectionQuestion {
        ReflectionQuestion(
            id: dto.id,
            moduleID: dto.moduleId,
            day: dto.day,
            question: dto.question,
            orderIndex: dto.orderIndex,
            isRequired: dto.isRequired,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
