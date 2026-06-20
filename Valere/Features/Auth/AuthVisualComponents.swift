//
//  AuthVisualComponents.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class AuthBackgroundView: UIView {
    private let topGlow = CAGradientLayer()
    private let bottomGlow = CAGradientLayer()
    private let lineLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        topGlow.frame = CGRect(x: -bounds.width * 0.25, y: -bounds.height * 0.18, width: bounds.width * 1.5, height: bounds.height * 0.58)
        bottomGlow.frame = CGRect(x: -bounds.width * 0.35, y: bounds.height * 0.52, width: bounds.width * 1.7, height: bounds.height * 0.48)
        drawSubtleLines()
    }

    private func configure() {
        isUserInteractionEnabled = false
        backgroundColor = AppColors.background

        topGlow.colors = [
            UIColor(hex: 0x0A84FF).withAlphaComponent(0.22).cgColor,
            UIColor(hex: 0x5E5CE6).withAlphaComponent(0.12).cgColor,
            UIColor.clear.cgColor
        ]
        topGlow.startPoint = CGPoint(x: 0.12, y: 0)
        topGlow.endPoint = CGPoint(x: 0.82, y: 1)

        bottomGlow.colors = [
            UIColor(hex: 0x30D158).withAlphaComponent(0.10).cgColor,
            UIColor(hex: 0xBF5AF2).withAlphaComponent(0.10).cgColor,
            UIColor.clear.cgColor
        ]
        bottomGlow.startPoint = CGPoint(x: 0, y: 0)
        bottomGlow.endPoint = CGPoint(x: 1, y: 1)

        layer.addSublayer(topGlow)
        layer.addSublayer(bottomGlow)
        layer.addSublayer(lineLayer)
    }

    private func drawSubtleLines() {
        let path = UIBezierPath()
        let spacing: CGFloat = 54
        var offset = -bounds.height

        while offset < bounds.width {
            path.move(to: CGPoint(x: offset, y: bounds.height))
            path.addLine(to: CGPoint(x: offset + bounds.height, y: 0))
            offset += spacing
        }

        lineLayer.path = path.cgPath
        lineLayer.strokeColor = UIColor.white.withAlphaComponent(0.018).cgColor
        lineLayer.lineWidth = 1
        lineLayer.fillColor = UIColor.clear.cgColor
    }
}

