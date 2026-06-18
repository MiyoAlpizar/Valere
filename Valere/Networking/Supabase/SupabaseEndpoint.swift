//
//  SupabaseEndpoint.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum SupabaseEndpoint {
    static func modules() -> Endpoint {
        ModulesEndpoint.activeModules()
    }

    static func badges() -> Endpoint {
        BadgesEndpoint.badges()
    }
}
