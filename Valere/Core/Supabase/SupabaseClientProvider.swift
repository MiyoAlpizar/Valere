//
//  SupabaseClientProvider.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseClientProvider {
    static let shared = SupabaseClientProvider()

    private let clientResult: Result<SupabaseAPIClient, Error>
    private let configResult: Result<SupabaseConfig, Error>

    init(bundle: Bundle = .main) {
        do {
            let config = try SupabaseConfig.load(from: bundle)
            let client = SupabaseAPIClient(configuration: config.networkConfiguration)
            self.configResult = .success(config)
            self.clientResult = .success(client)
        } catch {
            self.configResult = .failure(error)
            self.clientResult = .failure(error)
        }
    }

    func config() throws -> SupabaseConfig {
        try configResult.get()
    }

    func client() throws -> SupabaseAPIClient {
        try clientResult.get()
    }

    var configurationStatusDescription: String {
        switch configResult {
        case .success:
            return "Configuracion valida"
        case .failure(let error):
            return error.localizedDescription
        }
    }
}
