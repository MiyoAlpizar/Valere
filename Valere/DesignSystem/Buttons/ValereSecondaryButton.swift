//
//  ValereSecondaryButton.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereSecondaryButton: ValereButton {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))

    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = UIColor.white.withAlphaComponent(0.035)
        clipsToBounds = true
        layer.borderWidth = 1
        layer.borderColor = AppColors.separator.cgColor
        insertSubview(blurView, at: 0)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        setTitleColor(AppColors.primaryText, for: .normal)
        setTitleColor(AppColors.secondaryText, for: .highlighted)
    }
}
