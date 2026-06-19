//
//  TaskDetailComponents.swift
//  Valere
//
//  Created by Miyo Alpízar on 17/06/26.
//

import UIKit

final class MissionHeroCard: UIView {
    private let iconView = UIImageView(image: UIImage(systemName: "person.wave.2.fill"))
    private let dayLabel = ValereCaptionLabel()
    private let titleLabel = ValereTitleLabel()
    private let descriptionLabel = ValereBodyLabel()
    private let xpLabel = ValereCaptionLabel()
    private let statusLabel = ValereCaptionLabel()

    init(task: ModuleTask, status: String = "Pendiente") {
        super.init(frame: .zero)
        configure(task: task, status: status)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(task: ModuleTask, status: String) {
        backgroundColor = Theme.Colors.cardBackground
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = Theme.Colors.primaryAccent.withAlphaComponent(0.22).cgColor

        let stack = UIStackView()
        let topRow = UIStackView()
        let metaStack = UIStackView()

        iconView.tintColor = Theme.Colors.primaryAccent
        iconView.contentMode = .scaleAspectFit
        iconView.backgroundColor = Theme.Colors.primaryAccent.withAlphaComponent(0.12)
        iconView.layer.cornerRadius = 22
        iconView.layer.cornerCurve = .continuous
        iconView.translatesAutoresizingMaskIntoConstraints = false

        dayLabel.text = "Día \(task.day)"
        dayLabel.textColor = Theme.Colors.primaryAccent
        dayLabel.font = Theme.Typography.captionSemibold

        titleLabel.text = task.title
        titleLabel.font = Theme.Typography.title2
        titleLabel.numberOfLines = 0

        descriptionLabel.text = task.description
        descriptionLabel.textColor = Theme.Colors.secondaryText
        descriptionLabel.numberOfLines = 0

        xpLabel.text = "+\(task.xpReward) XP"
        xpLabel.textColor = Theme.Colors.blackText
        xpLabel.font = Theme.Typography.captionSemibold
        xpLabel.backgroundColor = Theme.Colors.primaryAccent
        xpLabel.textAlignment = .center
        xpLabel.layer.cornerRadius = Theme.Radius.small
        xpLabel.layer.cornerCurve = .continuous
        xpLabel.clipsToBounds = true

        statusLabel.text = status
        statusLabel.textColor = Theme.Colors.secondaryText
        statusLabel.font = Theme.Typography.captionSemibold
        statusLabel.backgroundColor = Theme.Colors.backgroundTertiary
        statusLabel.textAlignment = .center
        statusLabel.layer.cornerRadius = Theme.Radius.small
        statusLabel.layer.cornerCurve = .continuous
        statusLabel.layer.borderWidth = 1
        statusLabel.layer.borderColor = Theme.Colors.separator.cgColor
        statusLabel.clipsToBounds = true

        metaStack.axis = .horizontal
        metaStack.spacing = Theme.Spacing.sm
        metaStack.addArrangedSubview(xpLabel)
        metaStack.addArrangedSubview(statusLabel)

        topRow.axis = .horizontal
        topRow.alignment = .top
        topRow.spacing = Theme.Spacing.md
        topRow.addArrangedSubview(iconView)
        topRow.addArrangedSubview(dayLabel)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(topRow)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(descriptionLabel)
        stack.addArrangedSubview(metaStack)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 44),
            iconView.heightAnchor.constraint(equalToConstant: 44),
            xpLabel.heightAnchor.constraint(equalToConstant: 30),
            xpLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 82),
            statusLabel.heightAnchor.constraint(equalToConstant: 30),
            statusLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 98),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.lg),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.lg)
        ])
    }
}

