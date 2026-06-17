//
//  ModuleDTO.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct ModuleDTO: Decodable, DTOMapper {
    let id: UUID
    let title: String
    let subtitle: String
    let progress: Double?
    let missions: [MissionDTO]?

    func toDomain() throws -> Module {
        Module(
            id: id,
            title: title,
            subtitle: subtitle,
            progress: progress ?? 0,
            missions: try (missions ?? []).map { try $0.toDomain() }
        )
    }
}
