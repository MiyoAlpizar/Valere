//
//  MissionDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct MissionDTO: Decodable, DTOMapper {
    let id: UUID
    let title: String
    let description: String
    let isCompleted: Bool
    let points: Int

    func toDomain() throws -> Mission {
        Mission(
            id: id,
            title: title,
            description: description,
            isCompleted: isCompleted,
            points: points
        )
    }
}
