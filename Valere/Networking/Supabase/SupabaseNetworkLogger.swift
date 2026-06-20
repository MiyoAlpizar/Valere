//
//  SupabaseNetworkLogger.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

enum SupabaseNetworkLogger {
    #if DEBUG
    static var isEnabled = true
    #else
    static var isEnabled = false
    #endif

    static func logRequest(_ request: URLRequest) {
        guard isEnabled else { return }

        print(
            """

            ---- Supabase Request ----
            \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "nil")
            Headers: \(redactedHeaders(request.allHTTPHeaderFields ?? [:]))
            Body: \(redactedBodyDescription(request.httpBody))
            --------------------------
            """
        )
    }

    static func logResponse(_ response: HTTPURLResponse, data: Data) {
        guard isEnabled else { return }

        print(
            """

            ---- Supabase Response ----
            Status: \(response.statusCode)
            URL: \(response.url?.absoluteString ?? "nil")
            Headers: \(redactedHeaders(response.allHeaderFields.reduce(into: [String: String]()) { result, header in
                result[String(describing: header.key)] = String(describing: header.value)
            }))
            Body: \(redactedBodyDescription(data))
            ---------------------------
            """
        )
    }

    static func logNetworkError(_ request: URLRequest, error: Error) {
        guard isEnabled else { return }

        print(
            """

            ---- Supabase Network Error ----
            \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "nil")
            Error: \(error.localizedDescription)
            --------------------------------
            """
        )
    }

    private static func redactedHeaders(_ headers: [String: String]) -> [String: String] {
        headers.reduce(into: [String: String]()) { result, header in
            result[header.key] = header.key.isSensitiveHeaderName ? "**********" : header.value
        }
    }

    private static func redactedBodyDescription(_ data: Data?) -> String {
        guard let data, !data.isEmpty else { return "nil" }

        if let redactedJSON = redactedJSONObject(from: data),
           let redactedData = try? JSONSerialization.data(withJSONObject: redactedJSON, options: [.prettyPrinted, .sortedKeys]),
           let string = String(data: redactedData, encoding: .utf8) {
            return string
        }

        return String(data: data, encoding: .utf8) ?? "<\(data.count) bytes>"
    }

    private static func redactedJSONObject(from data: Data) -> Any? {
        guard let object = try? JSONSerialization.jsonObject(with: data) else { return nil }
        return redact(object)
    }

    private static func redact(_ object: Any) -> Any {
        if let dictionary = object as? [String: Any] {
            return dictionary.reduce(into: [String: Any]()) { result, entry in
                result[entry.key] = entry.key.isSensitiveJSONKey ? "**********" : redact(entry.value)
            }
        }

        if let array = object as? [Any] {
            return array.map(redact)
        }

        return object
    }
}

private extension String {
    var isSensitiveHeaderName: Bool {
        let normalizedName = lowercased()
        return normalizedName == "apikey"
            || normalizedName == "authorization"
            || normalizedName == "cookie"
            || normalizedName == "set-cookie"
    }

    var isSensitiveJSONKey: Bool {
        let normalizedKey = lowercased()
        return normalizedKey == "password"
            || normalizedKey == "access_token"
            || normalizedKey == "refresh_token"
            || normalizedKey == "token"
            || normalizedKey == "id_token"
            || normalizedKey == "provider_token"
            || normalizedKey == "provider_refresh_token"
    }
}
