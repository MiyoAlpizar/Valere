//
//  DTOMapper.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

protocol DTOMapper {
    associatedtype DomainModel

    func toDomain() throws -> DomainModel
}
