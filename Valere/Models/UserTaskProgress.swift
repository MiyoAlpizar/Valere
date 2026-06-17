//
//  UserTaskProgress.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct UserTaskProgress: Identifiable {
    let id: UUID
    let userID: UUID
    let taskID: UUID
    let status: UserProgressStatus
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}
