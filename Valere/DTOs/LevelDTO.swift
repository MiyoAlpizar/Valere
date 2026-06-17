//
//  LevelDTO.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct LevelDTO: Decodable, DTOMapper {
    let value: String

    func toDomain() throws -> Level {
        switch value.lowercased() {
        case "initiate", "iniciado":
            return .initiate
        case "disciplined", "disciplinado":
            return .disciplined
        case "resilient", "resiliente":
            return .resilient
        case "master", "maestro":
            return .master
        default:
            throw NetworkError.custom(message: "Unknown level: \(value)")
        }
    }
}