final class AuthHeaderView: UIView {
    private let stack = UIStackView()
    private let iconGlowView = UIView()
    private let iconView: AuthHeroIconView
    private let badgeView: TrialBadgeView
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    init(
        iconName: String,
        title: String,
        subtitle: String,
        badgeText: String,
        tintColor: UIColor = UIColor(hex: 0x8E8CFF)
    ) {
        self.iconView = AuthHeroIconView(symbolName: iconName, tintColor: tintColor)
        self.badgeView = TrialBadgeView(text: badgeText, symbolName: "sparkles")
        super.init(frame: .zero)
        configure(title: title, subtitle: subtitle, tintColor: tintColor)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String, subtitle: String, tintColor: UIColor) {
        translatesAutoresizingMaskIntoConstraints = false

        iconGlowView.backgroundColor = tintColor.withAlphaComponent(0.08)
        iconGlowView.layer.cornerRadius = 46
        iconGlowView.layer.cornerCurve = .continuous
        iconGlowView.layer.shadowColor = tintColor.cgColor
        iconGlowView.layer.shadowOpacity = 0.28
        iconGlowView.layer.shadowRadius = 28
        iconGlowView.layer.shadowOffset = .zero

        titleLabel.text = title
        titleLabel.textColor = AppColors.primaryText
        titleLabel.font = UIFont.systemFont(ofSize: 38, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        subtitleLabel.text = subtitle
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.66)
        subtitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .regular)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(iconGlowView)
        stack.addArrangedSubview(badgeView)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)
        stack.setCustomSpacing(Theme.Spacing.lg, after: badgeView)
        stack.setCustomSpacing(Theme.Spacing.sm, after: titleLabel)

        addSubview(stack)
        iconGlowView.addSubview(iconView)
        stack.translatesAutoresizingMaskIntoConstraints = false
        iconGlowView.translatesAutoresizingMaskIntoConstraints = false
        iconView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconGlowView.widthAnchor.constraint(equalToConstant: 92),
            iconGlowView.heightAnchor.constraint(equalToConstant: 92),
            iconView.centerXAnchor.constraint(equalTo: iconGlowView.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconGlowView.centerYAnchor),
            subtitleLabel.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor),

            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class TrialBadgeView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let clippedContentView = UIView()
    private let stack = UIStackView()
    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    init(text: String, symbolName: String) {
        super.init(frame: .zero)
        configure(text: text, symbolName: symbolName)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = clippedContentView.bounds
        gradientLayer.cornerRadius = bounds.height / 2
    }

    private func configure(text: String, symbolName: String) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor(hex: 0x8E8CFF).cgColor
        layer.shadowOpacity = 0.22
        layer.shadowRadius = 16
        layer.shadowOffset = CGSize(width: 0, height: 8)

        gradientLayer.colors = [
            UIColor(hex: 0x0A84FF).withAlphaComponent(0.96).cgColor,
            UIColor(hex: 0x8E8CFF).withAlphaComponent(0.96).cgColor,
            UIColor(hex: 0xBF5AF2).withAlphaComponent(0.96).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        clippedContentView.clipsToBounds = true
        clippedContentView.layer.cornerRadius = 19
        clippedContentView.layer.cornerCurve = .continuous
        clippedContentView.layer.insertSublayer(gradientLayer, at: 0)

        imageView.image = UIImage(systemName: symbolName)
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)

        titleLabel.text = text
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = Theme.Spacing.xs
        stack.isUserInteractionEnabled = false
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(titleLabel)

        addSubview(clippedContentView)
        clippedContentView.addSubview(stack)
        clippedContentView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 38),
            imageView.widthAnchor.constraint(equalToConstant: 16),
            imageView.heightAnchor.constraint(equalToConstant: 16),
            clippedContentView.topAnchor.constraint(equalTo: topAnchor),
            clippedContentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            clippedContentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            clippedContentView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.topAnchor.constraint(equalTo: clippedContentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: clippedContentView.leadingAnchor, constant: Theme.Spacing.md),
            stack.trailingAnchor.constraint(equalTo: clippedContentView.trailingAnchor, constant: -Theme.Spacing.md),
            stack.bottomAnchor.constraint(equalTo: clippedContentView.bottomAnchor)
        ])

        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }
}

final class AuthHeroIconView: UIView {
    private let tintColorValue: UIColor
    private let symbolName: String
    private let backgroundView = UIView()
    private let imageView = UIImageView()

    init(symbolName: String, tintColor: UIColor) {
        self.symbolName = symbolName
        self.tintColorValue = tintColor
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        translatesAutoresizingMaskIntoConstraints = false

        backgroundView.backgroundColor = tintColorValue.withAlphaComponent(0.13)
        backgroundView.layer.cornerRadius = 34
        backgroundView.layer.cornerCurve = .continuous
        backgroundView.layer.borderWidth = 1
        backgroundView.layer.borderColor = tintColorValue.withAlphaComponent(0.32).cgColor

        imageView.image = UIImage(systemName: symbolName)
        imageView.tintColor = tintColorValue
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 30, weight: .semibold)

        addSubview(backgroundView)
        backgroundView.addSubview(imageView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 70),
            heightAnchor.constraint(equalToConstant: 70),
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.centerXAnchor.constraint(equalTo: backgroundView.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: backgroundView.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 34),
            imageView.heightAnchor.constraint(equalToConstant: 34)
        ])
    }
}

final class AuthPrimaryButton: UIControl {
    private let gradientLayer = CAGradientLayer()
    private let titleLabel = UILabel()
    private let imageView = UIImageView(image: UIImage(systemName: "arrow.right"))
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private let stack = UIStackView()
    private var currentGradientAlpha: CGFloat = 0.56

    override var isEnabled: Bool {
        didSet {
            updateEnabledAppearance()
        }
    }

    var title: String? {
        didSet { titleLabel.text = title }
    }

    var isLoading = false {
        didSet { updateLoadingAppearance() }
    }

