//
//  ValereCardView.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ValereCardView: UIView {
    let contentView = UIView()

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
        backgroundColor = Theme.Colors.cardBackground
        layer.cornerRadius = Theme.Radius.large
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = Theme.Colors.separator.withAlphaComponent(0.7).cgColor
        if applyShadow {
            Theme.Shadows.subtle(on: layer)
        }

        addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.md),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.md),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])
    }
}
