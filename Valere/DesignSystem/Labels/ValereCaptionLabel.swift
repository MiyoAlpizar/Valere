//
//  ValereCaptionLabel.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereCaptionLabel: ValereLabel {
    override func configure() {
        super.configure()
        font = Theme.Typography.caption
        textColor = Theme.Colors.secondaryText
    }
}
