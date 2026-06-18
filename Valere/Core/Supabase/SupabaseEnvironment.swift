//
//  SupabaseEnvironment.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum SupabaseEnvironment {
    case debug
    case release

    static var current: SupabaseEnvironment {
        #if DEBUG
        return .debug
        #else
        return .release
        #endif
    }

    var name: String {
        switch self {
        case .debug:
            return "Debug"
        case .release:
            return "Release"
        }
    }

    var xcconfigFileName: String {
        switch self {
        case .debug:
            return "Valere.Debug.xcconfig"
        case .release:
            return "Valere.Release.xcconfig"
        }
    }

    var diagnosticDescription: String {
        "\(name) - \(xcconfigFileName)"
    }
}
