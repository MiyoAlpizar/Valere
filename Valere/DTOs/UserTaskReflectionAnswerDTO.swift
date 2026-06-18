//
//  UserTaskReflectionAnswerDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import Foundation

enum ReflectionAnswerValue: Codable, Equatable {
    case string(String)
    case number(Double)
    case boolean(Bool)
    case strings([String])

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .string(let value):
            try container.encode(value)
        case .number(let value):
            try container.encode(value)
        case .boolean(let value):
            try container.encode(value)
        case .strings(let value):
            try container.encode(value)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let value = try? container.decode(Bool.self) {
            self = .boolean(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode([String].self) {
            self = .strings(value)
        } else {
            self = .string((try? container.decode(String.self)) ?? "")
        }
    }

    var characterCount: Int {
        switch self {
        case .string(let value):
            return value.trimmingCharacters(in: .whitespacesAndNewlines).count
        case .number(let value):
            return String(value).count
        case .boolean:
            return 4
        case .strings(let value):
            return value.joined(separator: ", ").count
        }
    }
}

struct UserTaskReflectionAnswerDTO: Decodable {
    let id: UUID
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let questionId: UUID
    let answer: ReflectionAnswerValue
    let characterCount: Int
    let createdAt: Date
    let updatedAt: Date
}

struct UserTaskReflectionAnswerUpsertDTO: Encodable {
    let userId: UUID
    let moduleId: UUID
    let taskId: UUID
    let questionId: UUID
    let answer: ReflectionAnswerValue
    let characterCount: Int
}
