//
//  AppVisualSystem.swift
//  Valere
//
//  Created by Miyo Alpízar on 18/06/26.
//

import UIKit

enum AppTheme {
    static func applyDarkMode(to viewController: UIViewController) {
        viewController.overrideUserInterfaceStyle = .dark
        viewController.view.backgroundColor = AppColors.background
    }
}

enum AppColors {
    static let background = UIColor(hex: 0x050506)
    static let elevatedBackground = UIColor(hex: 0x111114)
    static let secondaryBackground = UIColor(hex: 0x19191D)
    static let primaryText = UIColor.white.withAlphaComponent(0.96)
    static let secondaryText = UIColor.white.withAlphaComponent(0.62)
    static let tertiaryText = UIColor.white.withAlphaComponent(0.38)
    static let separator = UIColor.white.withAlphaComponent(0.12)
    static let success = UIColor.systemGreen
    static let warning = UIColor.systemOrange
    static let error = UIColor.systemRed
}

enum AppTypography {
    static let largeTitle = UIFont.systemFont(ofSize: 34, weight: .bold)
    static let title1 = UIFont.systemFont(ofSize: 30, weight: .bold)
    static let title2 = UIFont.systemFont(ofSize: 24, weight: .bold)
    static let title3 = UIFont.systemFont(ofSize: 20, weight: .semibold)
    static let headline = UIFont.systemFont(ofSize: 17, weight: .semibold)
    static let body = UIFont.systemFont(ofSize: 17, weight: .regular)
    static let callout = UIFont.systemFont(ofSize: 16, weight: .regular)
    static let subheadline = UIFont.systemFont(ofSize: 15, weight: .regular)
    static let caption = UIFont.systemFont(ofSize: 13, weight: .regular)
    static let captionSemibold = UIFont.systemFont(ofSize: 13, weight: .semibold)
}

struct GradientOption {
    let colors: [UIColor]
    let startPoint: CGPoint
    let endPoint: CGPoint

    init(colors: [UIColor], startPoint: CGPoint = CGPoint(x: 0, y: 0), endPoint: CGPoint = CGPoint(x: 1, y: 1)) {
        self.colors = colors
        self.startPoint = startPoint
        self.endPoint = endPoint
    }
}

enum AppGradientPalette {
    static let options: [GradientOption] = [
        GradientOption(colors: [UIColor(hex: 0x0A84FF), UIColor(hex: 0x64D2FF)]),
        GradientOption(colors: [UIColor(hex: 0xBF5AF2), UIColor(hex: 0xFF375F)]),
        GradientOption(colors: [UIColor(hex: 0x30D158), UIColor(hex: 0x64D2FF)]),
        GradientOption(colors: [UIColor(hex: 0xFF9F0A), UIColor(hex: 0xFF375F)]),
        GradientOption(colors: [UIColor(hex: 0x5E5CE6), UIColor(hex: 0xBF5AF2)]),
        GradientOption(colors: [UIColor(hex: 0xFFD60A), UIColor(hex: 0xFF9F0A)])
    ]

    static func randomGradient(seed: String) -> GradientOption {
        let value = abs(seed.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
        return options[value % options.count]
    }
}

final class GradientPrimaryButton: UIControl {
    private let gradientLayer = CAGradientLayer()
    private let titleLabel = UILabel()
    private let imageView = UIImageView()
    private let horizontalStack = UIStackView()
    private let gradient: GradientOption

    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1 : 0.42
        }
    }

    var title: String? {
        didSet { titleLabel.text = title }
    }

    init(title: String, symbolName: String? = nil, gradient: GradientOption = AppGradientPalette.randomGradient(seed: "primary-button")) {
        self.gradient = gradient
        super.init(frame: .zero)
        self.title = title
        configure(title: title, symbolName: symbolName)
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
                usingSpringWithDamping: 0.84,
                initialSpringVelocity: 0.4,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.gradientLayer.opacity = self.isHighlighted ? 0.84 : 1
            }
        }
    }

    private func configure(title: String, symbolName: String?) {
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerCurve = .continuous
        clipsToBounds = true

        gradientLayer.colors = gradient.colors.map(\.cgColor)
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        layer.insertSublayer(gradientLayer, at: 0)

        titleLabel.text = title
        titleLabel.font = AppTypography.headline
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center

        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        if let symbolName {
            imageView.image = UIImage(systemName: symbolName)
        }

        horizontalStack.isUserInteractionEnabled = false
        horizontalStack.axis = .horizontal
        horizontalStack.alignment = .center
        horizontalStack.spacing = Theme.Spacing.sm
        horizontalStack.addArrangedSubview(titleLabel)
        if symbolName != nil {
            horizontalStack.addArrangedSubview(imageView)
        }

        addSubview(horizontalStack)
        horizontalStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 56),
            imageView.widthAnchor.constraint(equalToConstant: 18),
            imageView.heightAnchor.constraint(equalToConstant: 18),
            horizontalStack.centerXAnchor.constraint(equalTo: centerXAnchor),
            horizontalStack.centerYAnchor.constraint(equalTo: centerYAnchor),
            horizontalStack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: Theme.Spacing.lg),
            horizontalStack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -Theme.Spacing.lg)
        ])
    }
}

