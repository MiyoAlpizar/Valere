//
//  UserReflectionDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserReflectionDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID
    let taskDay: Int
    let questionId: UUID
    let answer: String
    let createdAt: Date
}

struct UserReflectionInsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID
    let taskDay: Int
    let questionId: UUID
    let answer: String
}
