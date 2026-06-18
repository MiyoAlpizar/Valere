//
//  ValerePrimaryButton.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValerePrimaryButton: ValereButton {
    private let gradientLayer = CAGradientLayer()

    override var isHighlighted: Bool {
        didSet {
            gradientLayer.opacity = isHighlighted ? 0.82 : 1
        }
    }

    override func configureBaseStyle() {
        super.configureBaseStyle()
        let gradient = AppGradientPalette.randomGradient(seed: title(for: .normal) ?? "primary")
        backgroundColor = .clear
        clipsToBounds = true
        gradientLayer.colors = gradient.colors.map(\.cgColor)
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        layer.insertSublayer(gradientLayer, at: 0)
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.75), for: .highlighted)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = layer.cornerRadius
    }
}
