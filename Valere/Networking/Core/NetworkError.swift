//
//  NetworkError.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum NetworkError: Error, Equatable {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case encodingFailed
    case unauthorized
    case forbidden
    case notFound
    case serverError
    case noInternet
    case httpStatus(code: Int, message: String)
    case unknown
    case custom(message: String)
}
