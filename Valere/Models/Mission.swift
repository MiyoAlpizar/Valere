//
//  Mission.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct Mission: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let isCompleted: Bool
    let points: Int
}
