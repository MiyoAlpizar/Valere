//
//  ValerePrimaryButton.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ValerePrimaryButton: ValereButton {
    override var isHighlighted: Bool {
        didSet {
            backgroundColor = isHighlighted
                ? Theme.Colors.primaryAccentPressed
                : Theme.Colors.primaryAccent
        }
    }

    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = Theme.Colors.primaryAccent
        setTitleColor(Theme.Colors.blackText, for: .normal)
        setTitleColor(Theme.Colors.blackText.withAlphaComponent(0.75), for: .highlighted)
    }
}
