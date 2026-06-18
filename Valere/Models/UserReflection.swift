//
//  UserReflection.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserReflection: Identifiable {
    let id: UUID
    let userID: UUID
    let moduleID: UUID
    let taskDay: Int
    let questionID: UUID
    let answer: String
    let createdAt: Date
}
