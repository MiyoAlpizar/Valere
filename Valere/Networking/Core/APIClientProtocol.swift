//
//  APIClientProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    func request<T: Decodable, Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws -> T
    func requestNoResponse<Body: Encodable>(_ endpoint: Endpoint, body: Body) async throws
}
