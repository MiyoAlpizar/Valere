//
//  SupabaseHealthCheckService.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct SupabaseHealthCheckService {
    private let provider: SupabaseClientProvider

    init(provider: SupabaseClientProvider = .shared) {
        self.provider = provider
    }

    func verifyConnection() async throws {
        let config = try provider.config()

        guard config.url.scheme != nil, config.url.host != nil else {
            throw SupabaseConfigError.invalidURL
        }

        guard !config.anonKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SupabaseConfigError.missingAnonKey
        }

        _ = try provider.client()
    }
}
