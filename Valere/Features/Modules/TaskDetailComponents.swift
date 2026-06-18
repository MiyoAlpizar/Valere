//
//  TaskDetailComponents.swift
//  Valere
//
//  Created by Codex on 17/06/26.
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
    init(text: String) {
        super.init(frame: .zero)
        self.text = text
        let gradient = AppGradientPalette.randomGradient(seed: text)
        font = AppTypography.captionSemibold
        textColor = gradient.colors.first
        textAlignment = .center
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = Theme.Radius.pill
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = gradient.colors.first?.withAlphaComponent(0.32).cgColor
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
            gradientLayer.opacity = isHighlighted ? 0.82 : 1
        }
    }

    override var isEnabled: Bool {
        didSet {
            gradientLayer.opacity = isEnabled ? 1 : 0.35
        }
    }

    override func configureBaseStyle() {
        super.configureBaseStyle()
        backgroundColor = .clear
        setTitleColor(.white, for: .normal)
        setTitleColor(UIColor.white.withAlphaComponent(0.72), for: .highlighted)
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
    }

    let kind: Kind
    let eyebrow: String
    let title: String
    let body: String
    let examples: [String]
    let xpReward: Int?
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
        progressView.setProgress(index: index, gradient: AppGradientPalette.randomGradient(seed: step.title), animated: animated)

        let stepView = TaskFlowStepView(step: step)
        stepView.translatesAutoresizingMaskIntoConstraints = false

        let update = {
            self.currentStepView?.removeFromSuperview()
            self.contentContainer.addSubview(stepView)
            NSLayoutConstraint.activate([
                stepView.topAnchor.constraint(equalTo: self.contentContainer.topAnchor),
                stepView.leadingAnchor.constraint(equalTo: self.contentContainer.leadingAnchor),
                stepView.trailingAnchor.constraint(equalTo: self.contentContainer.trailingAnchor),
                stepView.bottomAnchor.constraint(equalTo: self.contentContainer.bottomAnchor)
            ])
            self.currentStepView = stepView
        }

        guard animated, let currentStepView else {
            update()
            return
        }

        UIView.transition(
            from: currentStepView,
            to: stepView,
            duration: Theme.Animation.medium,
            options: [.transitionCrossDissolve, .showHideTransitionViews, .allowUserInteraction]
        ) { _ in
            currentStepView.removeFromSuperview()
            self.contentContainer.addSubview(stepView)
            NSLayoutConstraint.activate([
                stepView.topAnchor.constraint(equalTo: self.contentContainer.topAnchor),
                stepView.leadingAnchor.constraint(equalTo: self.contentContainer.leadingAnchor),
                stepView.trailingAnchor.constraint(equalTo: self.contentContainer.trailingAnchor),
                stepView.bottomAnchor.constraint(equalTo: self.contentContainer.bottomAnchor)
            ])
            self.currentStepView = stepView
        }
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
            contentContainer.heightAnchor.constraint(greaterThanOrEqualToConstant: 380)
        ])
    }
}

final class TaskFlowStepView: UIView {
    init(step: TaskFlowStep) {
        super.init(frame: .zero)
        configure(step: step)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(step: TaskFlowStep) {
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        backgroundColor = UIColor.white.withAlphaComponent(0.04)
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        clipsToBounds = true

        let stack = UIStackView()
        let eyebrowLabel = ValereCaptionLabel()
        let titleLabel = ValereTitleLabel()
        let bodyLabel = ValereBodyLabel()
        let gradient = AppGradientPalette.randomGradient(seed: step.title)

        eyebrowLabel.text = step.eyebrow
        eyebrowLabel.textColor = gradient.colors.first
        eyebrowLabel.font = AppTypography.captionSemibold

        titleLabel.text = step.title
        titleLabel.font = step.kind == .introduction ? AppTypography.title1 : AppTypography.title2
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 0

        bodyLabel.text = step.body
        bodyLabel.font = AppTypography.body
        bodyLabel.textColor = AppColors.secondaryText
        bodyLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.lg
        stack.addArrangedSubview(eyebrowLabel)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(bodyLabel)

        if let xpReward = step.xpReward {
            stack.addArrangedSubview(makeXPBadge(xpReward))
        }

        if !step.examples.isEmpty {
            stack.addArrangedSubview(makeExamplesWrap(step.examples))
        }

        addSubview(blurView)
        addSubview(stack)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.xl),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -Theme.Spacing.xl)
        ])
    }

    private func makeXPBadge(_ xpReward: Int) -> UIView {
        let label = GradientBadge(
            text: "+\(xpReward) XP",
            gradient: AppGradientPalette.randomGradient(seed: "xp-\(xpReward)")
        )
        NSLayoutConstraint.activate([
            label.heightAnchor.constraint(equalToConstant: 34),
            label.widthAnchor.constraint(greaterThanOrEqualToConstant: 88)
        ])
        return label
    }

    private func makeExamplesWrap(_ examples: [String]) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm

        examples.forEach { example in
            let chip = ExampleChip(text: example)
            stack.addArrangedSubview(chip)
        }

        return stack
    }
}