final class MissionInfoSection: UIView {
    init(title: String, body: String? = nil, bullets: [String] = []) {
        super.init(frame: .zero)
        configure(title: title, body: body, bullets: bullets)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(title: String, body: String?, bullets: [String]) {
        let stack = UIStackView()
        let titleLabel = ValereTitleLabel()

        titleLabel.text = title
        titleLabel.font = Theme.Typography.title3
        titleLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(titleLabel)

        if let body, !body.isEmpty {
            let bodyLabel = ValereBodyLabel()
            bodyLabel.text = body
            bodyLabel.textColor = Theme.Colors.secondaryText
            bodyLabel.numberOfLines = 0
            stack.addArrangedSubview(bodyLabel)
        }

        bullets.forEach { text in
            stack.addArrangedSubview(BulletRow(text: text))
        }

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

final class MissionRuleCard: UIView {
    init(text: String) {
        super.init(frame: .zero)
        configure(text: text)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(text: String) {
        backgroundColor = Theme.Colors.primaryAccent.withAlphaComponent(0.08)
        layer.cornerRadius = Theme.Radius.large
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = Theme.Colors.primaryAccent.withAlphaComponent(0.35).cgColor

        let label = ValereBodyLabel()
        label.text = text
        label.textColor = Theme.Colors.primaryText
        label.numberOfLines = 0

        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.md),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.md),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])
    }
}

final class MissionProgressView: UIView {
    private let progressView = ValereProgressView()
    private let valueLabel = ValereCaptionLabel()

    init(current: Int, target: Int) {
        super.init(frame: .zero)
        configure(current: current, target: target)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(current: Int, target: Int) {
        backgroundColor = Theme.Colors.cardBackground
        layer.cornerRadius = Theme.Radius.large
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = Theme.Colors.separator.withAlphaComponent(0.7).cgColor

        let stack = UIStackView()
        let titleLabel = ValereTitleLabel()

        titleLabel.text = "Progreso de misión"
        titleLabel.font = Theme.Typography.title3

        valueLabel.text = "\(current) / \(target) saludos"
        valueLabel.textColor = Theme.Colors.secondaryText
        valueLabel.font = Theme.Typography.captionSemibold

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(valueLabel)
        stack.addArrangedSubview(progressView)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.md),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.md),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])

        progressView.setProgress(target == 0 ? 0 : CGFloat(current) / CGFloat(target), animated: false)
    }
}

final class ExampleChip: UILabel {
    init(text: String, accent: UIColor? = nil) {
        super.init(frame: .zero)
        self.text = text
        let chipAccent = accent ?? AppGradientPalette.randomGradient(seed: text).colors.first ?? AppColors.primaryText
        font = AppTypography.captionSemibold
        textColor = chipAccent
        textAlignment = .center
        backgroundColor = chipAccent.withAlphaComponent(0.10)
        layer.cornerRadius = Theme.Radius.pill
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = chipAccent.withAlphaComponent(0.34).cgColor
        clipsToBounds = true
        setContentHuggingPriority(.required, for: .horizontal)
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + 28, height: 36)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class PrimaryGoldButton: ValereButton {
    private let gradientLayer = CAGradientLayer()
    private let gradient = GradientOption(colors: [UIColor(hex: 0x0A84FF), UIColor(hex: 0xBF5AF2)])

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
                self.gradientLayer.opacity = self.isHighlighted ? 0.82 : (self.isEnabled ? 1 : 0.28)
            }
        }
    }

    override var isEnabled: Bool {
        didSet {
            gradientLayer.opacity = isEnabled ? 1 : 0.28
            alpha = isEnabled ? 1 : 0.62
        }
    }

    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = .clear
        setTitleColor(.white, for: .normal)
        setTitleColor(UIColor.white.withAlphaComponent(0.72), for: .highlighted)
        setTitleColor(UIColor.white.withAlphaComponent(0.72), for: .disabled)
        titleLabel?.font = AppTypography.headline
        layer.cornerRadius = 28
        clipsToBounds = true
        gradientLayer.colors = gradient.colors.map(\.cgColor)
        gradientLayer.startPoint = gradient.startPoint
        gradientLayer.endPoint = gradient.endPoint
        layer.insertSublayer(gradientLayer, at: 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
}

struct TaskFlowStep {
    enum Kind {
        case introduction
        case objective
        case howToComplete
        case examples

        var visualStyle: MissionStepVisualStyle {
            switch self {
            case .introduction:
                return MissionStepVisualStyle(
                    symbolName: "sparkles",
                    accent: UIColor(hex: 0x8E8CFF),
                    secondaryAccent: UIColor(hex: 0x0A84FF)
                )
            case .objective:
                return MissionStepVisualStyle(
                    symbolName: "target",
                    accent: UIColor(hex: 0x64D2FF),
                    secondaryAccent: UIColor(hex: 0x0A84FF)
                )
            case .howToComplete:
                return MissionStepVisualStyle(
                    symbolName: "figure.walk",
                    accent: UIColor(hex: 0x30D158),
                    secondaryAccent: UIColor(hex: 0x64D2FF)
                )
            case .examples:
                return MissionStepVisualStyle(
                    symbolName: "bubble.left.and.bubble.right.fill",
                    accent: UIColor(hex: 0xFF9F0A),
                    secondaryAccent: UIColor(hex: 0xFFD60A)
                )
            }
        }
    }

