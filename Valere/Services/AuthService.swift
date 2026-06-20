//
//  AuthService.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

enum AuthServiceError: LocalizedError {
    case missingConfiguration
    case missingUser
    case invalidCredentials
    case userAlreadyRegistered
    case emailRateLimit
    case network
    case server(String)

    var errorDescription: String? {
        switch self {
        case .missingConfiguration:
            return "No se pudo cargar la configuracion de Supabase."
        case .missingUser:
            return "No se pudo obtener el usuario autenticado."
        case .invalidCredentials:
            return "El email o password son incorrectos."
        case .userAlreadyRegistered:
            return "Este email ya esta registrado."
        case .emailRateLimit:
            return "Supabase limito temporalmente el envio de emails. Espera unos minutos e intenta de nuevo."
        case .network:
            return "No se pudo conectar. Revisa tu conexion e intenta de nuevo."
        case .server(let message):
            return message
        }
    }
}

final class AuthService {
    private let configProvider: SupabaseClientProvider
    private let sessionService: SessionService
    private let urlSession: URLSessionProtocol
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(
        configProvider: SupabaseClientProvider = .shared,
        sessionService: SessionService = .shared,
        urlSession: URLSessionProtocol = URLSession.shared
    ) {
        self.configProvider = configProvider
        self.sessionService = sessionService
        self.urlSession = urlSession
        encoder.keyEncodingStrategy = .convertToSnakeCase
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
    }

    func signUp(email: String, password: String, displayName: String? = nil) async throws -> AuthUser {
        let response: AuthResponse = try await request(
            path: "auth/v1/signup",
            method: "POST",
            body: AuthCredentialsRequest(
                email: email,
                password: password,
                data: displayName.map { AuthUserMetadata(displayName: $0) }
            )
        )

        let user = try authUser(from: response)
        saveSessionIfAvailable(response: response, user: user)
        return user
    }

    func signIn(email: String, password: String) async throws -> AuthUser {
        let response: AuthResponse = try await request(
            path: "auth/v1/token",
            method: "POST",
            queryItems: [URLQueryItem(name: "grant_type", value: "password")],
            body: AuthCredentialsRequest(email: email, password: password, data: nil)
        )

        let user = try authUser(from: response)
        saveSessionIfAvailable(response: response, user: user)
        return user
    }

    func signOut() async throws {
        if let accessToken = sessionService.accessToken {
            let emptyBody = EmptyBody()
            try? await requestWithoutResponse(
                path: "auth/v1/logout",
                method: "POST",
                accessToken: accessToken,
                body: emptyBody
            )
        }

        sessionService.clear()
    }

    func getCurrentUser() async -> AuthUser? {
        if sessionService.hasActiveSession() {
            return sessionService.currentUser
        }

        return await refreshCurrentSession()
    }

    func getCurrentSession() async -> Bool {
        await getCurrentUser() != nil
    }

    private func authUser(from response: AuthResponse) throws -> AuthUser {
        guard let id = UUID(uuidString: response.user.id),
              let email = response.user.email ?? response.user.userMetadata?.email else {
            throw AuthServiceError.missingUser
        }

        return AuthUser(id: id, email: email)
    }

    private func saveSessionIfAvailable(response: AuthResponse, user: AuthUser) {
        guard let accessToken = response.accessToken else { return }

        let expiresAt: Date?
        if let expiresIn = response.expiresIn {
            expiresAt = Date().addingTimeInterval(TimeInterval(expiresIn))
        } else {
            expiresAt = nil
        }

        sessionService.save(
            AuthSession(
                accessToken: accessToken,
                refreshToken: response.refreshToken,
                expiresAt: expiresAt,
                user: user
            )
        )
    }

    private func refreshCurrentSession() async -> AuthUser? {
        guard let currentSession = sessionService.currentSession,
              let refreshToken = currentSession.refreshToken,
              !refreshToken.isEmpty else {
            return nil
        }

        do {
            let response: AuthResponse = try await request(
                path: "auth/v1/token",
                method: "POST",
                queryItems: [URLQueryItem(name: "grant_type", value: "refresh_token")],
                body: RefreshTokenRequest(refreshToken: refreshToken)
            )

            let user = try authUser(from: response)
            saveSessionIfAvailable(response: response, user: user)
            return user
        } catch {
            sessionService.clear()
            return nil
        }
    }

