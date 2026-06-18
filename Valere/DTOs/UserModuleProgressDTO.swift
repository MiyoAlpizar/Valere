//
//  UserModuleProgressDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserModuleProgressDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID
    let status: String
    let startedAt: Date?
    let completedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}

struct UserModuleProgressUpsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID
    let status: String
    let startedAt: Date?
    let completedAt: Date?
}