final class GlassSecondaryButton: UIControl {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
    private let titleLabel = UILabel()

    override var isHidden: Bool {
        didSet { accessibilityElementsHidden = isHidden }
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: Theme.Animation.short) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
                self.alpha = self.isHighlighted ? 0.76 : 1
            }
        }
    }

    init(title: String) {
        super.init(frame: .zero)
        configure(title: title)
    }

    func setTitle(_ title: String) {
        titleLabel.text = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = AppColors.separator.cgColor
        clipsToBounds = true

        titleLabel.text = title
        titleLabel.textColor = AppColors.primaryText
        titleLabel.font = AppTypography.headline
        titleLabel.textAlignment = .center

        addSubview(blurView)
        addSubview(titleLabel)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 52),
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}

final class GlassCard: UIView {
    let contentView = UIView()
    private let blurView: UIVisualEffectView

    init(material: UIBlurEffect.Style = .systemThinMaterialDark, cornerRadius: CGFloat = 28) {
        blurView = UIVisualEffectView(effect: UIBlurEffect(style: material))
        super.init(frame: .zero)
        configure(cornerRadius: cornerRadius)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func addContentSubview(_ view: UIView) {
        contentView.addSubview(view)
    }

    private func configure(cornerRadius: CGFloat) {
        backgroundColor = UIColor.white.withAlphaComponent(0.04)
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        clipsToBounds = true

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

final class GradientBadge: UIView {
    private let gradientLayer = CAGradientLayer()
    private let titleLabel = UILabel()
    private let gradient: GradientOption

    init(text: String, gradient: GradientOption) {
        self.gradient = gradient
        super.init(frame: .zero)
        configure(text: text)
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

    override var intrinsicContentSize: CGSize {
        let size = titleLabel.intrinsicContentSize
        return CGSize(width: size.width + 24, height: 30)
    }

    private func configure(text: String) {
        translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = text
        titleLabel.font = AppTypography.captionSemibold
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.82

        clipsToBounds = true
        gradientLayer.colors = gradient.colors.map { $0.withAlphaComponent(0.92).cgColor }
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        layer.insertSublayer(gradientLayer, at: 0)

        addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.sm),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.sm),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }
}

final class AppSectionHeader: UIView {
    init(title: String, subtitle: String? = nil, symbolName: String? = nil) {
        super.init(frame: .zero)
        configure(title: title, subtitle: subtitle, symbolName: symbolName)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String, subtitle: String?, symbolName: String?) {
        let stack = UIStackView()
        let titleLabel = UILabel()
        let subtitleLabel = UILabel()

        titleLabel.text = title
        titleLabel.textColor = AppColors.primaryText
        titleLabel.font = AppTypography.title3
        titleLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(titleLabel)

        if let subtitle {
            subtitleLabel.text = subtitle
            subtitleLabel.textColor = AppColors.secondaryText
            subtitleLabel.font = AppTypography.subheadline
            subtitleLabel.numberOfLines = 0
            stack.addArrangedSubview(subtitleLabel)
        }

        if let symbolName {
            let icon = UIImageView(image: UIImage(systemName: symbolName))
            icon.tintColor = AppColors.secondaryText
            icon.contentMode = .scaleAspectFit
            let row = UIStackView(arrangedSubviews: [stack, icon])
            row.axis = .horizontal
            row.alignment = .center
            row.spacing = Theme.Spacing.md
            addSubview(row)
            row.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                icon.widthAnchor.constraint(equalToConstant: 24),
                icon.heightAnchor.constraint(equalToConstant: 24),
                row.topAnchor.constraint(equalTo: topAnchor),
                row.leadingAnchor.constraint(equalTo: leadingAnchor),
                row.trailingAnchor.constraint(equalTo: trailingAnchor),
                row.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        } else {
            addSubview(stack)
            stack.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                stack.topAnchor.constraint(equalTo: topAnchor),
                stack.leadingAnchor.constraint(equalTo: leadingAnchor),
                stack.trailingAnchor.constraint(equalTo: trailingAnchor),
                stack.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
        }
    }
}

final class AppEmptyState: UIView {
    init(title: String, subtitle: String, symbolName: String) {
        super.init(frame: .zero)
        configure(title: title, subtitle: subtitle, symbolName: symbolName)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String, subtitle: String, symbolName: String) {
        let stack = UIStackView()
        let iconView = UIImageView(image: UIImage(systemName: symbolName))
        let titleLabel = UILabel()
        let subtitleLabel = UILabel()

        iconView.tintColor = AppColors.secondaryText
        iconView.contentMode = .scaleAspectFit
        titleLabel.text = title
        titleLabel.font = AppTypography.title3
        titleLabel.textColor = AppColors.primaryText
        titleLabel.textAlignment = .center
        subtitleLabel.text = subtitle
        subtitleLabel.font = AppTypography.subheadline
        subtitleLabel.textColor = AppColors.secondaryText
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 42),
            iconView.heightAnchor.constraint(equalToConstant: 42),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class AppLoadingView: UIView {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func startAnimating() {
        isHidden = false
        activityIndicator.startAnimating()
    }

    func stopAnimating() {
        activityIndicator.stopAnimating()
        isHidden = true
    }

    private func configure() {
        isHidden = true
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        clipsToBounds = true
        activityIndicator.color = .white
        addSubview(blurView)
        addSubview(activityIndicator)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 52),
            heightAnchor.constraint(equalToConstant: 52),
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}

final class ProgressSegmentView: UIView {
    private let stack = UIStackView()
    private var segments: [UIView] = []
    private let total: Int

    init(total: Int) {
        self.total = total
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setProgress(index: Int, gradient: GradientOption, animated: Bool) {
        segments.enumerated().forEach { offset, segment in
            let active = offset <= index
            let changes = {
                segment.backgroundColor = active ? gradient.colors.first : UIColor.white.withAlphaComponent(0.12)
                segment.alpha = active ? 1 : 0.55
            }
            animated ? UIView.animate(withDuration: Theme.Animation.medium, animations: changes) : changes()
        }
    }

    private func configure() {
        stack.axis = .horizontal
        stack.spacing = Theme.Spacing.xs
        stack.distribution = .fillEqually
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 6)
        ])

        for _ in 0..<total {
            let segment = UIView()
            segment.backgroundColor = UIColor.white.withAlphaComponent(0.12)
            segment.layer.cornerRadius = 3
            segment.layer.cornerCurve = .continuous
            segments.append(segment)
            stack.addArrangedSubview(segment)
            segment.heightAnchor.constraint(equalToConstant: 6).isActive = true
        }
    }
}

enum AppTabBar {
    static func apply(to tabBar: UITabBar) {
        tabBar.overrideUserInterfaceStyle = .dark
        tabBar.isTranslucent = true
        tabBar.tintColor = .white
        tabBar.unselectedItemTintColor = AppColors.secondaryText
        tabBar.layer.cornerRadius = 34
        tabBar.layer.cornerCurve = .continuous
        tabBar.layer.borderWidth = 0
        tabBar.layer.borderColor = UIColor.clear.cgColor
        tabBar.layer.shadowOpacity = 0
        tabBar.clipsToBounds = true

        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.backgroundColor = UIColor.white.withAlphaComponent(0.06)
        appearance.shadowColor = .clear
        appearance.shadowImage = UIImage()
        appearance.stackedLayoutAppearance.normal.iconColor = AppColors.secondaryText
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: AppColors.secondaryText,
            .font: AppTypography.caption
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = .white
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: AppTypography.captionSemibold
        ]
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
}

final class AppNavigationHeader: UIView {
    let backButton = UIButton(type: .system)
    let titleLabel = UILabel()
    let trailingButton = UIButton(type: .system)