    let kind: Kind
    let eyebrow: String
    let title: String
    let body: String
    let examples: [String]
    let xpReward: Int?
}

struct MissionStepVisualStyle {
    let symbolName: String
    let accent: UIColor
    let secondaryAccent: UIColor

    var gradient: GradientOption {
        GradientOption(colors: [accent, secondaryAccent])
    }
}

final class TaskFlowView: UIView {
    private let progressLabel = ValereCaptionLabel()
    private let progressView: ProgressSegmentView
    private let contentContainer = UIView()
    private var currentStepView: UIView?
    private let totalSteps: Int

    init(totalSteps: Int) {
        self.totalSteps = totalSteps
        self.progressView = ProgressSegmentView(total: totalSteps)
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show(step: TaskFlowStep, index: Int, animated: Bool) {
        progressLabel.text = "\(index + 1)/\(totalSteps)"
        progressView.setProgress(index: index, gradient: step.kind.visualStyle.gradient, animated: animated)
        progressLabel.textColor = step.kind.visualStyle.accent

        let stepView: UIView = step.kind == .examples
            ? TaskExamplesStepView(step: step)
            : TaskFlowStepView(step: step)
        stepView.translatesAutoresizingMaskIntoConstraints = false

        guard animated, let previousStepView = currentStepView else {
            currentStepView?.removeFromSuperview()
            addStepView(stepView)
            currentStepView = stepView
            return
        }

        // Snapshot + remove the outgoing view immediately so it never coexists with the
        // incoming view under the same required top/bottom constraints on contentContainer
        // (two views both pinned exactly to the container's edges with different natural
        // heights over-constrains the layout and corrupts the whole screen).
        let previousFrame = previousStepView.frame
        let snapshot = previousStepView.snapshotView(afterScreenUpdates: false)
        previousStepView.removeFromSuperview()

        addStepView(stepView)
        currentStepView = stepView
        stepView.alpha = 0
        stepView.transform = CGAffineTransform(translationX: 18, y: 0).scaledBy(x: 0.98, y: 0.98)

        if let snapshot {
            snapshot.frame = previousFrame
            contentContainer.addSubview(snapshot)
        }

        UIView.animate(
            withDuration: Theme.Animation.medium,
            delay: 0,
            options: [.allowUserInteraction],
            animations: {
                snapshot?.alpha = 0
                snapshot?.transform = CGAffineTransform(translationX: -18, y: 0).scaledBy(x: 0.98, y: 0.98)
                stepView.alpha = 1
                stepView.transform = .identity
            },
            completion: { _ in
                snapshot?.removeFromSuperview()
            }
        )
    }

    private func addStepView(_ stepView: UIView) {
        contentContainer.addSubview(stepView)
        NSLayoutConstraint.activate([
            stepView.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            stepView.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            stepView.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            stepView.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor)
        ])
    }

    private func configure() {
        let rootStack = UIStackView()
        let progressStack = UIStackView()

        progressLabel.textColor = AppColors.secondaryText
        progressLabel.font = AppTypography.captionSemibold
        progressLabel.textAlignment = .right

        progressStack.axis = .horizontal
        progressStack.alignment = .center
        progressStack.spacing = Theme.Spacing.md
        progressStack.addArrangedSubview(progressView)
        progressStack.addArrangedSubview(progressLabel)

        rootStack.axis = .vertical
        rootStack.spacing = Theme.Spacing.xl
        rootStack.addArrangedSubview(progressStack)
        rootStack.addArrangedSubview(contentContainer)

        addSubview(rootStack)
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentContainer.heightAnchor.constraint(greaterThanOrEqualToConstant: 320)
        ])
    }
}

final class TaskFlowStepView: UIView {
    private let backgroundView = UIView()
    private let gradientLayer = CAGradientLayer()

