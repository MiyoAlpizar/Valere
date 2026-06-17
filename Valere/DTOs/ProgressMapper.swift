//
//  ProgressMapper.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

enum ProgressMapper {
    static func map(_ dto: UserModuleProgressDTO) -> UserModuleProgress {
        UserModuleProgress(
            id: dto.id,
            userID: dto.userId,
            moduleID: dto.moduleId,
            status: UserProgressStatus(rawValue: dto.status) ?? .locked,
            startedAt: dto.startedAt,
            completedAt: dto.completedAt,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }

    static func map(_ dto: UserTaskProgressDTO) -> UserTaskProgress {
        UserTaskProgress(
            id: dto.id,
            userID: dto.userId,
            taskID: dto.taskId,
            status: UserProgressStatus(rawValue: dto.status) ?? .locked,
            completedAt: dto.completedAt,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }

    static func map(_ dto: UserReflectionDTO) -> UserReflection {
        UserReflection(
            id: dto.id,
            userID: dto.userId,
            moduleID: dto.moduleId,
            taskDay: dto.taskDay,
            questionID: dto.questionId,
            answer: dto.answer,
            createdAt: dto.createdAt
        )
    }
}
