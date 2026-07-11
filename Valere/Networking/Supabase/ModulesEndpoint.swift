//
//  ModulesEndpoint.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum ModulesEndpoint {
    static func activeModules() -> Endpoint {
        Endpoint(
            path: "rest/v1/modules",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "is_active", value: "eq.true"),
                URLQueryItem(name: "order", value: "order_index.asc")
            ]
        )
    }

    static func module(id: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/modules",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "id", value: "eq.\(id.uuidString)")
            ]
        )
    }

    static func lessons(moduleID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/module_lessons",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "module_id", value: "eq.\(moduleID.uuidString)"),
                URLQueryItem(name: "order", value: "order_index.asc")
            ]
        )
    }

    static func tasks(moduleID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/module_tasks",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "module_id", value: "eq.\(moduleID.uuidString)"),
                URLQueryItem(name: "order", value: "day.asc,order_index.asc")
            ]
        )
    }

    static func task(id: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/module_tasks",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "id", value: "eq.\(id.uuidString)")
            ]
        )
    }

    static func unlockRule(moduleID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/module_unlock_rules",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "module_id", value: "eq.\(moduleID.uuidString)"),
                URLQueryItem(name: "limit", value: "1")
            ]
        )
    }

    static func reflectionQuestions(moduleID: UUID, day: Int) -> Endpoint {
        Endpoint(
            path: "rest/v1/reflection_questions",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "module_id", value: "eq.\(moduleID.uuidString)"),
                URLQueryItem(name: "day", value: "eq.\(day)"),
                URLQueryItem(name: "order", value: "order_index.asc")
            ]
        )
    }

    static func reflectionQuestions(moduleID: UUID) -> Endpoint {
        Endpoint(
            path: "rest/v1/reflection_questions",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "module_id", value: "eq.\(moduleID.uuidString)"),
                URLQueryItem(name: "order", value: "day.asc,order_index.asc")
            ]
        )
    }
}
