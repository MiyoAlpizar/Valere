//
//  SupabaseConfig.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum SupabaseConfigError: Error, LocalizedError, Equatable {
    case missingURL
    case invalidURL
    case missingAnonKey

    var errorDescription: String? {
        switch self {
        case .missingURL:
            return "SUPABASE_URL is missing. Add it to the active Valere xcconfig file."
        case .invalidURL:
            return "SUPABASE_URL is not a valid URL."
        case .missingAnonKey:
            return "SUPABASE_ANON_KEY is missing. Add it to the active Valere xcconfig file."
        }
    }
}

struct SupabaseConfig {
    let url: URL
    let anonKey: String

    static func load(from bundle: Bundle = .main) throws -> SupabaseConfig {
        let urlValue = bundle.cleanedInfoValue(forKey: "SUPABASE_URL")
        let anonKeyValue = bundle.cleanedInfoValue(forKey: "SUPABASE_ANON_KEY")

        guard let urlValue else {
            throw SupabaseConfigError.missingURL
        }

        guard let url = URL(string: urlValue), url.scheme != nil, url.host != nil else {
            throw SupabaseConfigError.invalidURL
        }

        guard let anonKeyValue else {
            throw SupabaseConfigError.missingAnonKey
        }

        return SupabaseConfig(url: url, anonKey: anonKeyValue)
    }

    var networkConfiguration: SupabaseConfiguration {
        SupabaseConfiguration(baseURL: url, apiKey: anonKey)
    }
}

private extension Bundle {
    func cleanedInfoValue(forKey key: String) -> String? {
        guard let value = object(forInfoDictionaryKey: key) as? String else {
            return nil
        }

        var trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedValue.count >= 2,
           trimmedValue.first == "\"",
           trimmedValue.last == "\"" {
            trimmedValue.removeFirst()
            trimmedValue.removeLast()
        }

        // If xcconfig substitution did not happen, Info.plist may still contain "$(KEY)".
        guard !trimmedValue.isEmpty, !trimmedValue.hasPrefix("$(") else {
            return nil
        }

        return trimmedValue
    }
}
