//
//  UserTaskReflectionAnswerDTO.swift
//  Valere
//
//  Created by Codex on 17/06/26.
//

import Foundation

struct UserTaskReflectionAnswerDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let questionId: UUID
    let answer: String
    let characterCount: Int
    let createdAt: Date
    let updatedAt: Date
}

struct UserTaskReflectionAnswerUpsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let questionId: UUID
    let answer: String
    let characterCount: Int
}
