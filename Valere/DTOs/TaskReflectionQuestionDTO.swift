//
//  TaskReflectionQuestionDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import Foundation

struct TaskReflectionQuestionDTO: Decodable {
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

    enum CodingKeys: String, CodingKey {
        case id
        case taskId
        case moduleId
        case day
        case question
        case type
        case responseType
        case placeholder
        case minimumCharacters
        case maximumCharacters
        case reflectionType
        case options
        case minValue
        case maxValue
        case icon
        case helperText
        case orderIndex
        case isRequired
        case isActive
        case isGlobal
        case createdAt
        case updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        taskId = try container.decodeIfPresent(UUID.self, forKey: .taskId)
        moduleId = try container.decodeIfPresent(UUID.self, forKey: .moduleId)
        day = try container.decodeIfPresent(Int.self, forKey: .day)
        question = try container.decode(String.self, forKey: .question)
        placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder)
        minimumCharacters = try container.decodeIfPresent(Int.self, forKey: .minimumCharacters) ?? 0
        maximumCharacters = try container.decodeIfPresent(Int.self, forKey: .maximumCharacters)
        reflectionType = try container.decodeIfPresent(ReflectionType.self, forKey: .reflectionType) ?? .custom

        let rawType = try container.decodeIfPresent(String.self, forKey: .type)
            ?? container.decodeIfPresent(String.self, forKey: .responseType)
        type = ReflectionResponseType(rawDatabaseValue: rawType)

        options = FlexibleStringOptions.decodeIfPresent(from: container, forKey: .options)
        minValue = container.decodeFlexibleDoubleIfPresent(forKey: .minValue)
        maxValue = container.decodeFlexibleDoubleIfPresent(forKey: .maxValue)
        icon = try container.decodeIfPresent(String.self, forKey: .icon)
        helperText = try container.decodeIfPresent(String.self, forKey: .helperText)
        orderIndex = try container.decodeIfPresent(Int.self, forKey: .orderIndex) ?? 0
        isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? true
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        isGlobal = try container.decodeIfPresent(Bool.self, forKey: .isGlobal) ?? false
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
    }
}

enum TaskReflectionQuestionMapper {
    static func map(_ dto: TaskReflectionQuestionDTO) -> TaskReflectionQuestion {
        TaskReflectionQuestion(
            id: dto.id,
            taskId: dto.taskId,
            moduleId: dto.moduleId,
            day: dto.day,
            question: dto.question,
            type: dto.type,
            placeholder: dto.placeholder,
            minimumCharacters: dto.minimumCharacters,
            maximumCharacters: dto.maximumCharacters,
            reflectionType: dto.reflectionType,
            options: dto.options,
            minValue: dto.minValue,
            maxValue: dto.maxValue,
            icon: dto.icon,
            helperText: dto.helperText,
            orderIndex: dto.orderIndex,
            isRequired: dto.isRequired,
            isActive: dto.isActive,
            isGlobal: dto.isGlobal,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}

private enum FlexibleStringOptions {
    static func decodeIfPresent(
        from container: KeyedDecodingContainer<TaskReflectionQuestionDTO.CodingKeys>,
        forKey key: TaskReflectionQuestionDTO.CodingKeys
    ) -> [String] {
        if let values = try? container.decodeIfPresent([String].self, forKey: key) {
            return values
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }

        guard let rawValue = (try? container.decodeIfPresent(String.self, forKey: key)) ?? nil else {
            return []
        }

        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        if let data = trimmed.data(using: .utf8),
           let jsonArray = try? JSONDecoder().decode([String].self, from: data) {
            return jsonArray
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }

        return trimmed
            .components(separatedBy: CharacterSet(charactersIn: ",;\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

private extension KeyedDecodingContainer where K == TaskReflectionQuestionDTO.CodingKeys {
    func decodeFlexibleDoubleIfPresent(forKey key: K) -> Double? {
        if let doubleValue = try? decodeIfPresent(Double.self, forKey: key) {
            return doubleValue
        }

        if let intValue = try? decodeIfPresent(Int.self, forKey: key) {
            return Double(intValue)
        }

        guard let stringValue = (try? decodeIfPresent(String.self, forKey: key)) ?? nil else {
            return nil
        }

        return Double(stringValue.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
