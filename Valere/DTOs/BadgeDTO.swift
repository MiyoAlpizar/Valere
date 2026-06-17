//
//  BadgeDTO.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct BadgeDTO: Decodable, DTOMapper {
    let id: UUID
    let title: String
    let description: String
    let systemImageName: String
    let isUnlocked: Bool?

    func toDomain() throws -> Badge {
        Badge(
            id: id,
            title: title,
            description: description,
            systemImageName: systemImageName,
            isUnlocked: isUnlocked ?? false
        )
    }
}