    private func request<Response: Decodable, Body: Encodable>(
        path: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        body: Body
    ) async throws -> Response {
        let request = try makeRequest(path: path, method: method, queryItems: queryItems, accessToken: nil, body: body)
        let data = try await perform(request)

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw AuthServiceError.server("No se pudo leer la respuesta de Supabase.")
        }
    }

    private func requestWithoutResponse<Body: Encodable>(
        path: String,
        method: String,
        accessToken: String,
        body: Body
    ) async throws {
        let request = try makeRequest(path: path, method: method, accessToken: accessToken, body: body)
        _ = try await perform(request)
    }

    private func makeRequest<Body: Encodable>(
        path: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        accessToken: String?,
        body: Body
    ) throws -> URLRequest {
        let config = try configProvider.config()
        guard var components = URLComponents(url: config.url, resolvingAgainstBaseURL: false) else {
            throw AuthServiceError.missingConfiguration
        }

        components.path = "/" + path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw AuthServiceError.missingConfiguration
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.anonKey, forHTTPHeaderField: "apikey")

        if let accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }

        request.httpBody = try encoder.encode(body)
        SupabaseNetworkLogger.logRequest(request)
        return request
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        do {
            let (data, response) = try await urlSession.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AuthServiceError.network
            }

            SupabaseNetworkLogger.logResponse(httpResponse, data: data)
            guard (200...299).contains(httpResponse.statusCode) else {
                throw mapError(statusCode: httpResponse.statusCode, data: data)
            }

            return data
        } catch let error as AuthServiceError {
            throw error
        } catch let error as URLError {
            SupabaseNetworkLogger.logNetworkError(request, error: error)
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
                throw AuthServiceError.network
            default:
                throw AuthServiceError.server(error.localizedDescription)
            }
        } catch {
            SupabaseNetworkLogger.logNetworkError(request, error: error)
            throw AuthServiceError.server(error.localizedDescription)
        }
    }

    private func mapError(statusCode: Int, data: Data) -> AuthServiceError {
        let message = (try? decoder.decode(AuthErrorResponse.self, from: data).resolvedMessage)
            ?? String(data: data, encoding: .utf8)
            ?? "Error de Supabase."

        let normalizedMessage = message.lowercased()
        let errorCode = (try? decoder.decode(AuthErrorResponse.self, from: data).errorCode)?.lowercased()

        if statusCode == 429,
           errorCode == "over_email_send_rate_limit" || normalizedMessage.contains("email rate limit") {
            return .emailRateLimit
        }

        if statusCode == 400 || statusCode == 401 {
            if normalizedMessage.contains("invalid login") || normalizedMessage.contains("invalid credentials") {
                return .invalidCredentials
            }

            if normalizedMessage.contains("already registered") || normalizedMessage.contains("already exists") {
                return .userAlreadyRegistered
            }
        }

        return .server(message)
    }
}

private struct AuthCredentialsRequest: Encodable {
    let email: String
    let password: String
    let data: AuthUserMetadata?
}

private struct RefreshTokenRequest: Encodable {
    let refreshToken: String
}

private struct AuthUserMetadata: Encodable {
    let displayName: String
}

private struct EmptyBody: Encodable {}

private struct AuthResponse: Decodable {
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let user: SupabaseAuthUser

    enum CodingKeys: String, CodingKey {
        case accessToken
        case refreshToken
        case expiresIn
        case user
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        accessToken = try container.decodeIfPresent(String.self, forKey: .accessToken)
        refreshToken = try container.decodeIfPresent(String.self, forKey: .refreshToken)
        expiresIn = try container.decodeIfPresent(Int.self, forKey: .expiresIn)

        if let wrappedUser = try container.decodeIfPresent(SupabaseAuthUser.self, forKey: .user) {
            user = wrappedUser
        } else {
            user = try SupabaseAuthUser(from: decoder)
        }
    }
}

private struct SupabaseAuthUser: Decodable {
    let id: String
    let email: String?
    let userMetadata: UserMetadata?
}

private struct UserMetadata: Decodable {
    let email: String?
}

private struct AuthErrorResponse: Decodable {
    let message: String?
    let errorDescription: String?
    let errorCode: String?
    let msg: String?

    enum CodingKeys: String, CodingKey {
        case message
        case errorDescription
        case errorCode
        case msg
    }

    var resolvedMessage: String? {
        message ?? msg ?? errorDescription
    }
}
