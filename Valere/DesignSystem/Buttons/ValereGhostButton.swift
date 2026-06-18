//
//  ValereGhostButton.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereGhostButton: ValereButton {
    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = .clear
        setTitleColor(Theme.Colors.primaryAccent, for: .normal)
        setTitleColor(Theme.Colors.primaryAccentPressed, for: .highlighted)
    }
}
