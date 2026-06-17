//
//  TokenProvider.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol TokenProvider {
    var accessToken: String? { get }
}

struct EmptyTokenProvider: TokenProvider {
    var accessToken: String? { nil }
}
