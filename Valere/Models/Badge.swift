//
//  Badge.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

struct Badge: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let systemImageName: String
    let isUnlocked: Bool
}
