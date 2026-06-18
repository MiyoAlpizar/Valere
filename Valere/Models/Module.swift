//
//  Module.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct Module: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let progress: Double
    let missions: [Mission]
}
