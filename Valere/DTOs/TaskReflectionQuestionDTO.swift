//
//  TaskReflectionQuestionDTO.swift
//  Valere
//
//  Created by Codex on 17/06/26.
//

import Foundation

struct TaskReflectionQuestionDTO: Decodable {
    let id: UUID
    let taskId: UUID
    let question: String
    let placeholder: String?
    let minimumCharacters: Int
    let maximumCharacters: Int?
    let reflectionType: String
    let orderIndex: Int
    let isRequired: Bool
    let createdAt: Date
    let updatedAt: Date
}
