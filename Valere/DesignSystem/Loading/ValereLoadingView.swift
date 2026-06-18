//
//  ValereLoadingView.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import UIKit

final class ValereLoadingView: UIView {
    private let containerView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private var isAnimating = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupHierarchy()
        setupLayout()
        setupStyle()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func startAnimating() {
        guard !isAnimating else { return }

        isAnimating = true
        isHidden = false
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.96, y: 0.96)

        activityIndicator.startAnimating()

        UIView.animate(
            withDuration: Theme.Animation.short,
            delay: 0,
            options: [.curveEaseOut, .beginFromCurrentState]
        ) {
            self.alpha = 1
            self.transform = .identity
        }
    }

    func stopAnimating() {
        guard isAnimating else {
            isHidden = true
            return
        }

        isAnimating = false

        UIView.animate(
            withDuration: Theme.Animation.short,
            delay: 0,
            options: [.curveEaseIn, .beginFromCurrentState]
        ) {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        } completion: { _ in
            guard !self.isAnimating else { return }
            self.activityIndicator.stopAnimating()
            self.isHidden = true
            self.transform = .identity
        }
    }

    private func setupHierarchy() {
        addSubview(containerView)
        containerView.contentView.addSubview(activityIndicator)
    }

    private func setupLayout() {
        translatesAutoresizingMaskIntoConstraints = false
        containerView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 48),
            heightAnchor.constraint(equalToConstant: 48),

            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: containerView.contentView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: containerView.contentView.centerYAnchor)
        ])
    }

    private func setupStyle() {
        isHidden = true
        alpha = 0
        isUserInteractionEnabled = false
        accessibilityLabel = "Cargando"
        accessibilityTraits = .updatesFrequently

        containerView.layer.cornerRadius = Theme.Radius.medium
        containerView.layer.cornerCurve = .continuous
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = AppColors.separator.cgColor
        containerView.clipsToBounds = true
        Theme.Shadows.subtle(on: containerView.layer)

        activityIndicator.color = AppColors.primaryText
        activityIndicator.hidesWhenStopped = false
    }
}
