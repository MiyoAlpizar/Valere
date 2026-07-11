//
//  RepositoryError.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum RepositoryError: Error, Equatable {
    case unauthorized
    case forbidden
    case notFound
    case noInternet
    case decodingFailed
    case encodingFailed
    case serverError
    case validation(String)
    case authenticationRequired
    case premiumAccessRequired
    case subscriptionStatusLoading
    case subscriptionStatusUnavailable
    case custom(String)
    case unknown

    static func map(_ error: Error) -> RepositoryError {
        if let repositoryError = error as? RepositoryError {
            return repositoryError
        }

        guard let networkError = error as? NetworkError else {
            return .unknown
        }

        switch networkError {
        case .unauthorized:
            return .unauthorized
        case .forbidden:
            return .forbidden
        case .notFound:
            return .notFound
        case .noInternet:
            return .noInternet
        case .decodingFailed:
            return .decodingFailed
        case .encodingFailed:
            return .encodingFailed
        case .serverError:
            return .serverError
        case .httpStatus(let code, let message):
            return .custom("HTTP \(code): \(message)")
        case .custom(let message):
            return .custom(message)
        case .invalidURL, .invalidResponse, .unknown:
            return .unknown
        }
    }
}

extension RepositoryError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .authenticationRequired:
            return "Inicia sesión para completar esta misión."
        case .premiumAccessRequired:
            return "Esta misión requiere una suscripción activa."
        case .subscriptionStatusLoading:
            return "El estado de tu suscripción todavía se está cargando. Intenta de nuevo en un momento."
        case .subscriptionStatusUnavailable:
            return "No fue posible verificar tu suscripción. Intenta de nuevo."
        case .validation(let message), .custom(let message):
            return message
        case .unauthorized:
            return "Tu sesión ya no es válida. Inicia sesión nuevamente."
        case .forbidden:
            return "No tienes permiso para realizar esta acción."
        case .notFound:
            return "No se encontró la información solicitada."
        case .noInternet:
            return "No hay conexión a internet."
        case .decodingFailed, .encodingFailed, .serverError, .unknown:
            return "No se pudo completar la operación. Intenta de nuevo."
        }
    }
}