    init(step: TaskFlowStep) {
        super.init(frame: .zero)
        configure(step: step)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = backgroundView.bounds
    }

    private func configure(step: TaskFlowStep) {
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        let style = step.kind.visualStyle

        backgroundColor = .clear
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.shadowColor = style.accent.cgColor
        layer.shadowOpacity = 0.16
        layer.shadowRadius = 24
        layer.shadowOffset = CGSize(width: 0, height: 16)

        backgroundView.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        backgroundView.layer.cornerRadius = 28
        backgroundView.layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = style.accent.withAlphaComponent(0.28).cgColor
        backgroundView.clipsToBounds = true

        gradientLayer.colors = [
            style.accent.withAlphaComponent(0.20).cgColor,
            UIColor.white.withAlphaComponent(0.035).cgColor,
            style.secondaryAccent.withAlphaComponent(0.10).cgColor
        ]
        gradientLayer.locations = [0, 0.48, 1]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        backgroundView.layer.insertSublayer(gradientLayer, at: 0)

        let stack = UIStackView()
        let iconView = makeStepIcon(symbolName: style.symbolName, accent: style.accent)
        let eyebrowLabel = ValereCaptionLabel()
        let titleLabel = ValereTitleLabel()
        let bodyLabel = ValereBodyLabel()
        let checklistItems = step.kind == .howToComplete ? separatedLines(from: step.body) : []
        let exampleItems = step.kind == .examples ? parsedExampleItems(from: step.examples, fallbackBody: step.body) : []
        let shouldRenderBodyAsChecklist = step.kind == .howToComplete && checklistItems.count > 1

        eyebrowLabel.text = step.eyebrow
        eyebrowLabel.textColor = style.accent
        eyebrowLabel.font = AppTypography.captionSemibold

        titleLabel.text = step.title
        titleLabel.font = step.kind == .introduction
            ? UIFont.systemFont(ofSize: 32, weight: .bold)
            : UIFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 0

        bodyLabel.attributedText = lineSpacedText(step.body, font: AppTypography.body)
        bodyLabel.textColor = AppColors.secondaryText
        bodyLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(eyebrowLabel)
        stack.addArrangedSubview(titleLabel)

        if shouldRenderBodyAsChecklist {
            stack.addArrangedSubview(makeChecklist(items: checklistItems, accent: style.accent))
        } else if step.kind == .examples {
            makeExampleRows(body: step.body, items: exampleItems, accent: style.accent).forEach {
                stack.addArrangedSubview($0)
            }
        } else {
            stack.addArrangedSubview(bodyLabel)
        }

        if let xpReward = step.xpReward {
            stack.addArrangedSubview(makeXPBadge(xpReward))
        }

        addSubview(backgroundView)
        backgroundView.addSubview(blurView)
        addSubview(stack)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        blurView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor),

            blurView.topAnchor.constraint(equalTo: backgroundView.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor),

