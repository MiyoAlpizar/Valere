//
//  SupabaseEndpoint.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

enum SupabaseEndpoint {
    static func modules() -> Endpoint {
        Endpoint(
            path: "rest/v1/modules",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*,missions(*)")
            ],
            headers: [
                "Prefer": "return=representation"
            ],
            requiresAuth: true
        )
    }

    static func badges() -> Endpoint {
        Endpoint(
            path: "rest/v1/badges",
            method: .get,
            headers: [
                "Prefer": "return=representation"
            ],
            requiresAuth: true
        )
    }
}
