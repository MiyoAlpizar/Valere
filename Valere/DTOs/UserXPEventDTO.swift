//
//  UserXPEventDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import Foundation

struct UserXPEventDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID?
    let taskId: UUID?
    let badgeId: UUID?
    let xp: Int
    let reason: String
    let createdAt: Date
}

struct UserXPEventInsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID?
    let taskId: UUID?
    let badgeId: UUID?
    let xp: Int
    let reason: String
}
