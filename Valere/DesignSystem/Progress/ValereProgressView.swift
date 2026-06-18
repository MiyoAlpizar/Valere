//
//  ValereProgressView.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ValereProgressView: UIView {
    private let trackView = UIView()
    private let progressView = UIView()
    private let gradientLayer = CAGradientLayer()
    private var progressWidthConstraint: NSLayoutConstraint?
    private(set) var progress: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setProgress(_ progress: CGFloat, animated: Bool = true) {
        self.progress = min(max(progress, 0), 1)
        updateProgress(animated: animated)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        progressWidthConstraint?.constant = bounds.width * progress
        gradientLayer.frame = progressView.bounds
        gradientLayer.cornerRadius = 6
    }

    private func configure() {
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 12).isActive = true
        backgroundColor = .clear

        trackView.backgroundColor = UIColor.white.withAlphaComponent(0.10)
        trackView.layer.cornerRadius = 6
        trackView.layer.cornerCurve = .continuous
        trackView.clipsToBounds = true

        progressView.layer.cornerRadius = 6
        progressView.layer.cornerCurve = .continuous
        let gradient = AppGradientPalette.randomGradient(seed: "progress")
        gradientLayer.colors = gradient.colors.map(\.cgColor)
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        progressView.layer.insertSublayer(gradientLayer, at: 0)

        addSubview(trackView)
        trackView.addSubview(progressView)
        trackView.translatesAutoresizingMaskIntoConstraints = false
        progressView.translatesAutoresizingMaskIntoConstraints = false

        progressWidthConstraint = progressView.widthAnchor.constraint(equalToConstant: 0)
        progressWidthConstraint?.isActive = true

        NSLayoutConstraint.activate([
            trackView.topAnchor.constraint(equalTo: topAnchor),
            trackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            trackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            trackView.bottomAnchor.constraint(equalTo: bottomAnchor),

            progressView.topAnchor.constraint(equalTo: trackView.topAnchor),
            progressView.leadingAnchor.constraint(equalTo: trackView.leadingAnchor),
            progressView.bottomAnchor.constraint(equalTo: trackView.bottomAnchor)
        ])
    }

    private func updateProgress(animated: Bool) {
        layoutIfNeeded()
        progressWidthConstraint?.constant = bounds.width * progress

        guard animated else {
            layoutIfNeeded()
            return
        }

        UIView.animate(
            withDuration: Theme.Animation.medium,
            delay: 0,
            options: [.curveEaseInOut, .allowUserInteraction]
        ) {
            self.layoutIfNeeded()
        }
    }

    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        gradientLayer.frame = progressView.bounds
        gradientLayer.cornerRadius = 6
    }
}
