//
//  AuthEndpoint.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Foundation

enum AuthEndpoint {
    static func profile(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/profiles",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "id", value: "eq.\(userID.uuidString)")
            ]
        )
    }

    static func createProfile() -> Endpoint {
        Endpoint(
            path: "rest/v1/profiles",
            method: .post,
            queryItems: [
                URLQueryItem(name: "on_conflict", value: "id")
            ],
            headers: [
                "Prefer": "resolution=merge-duplicates,return=representation"
            ]
        )
    }

    static func updateProfile(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/profiles",
            method: .patch,
            queryItems: [
                URLQueryItem(name: "id", value: "eq.\(userID.uuidString)")
            ],
            headers: [
                "Prefer": "return=representation"
            ]
        )
    }
}
