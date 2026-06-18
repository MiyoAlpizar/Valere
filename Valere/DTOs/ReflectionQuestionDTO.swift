//
//  ReflectionQuestionDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ReflectionQuestionDTO: Decodable {
    let id: UUID
    let moduleId: UUID
    let day: Int
    let question: String
    let orderIndex: Int
    let isRequired: Bool
    let createdAt: Date
    let updatedAt: Date
}
