//
//  BadgesEndpoint.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum BadgesEndpoint {
    static func badges() -> Endpoint {
        Endpoint(
            path: "rest/v1/badges",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "order", value: "created_at.asc")
            ]
        )
    }

    static func userBadges(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/user_badges",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "user_id", value: "eq.\(userID.uuidString)"),
                URLQueryItem(name: "order", value: "unlocked_at.desc")
            ]
        )
    }

    static func unlockBadge() -> Endpoint {
        Endpoint(
            path: "rest/v1/user_badges",
            method: .post,
            queryItems: [
                URLQueryItem(name: "on_conflict", value: "user_id,badge_id")
            ],
            headers: [
                "Prefer": "resolution=ignore-duplicates,return=minimal"
            ]
        )
    }
}
