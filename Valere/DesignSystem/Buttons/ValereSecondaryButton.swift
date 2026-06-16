//
//  ValereSecondaryButton.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ValereSecondaryButton: ValereButton {
    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = .clear
        layer.borderWidth = 1
        layer.borderColor = Theme.Colors.separator.cgColor
        setTitleColor(Theme.Colors.primaryText, for: .normal)
        setTitleColor(Theme.Colors.secondaryText, for: .highlighted)
    }
}
