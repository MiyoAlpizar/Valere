//
//  SupabaseAPIClient.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

final class SupabaseAPIClient: APIClientProtocol {
    private let configuration: SupabaseConfiguration
    private let tokenProvider: TokenProvider
    private let encryptionService: EncryptionService
    private let session: URLSessionProtocol
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        configuration: SupabaseConfiguration,
        tokenProvider: TokenProvider = EmptyTokenProvider(),
        encryptionService: EncryptionService = NoOpEncryptionService(),
        session: URLSessionProtocol = URLSession.shared,
        encoder: JSONEncoder = JSONCoding.encoder,
        decoder: JSONDecoder = JSONCoding.decoder
    ) {
        self.configuration = configuration
        self.tokenProvider = tokenProvider
        self.encryptionService = encryptionService
        self.session = session
        self.encoder = encoder
        self.decoder = decoder
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try makeURLRequest(endpoint: endpoint, body: Optional<Data>.none)
        let data = try await perform(request)
        return try decode(data)
    }

    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T {
        let bodyData = try encode(body)
        let request = try makeURLRequest(endpoint: endpoint, body: bodyData)
        let data = try await perform(request)
        return try decode(data)
    }

    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws {
        let bodyData = try encode(body)
        let request = try makeURLRequest(endpoint: endpoint, body: bodyData)
        _ = try await perform(request)
    }

    private func makeURLRequest(endpoint: Endpoint, body: Data?) throws -> URLRequest {
        guard var components = URLComponents(url: configuration.baseURL, resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL
        }

        let basePath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointPath = endpoint.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.path = "/" + [basePath, endpointPath]
            .filter { !$0.isEmpty }
            .joined(separator: "/")

        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems
        }

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(configuration.apiKey, forHTTPHeaderField: "apikey")

        if endpoint.requiresAuth {
            if let accessToken = tokenProvider.accessToken {
                request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            } else if configuration.apiKey.isJWT {
                request.setValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
            }
        }

        endpoint.headers.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        if let body {
            request.httpBody = try mapEncryptionError {
                try encryptionService.encrypt(body)
            }
        }

        logRequestForDebug(request)

        return request
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            try validate(httpResponse, data: data)

            return try mapEncryptionError {
                try encryptionService.decrypt(data)
            }
        } catch let error as NetworkError {
            throw error
        } catch let error as URLError {
            throw mapURLError(error)
        } catch {
            throw NetworkError.unknown
        }
    }

    private func validate(_ response: HTTPURLResponse, data: Data) throws {
        switch response.statusCode {
        case 200...299:
            return
        case 401:
            throw NetworkError.httpStatus(code: 401, message: responseMessage(from: data))
        case 403:
            throw NetworkError.httpStatus(code: 403, message: responseMessage(from: data))
        case 404:
            throw NetworkError.notFound
        case 500...599:
            throw NetworkError.httpStatus(code: response.statusCode, message: responseMessage(from: data))
        default:
            throw NetworkError.httpStatus(code: response.statusCode, message: responseMessage(from: data))
        }
    }

    private func responseMessage(from data: Data) -> String {
        guard let message = String(data: data, encoding: .utf8),
              !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "No response body."
        }

        return message
    }

    private func encode<Body: Encodable>(_ body: Body) throws -> Data {
        do {
            return try encoder.encode(body)
        } catch {
            throw NetworkError.encodingFailed
        }
    }

    private func decode<T: Decodable>(_ data: Data) throws -> T {
        guard !data.isEmpty else {
            if EmptyResponse.self == T.self, let emptyResponse = EmptyResponse() as? T {
                return emptyResponse
            }
            throw NetworkError.decodingFailed
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }

    private func mapURLError(_ error: URLError) -> NetworkError {
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
            return .noInternet
        default:
            return .unknown
        }
    }

    private func mapEncryptionError<T>(_ block: () throws -> T) throws -> T {
        do {
            return try block()
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.custom(message: error.localizedDescription)
        }
    }

    private func logRequestForDebug(_ request: URLRequest) {
        #if DEBUG
        let redactedHeaders = request.allHTTPHeaderFields?.reduce(into: [String: String]()) { result, header in
            result[header.key] = header.key.isSensitiveHeaderName ? "**********" : header.value
        } ?? [:]

        let bodyDescription: String
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            bodyDescription = bodyString
        } else {
            bodyDescription = "nil"
        }

        print(
            """
            Supabase request:
            method: \(request.httpMethod ?? "UNKNOWN")
            url: \(request.url?.absoluteString ?? "nil")
            headers: \(redactedHeaders)
            body: \(bodyDescription)
            """
        )
        #endif
    }
}

struct EmptyResponse: Decodable {}

private extension String {
    var isJWT: Bool {
        split(separator: ".").count == 3
    }

    var isSensitiveHeaderValue: Bool {
        hasPrefix("Bearer ") || split(separator: ".").count == 3 || hasPrefix("sb_publishable_")
    }

    var isSensitiveHeaderName: Bool {
        let normalizedName = lowercased()
        return normalizedName == "apikey" || normalizedName == "authorization"
    }
}
