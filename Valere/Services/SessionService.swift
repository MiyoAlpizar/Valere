//
//  SessionService.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation
import Security

struct AuthSession: Codable {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date?
    let user: AuthUser

    var isActive: Bool {
        guard let expiresAt else { return true }
        return expiresAt > Date()
    }
}

final class SessionService {
    static let shared = SessionService()

    private let service = "com.valere.auth"
    private let account = "supabase.session"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    var currentSession: AuthSession? {
        guard let data = readSessionData() else { return nil }
        return try? decoder.decode(AuthSession.self, from: data)
    }

    var currentUser: AuthUser? {
        currentSession?.user
    }

    var accessToken: String? {
        currentSession?.accessToken
    }

    func save(_ session: AuthSession) {
        guard let data = try? encoder.encode(session) else { return }
        saveSessionData(data)
    }

    func clear() {
        SecItemDelete(baseQuery() as CFDictionary)
    }

    func hasActiveSession() -> Bool {
        currentSession?.isActive == true
    }

    private func saveSessionData(_ data: Data) {
        SecItemDelete(baseQuery() as CFDictionary)

        var query = baseQuery()
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        SecItemAdd(query as CFDictionary, nil)
    }

    private func readSessionData() -> Data? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}

final class SessionTokenProvider: TokenProvider {
    private let sessionService: SessionService

    init(sessionService: SessionService = .shared) {
        self.sessionService = sessionService
    }

    var accessToken: String? {
        sessionService.accessToken
    }
}
