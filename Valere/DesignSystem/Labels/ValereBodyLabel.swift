//
//  ValereBodyLabel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereBodyLabel: ValereLabel {
    override func configure() {
        super.configure()
        font = Theme.Typography.body
        textColor = Theme.Colors.primaryText
    }
}