    init(title: String, trailingSymbolName: String? = nil) {
        super.init(frame: .zero)
        configure(title: title, trailingSymbolName: trailingSymbolName)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String, trailingSymbolName: String?) {
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))

        titleLabel.text = title
        titleLabel.font = AppTypography.title3
        titleLabel.textColor = AppColors.primaryText
        titleLabel.textAlignment = .center

        configureCircleButton(backButton, symbolName: "chevron.left")
        if let trailingSymbolName {
            configureCircleButton(trailingButton, symbolName: trailingSymbolName)
        } else {
            trailingButton.isHidden = true
        }

        addSubview(blurView)
        addSubview(backButton)
        addSubview(titleLabel)
        addSubview(trailingButton)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        backButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        trailingButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 56),
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor),
            backButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            trailingButton.trailingAnchor.constraint(equalTo: trailingAnchor),
            trailingButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            trailingButton.widthAnchor.constraint(equalToConstant: 44),
            trailingButton.heightAnchor.constraint(equalToConstant: 44),
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: backButton.trailingAnchor, constant: Theme.Spacing.md),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingButton.leadingAnchor, constant: -Theme.Spacing.md)
        ])
    }

    private func configureCircleButton(_ button: UIButton, symbolName: String) {
        button.setImage(UIImage(systemName: symbolName), for: .normal)
        button.tintColor = AppColors.primaryText
        button.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        button.layer.cornerRadius = 22
        button.layer.cornerCurve = .continuous
        button.layer.borderWidth = 1
        button.layer.borderColor = AppColors.separator.cgColor
    }
}

final class GlassTextField: UITextField {
    init(placeholder: String) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        textColor = AppColors.primaryText
        tintColor = .white
        font = AppTypography.body
        keyboardAppearance = .dark
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = AppColors.separator.cgColor
        leftView = UIView(frame: CGRect(x: 0, y: 0, width: Theme.Spacing.md, height: 1))
        leftViewMode = .always
        heightAnchor.constraint(equalToConstant: 52).isActive = true
    }
}

final class GlassTextEditor: UITextView {
    init() {
        super.init(frame: .zero, textContainer: nil)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        textColor = AppColors.primaryText
        tintColor = .white
        font = AppTypography.body
        keyboardAppearance = .dark
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = AppColors.separator.cgColor
        textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        heightAnchor.constraint(equalToConstant: 104).isActive = true
    }
}
