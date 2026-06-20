//
//  AuthUser.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

struct AuthUser: Identifiable, Codable {
    let id: UUID
    let email: String
}