            stack.topAnchor.constraint(equalTo: topAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -30)
        ])
    }

    private func makeStepIcon(symbolName: String, accent: UIColor) -> UIView {
        let container = UIView()
        let imageView = UIImageView(image: UIImage(systemName: symbolName))

        container.backgroundColor = accent.withAlphaComponent(0.13)
        container.layer.cornerRadius = 28
        container.layer.cornerCurve = .continuous
        container.layer.shadowColor = accent.cgColor
        container.layer.shadowOpacity = 0.32
        container.layer.shadowRadius = 18
        container.layer.shadowOffset = .zero
        container.translatesAutoresizingMaskIntoConstraints = false

        imageView.tintColor = accent
        imageView.contentMode = .scaleAspectFit
        container.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: 56),
            container.heightAnchor.constraint(equalToConstant: 56),
            imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 30),
            imageView.heightAnchor.constraint(equalToConstant: 30)
        ])

        return container
    }

    private func lineSpacedText(_ text: String, font: UIFont) -> NSAttributedString {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4
        paragraphStyle.lineBreakMode = .byWordWrapping
        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: AppColors.secondaryText,
                .paragraphStyle: paragraphStyle
            ]
        )
    }

    private func separatedLines(from text: String) -> [String] {
        normalizedExampleText(text)
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func parsedExampleItems(from examples: [String], fallbackBody: String) -> [String] {
        if examples.count > 1 {
            return examples
        }

        let lineItems = separatedLines(from: fallbackBody)
        if lineItems.count > 1 {
            return lineItems
        }

        let separatedItems = normalizedExampleText(fallbackBody)
            .components(separatedBy: CharacterSet(charactersIn: ",;•"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if separatedItems.count > 1 {
            return separatedItems
        }

        let sentenceItems = normalizedExampleText(fallbackBody)
            .components(separatedBy: ".")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { "\($0)." }

        return sentenceItems.count > 1 ? sentenceItems : []
    }

    private func normalizedExampleText(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\\\r\\\\n", with: "\n")
            .replacingOccurrences(of: "\\\\n", with: "\n")
            .replacingOccurrences(of: "\\\\r", with: "\n")
            .replacingOccurrences(of: "\\r\\n", with: "\n")
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "\\r", with: "\n")
            .replacingOccurrences(of: "//r//n", with: "\n")
            .replacingOccurrences(of: "//n", with: "\n")
            .replacingOccurrences(of: "//r", with: "\n")
            .replacingOccurrences(of: "/r/n", with: "\n")
            .replacingOccurrences(of: "/n", with: "\n")
            .replacingOccurrences(of: "/r", with: "\n")
    }

    private func makeChecklist(items: [String], accent: UIColor) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm

        items.forEach { item in
            stack.addArrangedSubview(ChecklistRow(text: item, accent: accent))
        }

        return stack
    }

    private func makeExampleRows(body: String, items: [String], accent: UIColor) -> [UIView] {
        let visibleItems: [String]
        if !items.isEmpty {
            visibleItems = items
        } else {
            let fallbackText = body.trimmingCharacters(in: .whitespacesAndNewlines)
            visibleItems = fallbackText.isEmpty ? ["No hay ejemplos definidos para esta misión."] : [fallbackText]
        }

        return visibleItems.map { item in
            let row = UIStackView()
            let chip = ExampleChip(text: item, accent: accent)

            row.axis = .horizontal
            row.alignment = .leading
            row.distribution = .fill
            row.addArrangedSubview(chip)

            return row
        }
    }

    private func makeXPBadge(_ xpReward: Int) -> UIView {
        let container = UIView()
        let pill = UIView()
        let iconView = UIImageView(image: UIImage(systemName: "sparkles"))
        let valueLabel = ValereCaptionLabel()
        let gradient = AppGradientPalette.randomGradient(seed: "xp-\(xpReward)")

        pill.backgroundColor = gradient.colors.first?.withAlphaComponent(0.12)
        pill.layer.cornerRadius = 18
        pill.layer.cornerCurve = .continuous
        pill.layer.borderWidth = 1
        pill.layer.borderColor = gradient.colors.first?.withAlphaComponent(0.35).cgColor

        iconView.tintColor = gradient.colors.first
        iconView.contentMode = .scaleAspectFit

        valueLabel.text = "+\(xpReward) XP"
        valueLabel.textColor = gradient.colors.first
        valueLabel.font = AppTypography.captionSemibold

        pill.addSubview(iconView)
        pill.addSubview(valueLabel)
        container.addSubview(pill)

        pill.translatesAutoresizingMaskIntoConstraints = false
        iconView.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pill.topAnchor.constraint(equalTo: container.topAnchor),
            pill.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            pill.bottomAnchor.constraint(equalTo: container.bottomAnchor),

            iconView.leadingAnchor.constraint(equalTo: pill.leadingAnchor, constant: Theme.Spacing.sm),
            iconView.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),

            valueLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: Theme.Spacing.xs),
            valueLabel.trailingAnchor.constraint(equalTo: pill.trailingAnchor, constant: -Theme.Spacing.sm),
            valueLabel.centerYAnchor.constraint(equalTo: pill.centerYAnchor),

            pill.heightAnchor.constraint(equalToConstant: 36)
        ])

        return container
    }

}

private final class TaskExamplesStepView: UIView {
    private let step: TaskFlowStep
    private let backgroundView = UIView()
    private let gradientLayer = CAGradientLayer()

    init(step: TaskFlowStep) {
        self.step = step
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = backgroundView.bounds
    }

