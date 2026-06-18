//
//  Coordinator.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

protocol Coordinator: AnyObject {
    var navigationController: UINavigationController? { get set }
    func start()
}
