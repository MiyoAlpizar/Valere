//
//  DTOMapper.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import Foundation

protocol DTOMapper {
    associatedtype DomainModel

    func toDomain() throws -> DomainModel
}