    private func configure() {
        let style = step.kind.visualStyle
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        let stack = UIStackView()
        let iconView = makeIcon(style: style)
        let eyebrowLabel = ValereCaptionLabel()
        let titleLabel = ValereTitleLabel()
        let examplesStack = UIStackView()
        let exampleItems = parseExamples()

        backgroundColor = .clear
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = style.accent.withAlphaComponent(0.28).cgColor
        layer.shadowColor = style.accent.cgColor
        layer.shadowOpacity = 0.16
        layer.shadowRadius = 24
        layer.shadowOffset = CGSize(width: 0, height: 16)

        backgroundView.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        backgroundView.layer.cornerRadius = 28
        backgroundView.layer.cornerCurve = .continuous
        backgroundView.clipsToBounds = true

        gradientLayer.colors = [
            style.accent.withAlphaComponent(0.20).cgColor,
            UIColor.white.withAlphaComponent(0.035).cgColor,
            style.secondaryAccent.withAlphaComponent(0.10).cgColor
        ]
        gradientLayer.locations = [0, 0.48, 1]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        backgroundView.layer.insertSublayer(gradientLayer, at: 0)

        eyebrowLabel.text = step.eyebrow
        eyebrowLabel.textColor = style.accent
        eyebrowLabel.font = AppTypography.captionSemibold

        titleLabel.text = step.title
        titleLabel.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 0

        examplesStack.axis = .vertical
        examplesStack.alignment = .leading
        examplesStack.spacing = Theme.Spacing.sm

        if exampleItems.count > 1 {
            exampleItems.forEach { item in
                examplesStack.addArrangedSubview(makePill(text: item, accent: style.accent))
            }
        } else {
            let label = ValereBodyLabel()
            label.text = exampleItems.first ?? "No hay ejemplos definidos para esta misión."
            label.textColor = AppColors.secondaryText
            label.numberOfLines = 0
            examplesStack.addArrangedSubview(label)
        }

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(eyebrowLabel)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(examplesStack)

        addSubview(backgroundView)
        backgroundView.addSubview(blurView)
        addSubview(stack)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        blurView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor),

            blurView.topAnchor.constraint(equalTo: backgroundView.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor),

            stack.topAnchor.constraint(equalTo: topAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -30)
        ])
    }

    private func makeIcon(style: MissionStepVisualStyle) -> UIView {
        let container = UIView()
        let imageView = UIImageView(image: UIImage(systemName: style.symbolName))

        container.backgroundColor = style.accent.withAlphaComponent(0.13)
        container.layer.cornerRadius = 28
        container.layer.cornerCurve = .continuous
        container.layer.shadowColor = style.accent.cgColor
        container.layer.shadowOpacity = 0.32
        container.layer.shadowRadius = 18
        container.layer.shadowOffset = .zero
        container.translatesAutoresizingMaskIntoConstraints = false

        imageView.tintColor = style.accent
        imageView.contentMode = .scaleAspectFit
        container.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: 56),
            container.heightAnchor.constraint(equalToConstant: 56),
            imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 30),
            imageView.heightAnchor.constraint(equalToConstant: 30)
        ])

        return container
    }

    private func makePill(text: String, accent: UIColor) -> UIButton {
        var configuration = UIButton.Configuration.plain()
        configuration.title = text
        configuration.baseForegroundColor = accent
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 14, bottom: 9, trailing: 14)

        let button = UIButton(configuration: configuration)
        button.titleLabel?.font = AppTypography.captionSemibold
        button.titleLabel?.numberOfLines = 0
        button.backgroundColor = accent.withAlphaComponent(0.10)
        button.layer.cornerRadius = 18
        button.layer.cornerCurve = .continuous
        button.layer.borderWidth = 1
        button.layer.borderColor = accent.withAlphaComponent(0.34).cgColor
        button.isUserInteractionEnabled = false
        return button
    }

    private func parseExamples() -> [String] {
        let candidates = step.examples.isEmpty ? [step.body] : step.examples
        let rawText = candidates.joined(separator: "\n")
        let normalized = normalize(rawText)
        let separators = CharacterSet.newlines.union(CharacterSet(charactersIn: ",;•"))

        let items = normalized
            .components(separatedBy: separators)
            .map { item in
                item
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "-–—"))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }

        if !items.isEmpty {
            return items
        }

        let fallback = normalized.trimmingCharacters(in: .whitespacesAndNewlines)
        return fallback.isEmpty ? [] : [fallback]
    }

    private func normalize(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\\\r\\\\n", with: "\n")
            .replacingOccurrences(of: "\\\\n", with: "\n")
            .replacingOccurrences(of: "\\\\r", with: "\n")
            .replacingOccurrences(of: "\\r\\n", with: "\n")
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "\\r", with: "\n")
            .replacingOccurrences(of: "//r//n", with: "\n")
            .replacingOccurrences(of: "//n", with: "\n")
            .replacingOccurrences(of: "//r", with: "\n")
            .replacingOccurrences(of: "/r/n", with: "\n")
            .replacingOccurrences(of: "/n", with: "\n")
            .replacingOccurrences(of: "/r", with: "\n")
    }
}

