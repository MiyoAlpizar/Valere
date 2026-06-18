//
//  TaskReflectionQuestion.swift
//  Valere
//
//  Created by Miyo Alpízar on 18/06/26.
//

import Foundation

enum ReflectionType: String, Codable {
    case feelingBefore = "feeling_before"
    case feelingAfter = "feeling_after"
    case learning
    case fear
    case gratitude
    case custom

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = ReflectionType(rawValue: rawValue) ?? .custom
    }
}

enum ReflectionResponseType: String, Codable {
    case number
    case text
    case textarea
    case boolean
    case singleChoice = "single_choice"
    case multipleChoice = "multiple_choice"

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = ReflectionResponseType.normalized(rawValue)
    }

    init(rawDatabaseValue: String?) {
        self = ReflectionResponseType.normalized(rawDatabaseValue ?? "")
    }

    private static func normalized(_ rawValue: String) -> ReflectionResponseType {
        switch rawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "number":
            return .number
        case "text":
            return .text
        case "textarea", "multiline", "long_text":
            return .textarea
        case "boolean", "bool":
            return .boolean
        case "single_choice", "singlechoice", "choice", "select", "rating":
            return .singleChoice
        case "multiple_choice", "multiplechoice", "multi_choice", "checkboxes":
            return .multipleChoice
        default:
            return .textarea
        }
    }
}

struct TaskReflectionQuestion: Identifiable {
    let id: UUID
    let taskId: UUID?
    let moduleId: UUID?
    let day: Int?
    let question: String
    let type: ReflectionResponseType
    let placeholder: String?
    let minimumCharacters: Int
    let maximumCharacters: Int?
    let reflectionType: ReflectionType
    let options: [String]
    let minValue: Double?
    let maxValue: Double?
    let icon: String?
    let helperText: String?
    let orderIndex: Int
    let isRequired: Bool
    let isActive: Bool
    let isGlobal: Bool
    let createdAt: Date
    let updatedAt: Date
}
