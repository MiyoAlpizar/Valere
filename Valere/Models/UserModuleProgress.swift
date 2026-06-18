//
//  UserModuleProgress.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserModuleProgress: Identifiable {
    let id: UUID
    let userID: UUID
    let moduleID: UUID
    let status: UserProgressStatus
    let startedAt: Date?
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}
