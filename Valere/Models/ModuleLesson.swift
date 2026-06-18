//
//  ModuleLesson.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ModuleLesson: Identifiable {
    enum LessonType: String {
        case text
        case video
        case audio
        case exercise
    }

    let id: UUID
    let moduleID: UUID
    let title: String
    let content: String
    let orderIndex: Int
    let lessonType: LessonType
    let createdAt: Date
    let updatedAt: Date
}
