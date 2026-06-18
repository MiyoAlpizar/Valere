//
//  ModuleUnlockRuleDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import Foundation

struct ModuleUnlockRuleDTO: Decodable {
    let id: UUID
    let moduleId: UUID
    let requiredPreviousModuleId: UUID?
    let requiresSubscription: Bool
    let requiredMinimumDays: Int
    let requiredTasksCompleted: Int
    let requiredReflectionsCompleted: Int
    let requiredLevel: Int
    let createdAt: Date
    let updatedAt: Date
}
