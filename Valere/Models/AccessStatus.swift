//
//  AccessStatus.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

enum AccessStatus: String, Codable {
    case guest
    case trial
    case active
    case expired
    case cancelled
}
