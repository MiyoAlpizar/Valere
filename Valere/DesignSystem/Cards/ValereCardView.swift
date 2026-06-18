//
//  ValereCardView.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereCardView: UIView {
    let contentView = UIView()
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))

    init(applyShadow: Bool = false) {
        super.init(frame: .zero)
        configure(applyShadow: applyShadow)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func addContentSubview(_ view: UIView) {
        contentView.addSubview(view)
    }

    private func configure(applyShadow: Bool) {
        backgroundColor = UIColor.white.withAlphaComponent(0.045)
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        clipsToBounds = true
        if applyShadow {
            Theme.Shadows.subtle(on: layer)
        }

        addSubview(blurView)
        addSubview(contentView)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.lg),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.lg)
        ])
    }
}
