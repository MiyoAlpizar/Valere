//
//  ProgressEndpoint.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

enum ProgressEndpoint {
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

    static func updateProfile(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/profiles",
            method: .patch,
            queryItems: [
                URLQueryItem(name: "id", value: "eq.\(userID.uuidString)")
            ],
            headers: [
                "Prefer": "return=minimal"
            ]
        )
    }

    static func userModuleProgress(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/user_module_progress",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "user_id", value: "eq.\(userID.uuidString)")
            ]
        )
    }

    static func upsertModuleProgress() -> Endpoint {
        Endpoint(
            path: "rest/v1/user_module_progress",
            method: .post,
            queryItems: [
                URLQueryItem(name: "on_conflict", value: "user_id,module_id")
            ],
            headers: [
                "Prefer": "resolution=merge-duplicates,return=minimal"
            ]
        )
    }

    static func userTaskProgress(userID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/user_task_progress",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "user_id", value: "eq.\(userID.uuidString)")
            ]
        )
    }

    static func upsertTaskProgress() -> Endpoint {
        Endpoint(
            path: "rest/v1/user_task_progress",
            method: .post,
            queryItems: [
                URLQueryItem(name: "on_conflict", value: "user_id,task_id")
            ],
            headers: [
                "Prefer": "resolution=merge-duplicates,return=minimal"
            ]
        )
    }

    static func saveReflection() -> Endpoint {
        Endpoint(
            path: "rest/v1/user_reflections",
            method: .post,
            queryItems: [
                URLQueryItem(name: "on_conflict", value: "user_id,question_id")
            ],
            headers: [
                "Prefer": "resolution=merge-duplicates,return=minimal"
            ]
        )
    }
}
