//
//  LevelDefinition.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct LevelDefinition: Identifiable {
    let id: UUID
    let levelNumber: Int
    let title: String
    let minXP: Int
    let maxXP: Int?
    let createdAt: Date
    let updatedAt: Date
}
