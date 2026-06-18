//
//  ProgressMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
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
            moduleID: dto.moduleId,
            taskID: dto.taskId,
            status: UserProgressStatus(rawValue: dto.status) ?? .locked,
            progressDate: DateOnlyFormatter.date(from: dto.progressDate) ?? Date.distantPast,
            feedback: dto.feedback,
            feedbackCharacterCount: dto.feedbackCharacterCount,
            xpEarned: dto.xpEarned,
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
