//
//  ModuleLessonDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ModuleLessonDTO: Decodable {
    let id: UUID
    let moduleId: UUID
    let title: String
    let content: String
    let orderIndex: Int
    let lessonType: String
    let createdAt: Date
    let updatedAt: Date
}
