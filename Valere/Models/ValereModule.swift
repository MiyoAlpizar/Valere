//
//  ValereModule.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ValereModule: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String?
    let description: String?
    let videoURL: URL?
    let orderIndex: Int
    let isActive: Bool
    let requiredLevel: Int
    let minimumDays: Int
    let createdAt: Date
    let updatedAt: Date
}
