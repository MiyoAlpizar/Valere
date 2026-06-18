//
//  LevelDTO.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct LevelDTO: Decodable {
    let id: UUID
    let levelNumber: Int
    let title: String
    let minXp: Int
    let maxXp: Int?
    let createdAt: Date
    let updatedAt: Date
}
