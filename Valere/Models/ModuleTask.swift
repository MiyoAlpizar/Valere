//
//  ModuleTask.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ModuleTask: Identifiable {
    let id: UUID
    let moduleID: UUID
    let day: Int
    let title: String
    let description: String
    let objective: String?
    let howToComplete: String?
    let examples: String?
    let xpReward: Int
    let orderIndex: Int
    let isRequired: Bool
    let minimumFeedbackCharacters: Int
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
}
