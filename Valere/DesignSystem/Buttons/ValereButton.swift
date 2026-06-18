//
//  ValereButton.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

class ValereButton: UIButton {
    private let pressedScale: CGFloat = 0.97
    private let horizontalPadding: CGFloat = Theme.Spacing.lg

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + (horizontalPadding * 2),
            height: 56
        )
    }

    override var isHighlighted: Bool {
        didSet {
            animatePressState(isPressed: isHighlighted)
        }
    }

    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.45
        }
    }

    init(title: String? = nil) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        configureBaseStyle()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configureBaseStyle() {
        translatesAutoresizingMaskIntoConstraints = false
        titleLabel?.font = Theme.Typography.headline
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        heightAnchor.constraint(equalToConstant: 56).isActive = true
    }

    private func animatePressState(isPressed: Bool) {
        UIView.animate(
            withDuration: Theme.Animation.short,
            delay: 0,
            usingSpringWithDamping: Theme.Animation.springDamping,
            initialSpringVelocity: Theme.Animation.springVelocity,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            self.transform = isPressed
                ? CGAffineTransform(scaleX: self.pressedScale, y: self.pressedScale)
                : .identity
        }
    }
}
