//
//  ModuleTaskDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ModuleTaskDTO: Decodable {
    let id: UUID
    let moduleId: UUID
    let day: Int
    let title: String
    let description: String
    let objective: String?
    let howToComplete: String?
    let examples: String?
    let legacyInstructions: String?
    let xpReward: Int
    let orderIndex: Int
    let isRequired: Bool
    let minimumFeedbackCharacters: Int
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case moduleId
        case day
        case title
        case description
        case objective
        case howToComplete
        case examples
        case legacyInstructions = "instructions"
        case xpReward
        case orderIndex
        case isRequired
        case minimumFeedbackCharacters
        case isActive
        case createdAt
        case updatedAt
    }
}
