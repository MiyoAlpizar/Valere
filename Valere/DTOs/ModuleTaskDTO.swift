//
//  ModuleTaskDTO.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct ModuleTaskDTO: Decodable {
    let id: UUID
    let moduleId: UUID
    let day: Int
    let title: String
    let description: String
    let xpReward: Int
    let orderIndex: Int
    let isRequired: Bool
    let createdAt: Date
    let updatedAt: Date
}
