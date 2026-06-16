//
//  ValereTitleLabel.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ValereTitleLabel: ValereLabel {
    override func configure() {
        super.configure()
        font = Theme.Typography.title2
        textColor = Theme.Colors.primaryText
    }
}
