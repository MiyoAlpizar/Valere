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
