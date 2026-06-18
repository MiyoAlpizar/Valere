//
//  ValereLargeTitleLabel.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import UIKit

final class ValereLargeTitleLabel: UILabel {
    init(title: String) {
        super.init(frame: .zero)
        text = title
        font = AppTypography.largeTitle
        textColor = AppColors.primaryText
        numberOfLines = 1
        adjustsFontSizeToFitWidth = true
        minimumScaleFactor = 0.82
        accessibilityTraits = .header
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
