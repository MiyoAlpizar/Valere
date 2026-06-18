//
//  ValereSubtitleLabel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereSubtitleLabel: ValereLabel {
    override func configure() {
        super.configure()
        font = Theme.Typography.subheadline
        textColor = Theme.Colors.secondaryText
    }
}
