//
//  URLSessionProtocol.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}
