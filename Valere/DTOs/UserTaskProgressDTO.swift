//
//  UserTaskProgressDTO.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct UserTaskProgressDTO: Decodable {
    let id: UUID
    let userId: UUID
    let taskId: UUID
    let status: String
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}

struct UserTaskProgressUpsertDTO: Encodable {
    let userId: UUID
    let taskId: UUID
    let status: String
    let completedAt: Date?
}