final class TaskCompletionFeedbackView: UIView, UITextViewDelegate {
    var onValidationChange: ((Bool) -> Void)?

    private let greetingField = UITextField()
    private let conversationsField = UITextField()
    private let beforeTextView = UITextView()
    private let afterTextView = UITextView()
    private let learningTextView = UITextView()
    private let requirementLabel = ValereCaptionLabel()
    private let minimumCharacters: Int

    init(minimumCharacters: Int) {
        self.minimumCharacters = minimumCharacters
        super.init(frame: .zero)
        configure()
        updateValidation()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isValid: Bool {
        feedbackCharacterCount >= minimumCharacters
    }

    private var feedbackCharacterCount: Int {
        [
            greetingField.text,
            conversationsField.text,
            beforeTextView.text,
            afterTextView.text,
            learningTextView.text
        ]
            .compactMap { $0 }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .count
    }

    private func configure() {
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        backgroundColor = UIColor.white.withAlphaComponent(0.04)
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        clipsToBounds = true

        let stack = UIStackView()
        let eyebrowLabel = ValereCaptionLabel()
        let titleLabel = ValereTitleLabel()
        let bodyLabel = ValereBodyLabel()
        let gradient = AppGradientPalette.randomGradient(seed: "registro-diario")

        eyebrowLabel.text = "Registro diario"
        eyebrowLabel.textColor = gradient.colors.first
        eyebrowLabel.font = AppTypography.captionSemibold

        titleLabel.text = "Antes de completar"
        titleLabel.font = AppTypography.title2
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 0

        bodyLabel.text = "Cierra la misión con una reflexión breve. No tiene que ser perfecta, sólo honesta."
        bodyLabel.font = AppTypography.body
        bodyLabel.textColor = AppColors.secondaryText
        bodyLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(eyebrowLabel)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(bodyLabel)
        stack.addArrangedSubview(makeField(title: "¿Cuántas personas saludé?", field: greetingField))
        stack.addArrangedSubview(makeField(title: "¿Cuántas conversaciones inicié?", field: conversationsField))
        stack.addArrangedSubview(makeTextView(title: "¿Qué sentí antes?", textView: beforeTextView))
        stack.addArrangedSubview(makeTextView(title: "¿Qué sentí después?", textView: afterTextView))
        stack.addArrangedSubview(makeTextView(title: "¿Qué aprendí hoy?", textView: learningTextView))

        requirementLabel.textColor = AppColors.secondaryText
        requirementLabel.numberOfLines = 0
        stack.addArrangedSubview(requirementLabel)

        addSubview(blurView)
        addSubview(stack)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.lg),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.lg)
        ])
    }

    private func makeField(title: String, field: UITextField) -> UIView {
        let stack = UIStackView()
        let label = ValereCaptionLabel()

        label.text = title
        label.textColor = AppColors.secondaryText
        label.font = AppTypography.captionSemibold

        field.keyboardType = .numberPad
        field.textColor = AppColors.primaryText
        field.tintColor = .white
        field.font = AppTypography.body
        field.keyboardAppearance = .dark
        field.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        field.layer.cornerRadius = 18
        field.layer.cornerCurve = .continuous
        field.layer.borderWidth = 1
        field.layer.borderColor = AppColors.separator.cgColor
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: Theme.Spacing.md, height: 1))
        field.leftViewMode = .always
        field.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        field.heightAnchor.constraint(equalToConstant: 52).isActive = true

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(field)
        return stack
    }

    private func makeTextView(title: String, textView: UITextView) -> UIView {
        let stack = UIStackView()
        let label = ValereCaptionLabel()

        label.text = title
        label.textColor = AppColors.secondaryText
        label.font = AppTypography.captionSemibold

        textView.delegate = self
        textView.textColor = AppColors.primaryText
        textView.tintColor = .white
        textView.font = AppTypography.body
        textView.keyboardAppearance = .dark
        textView.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        textView.layer.cornerRadius = 18
        textView.layer.cornerCurve = .continuous
        textView.layer.borderWidth = 1
        textView.layer.borderColor = AppColors.separator.cgColor
        textView.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        textView.heightAnchor.constraint(equalToConstant: 104).isActive = true

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(textView)
        return stack
    }

    func textViewDidChange(_ textView: UITextView) {
        updateValidation()
    }

    @objc private func textDidChange() {
        updateValidation()
    }

    private func updateValidation() {
        let count = feedbackCharacterCount
        requirementLabel.text = "Mínimo \(minimumCharacters) caracteres · \(count)/\(minimumCharacters)"
        requirementLabel.textColor = isValid ? AppColors.success : AppColors.secondaryText
        onValidationChange?(isValid)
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
