//
//  UserTaskProgressDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserTaskProgressDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let status: String
    let progressDate: String
    let feedback: String?
    let feedbackCharacterCount: Int
    let xpEarned: Int
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}

struct UserTaskProgressUpsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let status: String
    let progressDate: String
    let feedback: String?
    let feedbackCharacterCount: Int?
    let xpEarned: Int?
    let completedAt: Date?
}
