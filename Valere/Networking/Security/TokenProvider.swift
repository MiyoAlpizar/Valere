//
//  TokenProvider.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol TokenProvider {
    var accessToken: String? { get }
}

struct EmptyTokenProvider: TokenProvider {
    var accessToken: String? { nil }
}
