//
//  UserTaskProgress.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserTaskProgress: Identifiable {
    let id: UUID
    let userID: UUID
    let moduleID: UUID
    let taskID: UUID
    let status: UserProgressStatus
    let progressDate: Date
    let feedback: String?
    let feedbackCharacterCount: Int
    let xpEarned: Int
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}
