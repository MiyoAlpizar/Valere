//
//  BadgeView.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class BadgeView: UIView {
    enum State {
        case locked
        case unlocked
        case legendary
    }

    private let imageView = UIImageView()
    private let titleLabel = ValereCaptionLabel()

    init(title: String, systemImageName: String, state: State) {
        super.init(frame: .zero)
        configure()
        set(title: title, systemImageName: systemImageName, state: state)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func set(title: String, systemImageName: String, state: State) {
        titleLabel.text = title
        imageView.image = UIImage(systemName: systemImageName)
        apply(state: state)
    }

    private func configure() {
        layer.cornerRadius = Theme.Radius.large
        layer.cornerCurve = .continuous
        layer.borderWidth = 1

        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.sm

        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 28),
            imageView.heightAnchor.constraint(equalToConstant: 28),

            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.sm),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.sm),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])
    }

    private func apply(state: State) {
        switch state {
        case .locked:
            backgroundColor = Theme.Colors.backgroundSecondary
            layer.borderColor = Theme.Colors.separator.cgColor
            imageView.tintColor = Theme.Colors.disabledText
            titleLabel.textColor = Theme.Colors.disabledText
        case .unlocked:
            backgroundColor = Theme.Colors.cardBackground
            layer.borderColor = Theme.Colors.primaryAccent.withAlphaComponent(0.35).cgColor
            imageView.tintColor = Theme.Colors.primaryAccent
            titleLabel.textColor = Theme.Colors.primaryText
        case .legendary:
            backgroundColor = Theme.Colors.primaryAccent.withAlphaComponent(0.12)
            layer.borderColor = Theme.Colors.primaryAccent.cgColor
            imageView.tintColor = Theme.Colors.primaryAccent
            titleLabel.textColor = Theme.Colors.primaryAccent
            Theme.Shadows.subtle(on: layer)
        }
    }
}