    init(title: String) {
        super.init(frame: .zero)
        self.title = title
        configure(title: title)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = bounds.height / 2
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(
                withDuration: Theme.Animation.short,
                delay: 0,
                usingSpringWithDamping: Theme.Animation.springDamping,
                initialSpringVelocity: Theme.Animation.springVelocity,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.gradientLayer.opacity = self.isHighlighted ? Float(self.currentGradientAlpha * 0.82) : Float(self.currentGradientAlpha)
            }
        }
    }

    private func configure(title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = true
        layer.cornerCurve = .continuous

        gradientLayer.colors = [
            UIColor(hex: 0x0A84FF).cgColor,
            UIColor(hex: 0x5E5CE6).cgColor,
            UIColor(hex: 0xBF5AF2).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.insertSublayer(gradientLayer, at: 0)

        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.82

        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 17, weight: .bold)

        activityIndicator.color = .white
        activityIndicator.hidesWhenStopped = true

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = Theme.Spacing.sm
        stack.isUserInteractionEnabled = false
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(activityIndicator)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 62),
            imageView.widthAnchor.constraint(equalToConstant: 18),
            imageView.heightAnchor.constraint(equalToConstant: 18),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -Theme.Spacing.lg)
        ])

        updateEnabledAppearance()
    }

    private func updateEnabledAppearance() {
        currentGradientAlpha = isEnabled ? 1 : 0.46
        gradientLayer.opacity = Float(currentGradientAlpha)
        titleLabel.alpha = isEnabled ? 1 : 0.48
        imageView.alpha = isEnabled ? 1 : 0.48
        layer.shadowColor = UIColor(hex: 0x5E5CE6).cgColor
        layer.shadowOpacity = isEnabled ? 0.34 : 0
        layer.shadowRadius = isEnabled ? 22 : 0
        layer.shadowOffset = CGSize(width: 0, height: 12)
    }

    private func updateLoadingAppearance() {
        if isLoading {
            imageView.isHidden = true
            activityIndicator.startAnimating()
        } else {
            imageView.isHidden = false
            activityIndicator.stopAnimating()
        }
    }
}

final class AuthLoginPromptView: UIControl {
    private let label = UILabel()

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: Theme.Animation.short) {
                self.alpha = self.isHighlighted ? 0.7 : 1
            }
        }
    }

    init() {
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        translatesAutoresizingMaskIntoConstraints = false
        accessibilityTraits = .button
        accessibilityLabel = "Ya tienes cuenta, inicia sesión"

        let text = "¿Ya tienes cuenta? Inicia sesión"
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .foregroundColor: AppColors.secondaryText,
                .font: UIFont.systemFont(ofSize: 16, weight: .medium)
            ]
        )
        let actionRange = (text as NSString).range(of: "Inicia sesión")
        attributed.addAttributes(
            [
                .foregroundColor: UIColor(hex: 0x64D2FF),
                .font: UIFont.systemFont(ofSize: 16, weight: .semibold)
            ],
            range: actionRange
        )

        label.attributedText = attributed
        label.textAlignment = .center
        label.numberOfLines = 0

        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            label.topAnchor.constraint(equalTo: topAnchor),
            label.leadingAnchor.constraint(equalTo: leadingAnchor),
            label.trailingAnchor.constraint(equalTo: trailingAnchor),
            label.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class AuthBenefitRow: UIView {
    init(symbolName: String, text: String, tintColor: UIColor) {
        super.init(frame: .zero)
        configure(symbolName: symbolName, text: text, tintColor: tintColor)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(symbolName: String, text: String, tintColor: UIColor) {
        let iconContainer = UIView()
        let iconView = UIImageView(image: UIImage(systemName: symbolName))
        let label = UILabel()
        let stack = UIStackView(arrangedSubviews: [iconContainer, label])

        iconContainer.backgroundColor = tintColor.withAlphaComponent(0.14)
        iconContainer.layer.cornerRadius = 19
        iconContainer.layer.cornerCurve = .continuous
        iconContainer.layer.borderWidth = 1
        iconContainer.layer.borderColor = tintColor.withAlphaComponent(0.26).cgColor

        iconView.tintColor = tintColor
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)

        label.text = text
        label.textColor = AppColors.primaryText
        label.font = AppTypography.subheadline
        label.numberOfLines = 0

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = Theme.Spacing.md

        addSubview(stack)
        iconContainer.addSubview(iconView)
        stack.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 38),
            iconContainer.heightAnchor.constraint(equalToConstant: 38),
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