private final class ChecklistRow: UIView {
    init(text: String, accent: UIColor) {
        super.init(frame: .zero)

        let imageView = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        let label = ValereBodyLabel()
        let stack = UIStackView()

        imageView.tintColor = accent
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        label.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: AppTypography.body,
                .foregroundColor: AppColors.secondaryText
            ]
        )
        label.numberOfLines = 0

        stack.axis = .horizontal
        stack.alignment = .top
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(label)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 18),
            imageView.heightAnchor.constraint(equalToConstant: 18),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class MissionAmbientBackgroundView: UIView {
    private let topLayer = CAGradientLayer()
    private let bottomLayer = CAGradientLayer()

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
        topLayer.frame = CGRect(x: -bounds.width * 0.18, y: 0, width: bounds.width * 1.36, height: bounds.height * 0.48)
        bottomLayer.frame = CGRect(x: -bounds.width * 0.10, y: bounds.height * 0.48, width: bounds.width * 1.2, height: bounds.height * 0.45)
    }

    func startAnimating() {
        animate(layer: topLayer, keyPath: "opacity", from: 0.52, to: 0.28, duration: 4.8)
        animate(layer: bottomLayer, keyPath: "opacity", from: 0.18, to: 0.34, duration: 5.6)
    }

    private func configure() {
        isUserInteractionEnabled = false
        backgroundColor = AppColors.background

        topLayer.colors = [
            UIColor(hex: 0x0A84FF).withAlphaComponent(0.26).cgColor,
            UIColor(hex: 0xBF5AF2).withAlphaComponent(0.12).cgColor,
            UIColor.clear.cgColor
        ]
        topLayer.locations = [0, 0.38, 1]
        topLayer.startPoint = CGPoint(x: 0.1, y: 0)
        topLayer.endPoint = CGPoint(x: 0.9, y: 1)
        topLayer.opacity = 0.4

        bottomLayer.colors = [
            UIColor.clear.cgColor,
            UIColor(hex: 0x30D158).withAlphaComponent(0.10).cgColor,
            UIColor(hex: 0xFF9F0A).withAlphaComponent(0.08).cgColor
        ]
        bottomLayer.locations = [0, 0.58, 1]
        bottomLayer.startPoint = CGPoint(x: 0, y: 0)
        bottomLayer.endPoint = CGPoint(x: 1, y: 1)
        bottomLayer.opacity = 0.22

        layer.addSublayer(topLayer)
        layer.addSublayer(bottomLayer)
    }

    private func animate(layer: CALayer, keyPath: String, from: Float, to: Float, duration: TimeInterval) {
        let animation = CABasicAnimation(keyPath: keyPath)
        animation.fromValue = from
        animation.toValue = to
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(animation, forKey: keyPath)
    }
}

private final class BulletRow: UIView {
    init(text: String) {
        super.init(frame: .zero)

        let dot = UIView()
        let label = ValereBodyLabel()
        let stack = UIStackView()

        dot.backgroundColor = Theme.Colors.primaryAccent
        dot.layer.cornerRadius = 3
        dot.translatesAutoresizingMaskIntoConstraints = false

        label.text = text
        label.textColor = Theme.Colors.secondaryText
        label.numberOfLines = 0

        stack.axis = .horizontal
        stack.alignment = .firstBaseline
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(dot)
        stack.addArrangedSubview(label)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            dot.widthAnchor.constraint(equalToConstant: 6),
            dot.heightAnchor.constraint(equalToConstant: 6),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
