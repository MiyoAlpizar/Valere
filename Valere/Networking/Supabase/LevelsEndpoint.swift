//
//  LevelsEndpoint.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum LevelsEndpoint {
    static func levels() -> Endpoint {
        Endpoint(
            path: "rest/v1/levels",
            method: .get,
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "order", value: "level_number.asc")
            ]
        )
    }
}
