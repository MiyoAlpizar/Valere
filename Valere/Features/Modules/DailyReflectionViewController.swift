//
//  DailyReflectionViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

enum DailyReflectionMode {
    case completion
    case summary
}

final class DailyReflectionViewController: BaseViewController {
    var onCompleted: (() -> Void)?

    private let task: ModuleTask
    private let userID: UUID
    private let mode: DailyReflectionMode
    private let fetchQuestionsUseCase: FetchTaskReflectionQuestionsUseCase
    private let fetchAnswersUseCase: FetchTaskReflectionAnswersUseCase?
    private let saveAnswersUseCase: SaveTaskReflectionAnswersUseCase
    private let completeTaskUseCase: CompleteTaskUseCase

    private let ambientBackgroundView = MissionAmbientBackgroundView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let loadingView = ValereLoadingView()
    private let footerContainer = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let completeButton = GradientPrimaryButton(
        title: "Completar misión",
        symbolName: "checkmark",
        gradient: GradientOption(colors: [UIColor(hex: 0x0A84FF), UIColor(hex: 0xBF5AF2)])
    )

    private var questionViews: [ReflectionQuestionView] = []
    private var responses: [UUID: ReflectionAnswerValue] = [:]
    private var questions: [TaskReflectionQuestion] = []
    private var savedAnswersByQuestionID: [UUID: ReflectionAnswerValue] = [:]
    private var isSubmitting = false

    init(
        task: ModuleTask,
        userID: UUID,
        mode: DailyReflectionMode = .completion,
        fetchQuestionsUseCase: FetchTaskReflectionQuestionsUseCase,
        fetchAnswersUseCase: FetchTaskReflectionAnswersUseCase? = nil,
        saveAnswersUseCase: SaveTaskReflectionAnswersUseCase,
        completeTaskUseCase: CompleteTaskUseCase
    ) {
        self.task = task
        self.userID = userID
        self.mode = mode
        self.fetchQuestionsUseCase = fetchQuestionsUseCase
        self.fetchAnswersUseCase = fetchAnswersUseCase
        self.saveAnswersUseCase = saveAnswersUseCase
        self.completeTaskUseCase = completeTaskUseCase
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(ambientBackgroundView)
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        view.addSubview(loadingView)
        view.addSubview(footerContainer)
        footerContainer.contentView.addSubview(completeButton)
    }

    override func setupLayout() {
        ambientBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        footerContainer.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            ambientBackgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            ambientBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ambientBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ambientBackgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerContainer.topAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.lg),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.lg),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xxl),

            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            footerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.Spacing.md),
            footerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.Spacing.md),
            footerContainer.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -Theme.Spacing.sm),

            completeButton.topAnchor.constraint(equalTo: footerContainer.contentView.topAnchor, constant: Theme.Spacing.sm),
            completeButton.leadingAnchor.constraint(equalTo: footerContainer.contentView.leadingAnchor, constant: Theme.Spacing.sm),
            completeButton.trailingAnchor.constraint(equalTo: footerContainer.contentView.trailingAnchor, constant: -Theme.Spacing.sm),
            completeButton.bottomAnchor.constraint(equalTo: footerContainer.contentView.bottomAnchor, constant: -Theme.Spacing.sm)
        ])
    }

    override func setupStyle() {
        title = mode == .summary ? "Resumen" : "Reflexión"
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = AppColors.background

        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.lg

        footerContainer.layer.cornerRadius = 32
        footerContainer.layer.cornerCurve = .continuous
        footerContainer.clipsToBounds = true
        footerContainer.layer.borderWidth = 1
        footerContainer.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor

        completeButton.isEnabled = mode == .summary
        if mode == .summary {
            completeButton.title = "Cerrar"
        }
        ambientBackgroundView.startAnimating()

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    override func bindViewModel() {
        completeButton.addTarget(self, action: #selector(didTapComplete), for: .touchUpInside)
        loadQuestions()
    }

    private func loadQuestions() {
        setLoading(true)

        Task { [weak self] in
            guard let self else { return }

            do {
                let questions = try await fetchQuestionsUseCase.execute(task: task)
                let answers: [UserTaskReflectionAnswerDTO]
                if mode == .summary, let fetchAnswersUseCase {
                    answers = try await fetchAnswersUseCase.execute(
                        userID: userID,
                        moduleID: task.moduleID,
                        taskID: task.id
                    )
                } else {
                    answers = []
                }

                await MainActor.run {
                    self.render(questions, answers: answers)
                }
            } catch {
                await MainActor.run {
                    self.renderError(error)
                }
            }
        }
    }

    private func setLoading(_ isLoading: Bool) {
        if isLoading {
            loadingView.startAnimating()
        } else {
            loadingView.stopAnimating()
        }

        scrollView.isHidden = isLoading
        footerContainer.isHidden = isLoading
        completeButton.isEnabled = mode == .summary ? !isLoading : false
    }

    private func render(_ questions: [TaskReflectionQuestion], answers: [UserTaskReflectionAnswerDTO]) {
        setLoading(false)
        clearContent()
        responses.removeAll()
        self.questions = questions
        savedAnswersByQuestionID = Dictionary(uniqueKeysWithValues: answers.map { ($0.questionId, $0.answer) })

        contentStack.addArrangedSubview(makeReflectionCard(for: questions))
        if mode == .completion {
            validateInputs()
        }
        scrollView.setContentOffset(.zero, animated: false)
    }

    private func renderError(_ error: Error) {
        setLoading(false)
        footerContainer.isHidden = true
        clearContent()

        contentStack.addArrangedSubview(
            makeMessageCard(
                title: "No se pudo cargar",
                subtitle: RepositoryError.map(error).localizedDescription,
                symbolName: "wifi.exclamationmark",
                actionTitle: "Reintentar",
                action: #selector(didTapRetry)
            )
        )
    }

    private func clearContent() {
        questionViews.removeAll()
        contentStack.arrangedSubviews.forEach { view in
            contentStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    private func makeReflectionCard(for questions: [TaskReflectionQuestion]) -> UIView {
        let accent = UIColor(hex: 0xFFD60A)
        let card = ReflectionPremiumCardView(accent: accent)
        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        let stack = UIStackView()
        let iconView = UIImageView(image: UIImage(systemName: "square.and.pencil"))
        let eyebrowLabel = ValereCaptionLabel()
        let titleLabel = ValereTitleLabel()
        let bodyLabel = ValereBodyLabel()

        eyebrowLabel.text = mode == .summary ? "Resumen enviado" : "Registro diario"
        eyebrowLabel.textColor = accent
        eyebrowLabel.font = AppTypography.captionSemibold
        eyebrowLabel.adjustsFontForContentSizeCategory = true

        iconView.tintColor = accent
        iconView.contentMode = .scaleAspectFit
        iconView.backgroundColor = accent.withAlphaComponent(0.13)
        iconView.layer.cornerRadius = 30
        iconView.layer.cornerCurve = .continuous
        iconView.layer.shadowColor = accent.cgColor
        iconView.layer.shadowOpacity = 0.28
        iconView.layer.shadowRadius = 16
        iconView.layer.shadowOffset = .zero
        iconView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text = mode == .summary ? task.title : "Antes de completar"
        titleLabel.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontForContentSizeCategory = true

        bodyLabel.attributedText = lineSpacedText(
            mode == .summary
            ? "Estas son las respuestas que guardaste al completar esta misión."
            : "Cierra la misión con una reflexión breve. No tiene que ser perfecta, sólo honesta."
        )
        bodyLabel.font = AppTypography.body
        bodyLabel.textColor = AppColors.secondaryText
        bodyLabel.numberOfLines = 0
        bodyLabel.adjustsFontForContentSizeCategory = true

        blurView.layer.cornerRadius = 28
        blurView.layer.cornerCurve = .continuous
        blurView.clipsToBounds = true

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.lg
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(eyebrowLabel)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(bodyLabel)

        if questions.isEmpty {
            stack.addArrangedSubview(
                makeInlineEmptyState(
                    title: "No hay preguntas de reflexión para esta misión.",
                    symbolName: "doc.text.magnifyingglass"
                )
            )
        } else {
            questions.forEach { question in
                if mode == .summary {
                    let answerView = ReflectionAnswerSummaryView(
                        question: question.question,
                        answer: savedAnswersByQuestionID[question.id]
                    )
                    stack.addArrangedSubview(answerView)
                } else {
                    let questionView = ReflectionQuestionView(question: question)
                    questionView.onChange = { [weak self] questionID, value in
                        if let value {
                            self?.responses[questionID] = value
                        } else {
                            self?.responses.removeValue(forKey: questionID)
                        }
                        self?.validateInputs()
                    }
                    questionViews.append(questionView)
                    stack.addArrangedSubview(questionView)
                }
            }
        }

        card.addSubview(blurView)
        card.addSubview(stack)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 60),
            iconView.heightAnchor.constraint(equalToConstant: 60),

            blurView.topAnchor.constraint(equalTo: card.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: card.bottomAnchor),

            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Theme.Spacing.lg),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Theme.Spacing.lg),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -30)
        ])

        return card
    }

    private func lineSpacedText(_ text: String) -> NSAttributedString {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4
        return NSAttributedString(
            string: text,
            attributes: [
                .font: AppTypography.body,
                .foregroundColor: AppColors.secondaryText,
                .paragraphStyle: paragraphStyle
            ]
        )
    }

    private func makeInlineEmptyState(title: String, symbolName: String) -> UIView {
        let stack = UIStackView()
        let imageView = UIImageView(image: UIImage(systemName: symbolName))
        let label = ValereBodyLabel()

        imageView.tintColor = AppColors.tertiaryText
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        label.text = title
        label.textColor = AppColors.secondaryText
        label.numberOfLines = 0
        label.textAlignment = .center

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(label)

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 32),
            imageView.heightAnchor.constraint(equalToConstant: 32)
        ])

        return stack
    }

    private func makeMessageCard(
        title: String,
        subtitle: String,
        symbolName: String,
        actionTitle: String,
        action: Selector
    ) -> UIView {
        let stack = UIStackView()
        let emptyState = AppEmptyState(title: title, subtitle: subtitle, symbolName: symbolName)
        let retryButton = GlassSecondaryButton(title: actionTitle)

        retryButton.addTarget(self, action: action, for: .touchUpInside)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(emptyState)
        stack.addArrangedSubview(retryButton)
        return stack
    }

    private func validateInputs() {
        completeButton.isEnabled = !isSubmitting && questionViews.allSatisfy(\.isValid)
    }

    private func makeAnswerDTOs() -> [UserTaskReflectionAnswerUpsertDTO] {
        questions.compactMap { question in
            guard let answer = responses[question.id] else { return nil }

            return UserTaskReflectionAnswerUpsertDTO(
                userId: userID,
                moduleId: task.moduleID,
                taskId: task.id,
                questionId: question.id,
                answer: answer,
                characterCount: answer.characterCount
            )
        }
    }

    @objc private func didTapComplete() {
        if mode == .summary {
            navigationController?.popViewController(animated: true)
            return
        }

        guard mode == .completion, !isSubmitting, questionViews.allSatisfy(\.isValid) else { return }

        dismissKeyboard()
        isSubmitting = true
        completeButton.isEnabled = false
        completeButton.title = "Guardando..."
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        let answerDTOs = makeAnswerDTOs()

        Task { [weak self] in
            guard let self else { return }

            do {
                try await saveAnswersUseCase.execute(answerDTOs)
                try await completeTaskUseCase.execute(userID: userID, taskID: task.id)
                await MainActor.run {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    self.onCompleted?()
                }
            } catch {
                await MainActor.run {
                    self.isSubmitting = false
                    self.completeButton.title = "Completar misión"
                    self.validateInputs()
                    self.presentError(error)
                }
            }
        }
    }

    @objc private func didTapRetry() {
        loadQuestions()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func presentError(_ error: Error) {
        let repositoryError = RepositoryError.map(error)
        let title: String
        switch repositoryError {
        case .authenticationRequired:
            title = "Inicia sesión"
        case .premiumAccessRequired:
            title = "Suscripción requerida"
        case .subscriptionStatusLoading:
            title = "Verificando suscripción"
        case .subscriptionStatusUnavailable:
            title = "No se pudo verificar"
        default:
            title = "No se pudo completar"
        }
        let alert = UIAlertController(
            title: title,
            message: repositoryError.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Entendido", style: .default))
        present(alert, animated: true)
    }
}

private final class ReflectionAnswerSummaryView: UIView {
    init(question: String, answer: ReflectionAnswerValue?) {
        super.init(frame: .zero)
        configure(question: question, answer: answer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure(question: String, answer: ReflectionAnswerValue?) {
        let stack = UIStackView()
        let questionLabel = ValereCaptionLabel()
        let answerLabel = ValereBodyLabel()

        backgroundColor = UIColor.white.withAlphaComponent(0.055)
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor

        questionLabel.text = question
        questionLabel.textColor = AppColors.primaryText
        questionLabel.font = AppTypography.captionSemibold
        questionLabel.numberOfLines = 0

        answerLabel.text = answer?.displayText ?? "Sin respuesta guardada"
        answerLabel.textColor = answer == nil ? AppColors.tertiaryText : AppColors.secondaryText
        answerLabel.font = AppTypography.body
        answerLabel.numberOfLines = 0

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(questionLabel)
        stack.addArrangedSubview(answerLabel)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.md),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.md),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])
    }
}

private extension ReflectionAnswerValue {
    var displayText: String {
        switch self {
        case .string(let value):
            return value
        case .number(let value):
            if value.rounded() == value {
                return "\(Int(value))"
            }
            return "\(value)"
        case .boolean(let value):
            return value ? "Sí" : "No"
        case .strings(let values):
            return values.joined(separator: ", ")
        }
    }
}

private final class ReflectionPremiumCardView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let accent: UIColor

    init(accent: UIColor) {
        self.accent = accent
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = 28
    }

    private func configure() {
        backgroundColor = UIColor.white.withAlphaComponent(0.04)
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = accent.withAlphaComponent(0.26).cgColor
        layer.shadowColor = accent.cgColor
        layer.shadowOpacity = 0.14
        layer.shadowRadius = 24
        layer.shadowOffset = CGSize(width: 0, height: 14)
        clipsToBounds = false

        gradientLayer.colors = [
            accent.withAlphaComponent(0.18).cgColor,
            UIColor.white.withAlphaComponent(0.035).cgColor,
            UIColor(hex: 0xFF9F0A).withAlphaComponent(0.08).cgColor
        ]
        gradientLayer.locations = [0, 0.52, 1]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.masksToBounds = true
        layer.insertSublayer(gradientLayer, at: 0)
    }
}

private final class ReflectionQuestionView: UIView {
    var onChange: ((UUID, ReflectionAnswerValue?) -> Void)?

    private let question: TaskReflectionQuestion
    private var questionInputView: ReflectionQuestionInput?

    init(question: TaskReflectionQuestion) {
        self.question = question
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isValid: Bool {
        guard let questionInputView else { return !question.isRequired }
        return questionInputView.isValid(required: question.isRequired)
    }

    private func configure() {
        let stack = UIStackView()
        let label = ValereCaptionLabel()
        let accent = UIColor(hex: 0xFFD60A)

        backgroundColor = UIColor.white.withAlphaComponent(0.055)
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor

        label.attributedText = questionTitle()
        label.textColor = AppColors.primaryText
        label.font = AppTypography.captionSemibold
        label.numberOfLines = 0

        let input = makeInputView()
        input.onChange = { [weak self] value in
            guard let self else { return }
            self.onChange?(self.question.id, value)
        }
        self.questionInputView = input

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(input)

        if let helperText = question.helperText?.trimmingCharacters(in: .whitespacesAndNewlines), !helperText.isEmpty {
            let helperLabel = ValereCaptionLabel()
            helperLabel.text = helperText
            helperLabel.textColor = accent.withAlphaComponent(0.78)
            helperLabel.numberOfLines = 0
            stack.addArrangedSubview(helperLabel)
        }

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.Spacing.md),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.Spacing.md),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.Spacing.md),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.Spacing.md)
        ])
    }

    private func questionTitle() -> NSAttributedString {
        let title = NSMutableAttributedString(
            string: question.question,
            attributes: [
                .font: AppTypography.captionSemibold,
                .foregroundColor: AppColors.primaryText
            ]
        )

        if question.isRequired {
            title.append(
                NSAttributedString(
                    string: " *",
                    attributes: [
                        .font: AppTypography.captionSemibold,
                        .foregroundColor: AppGradientPalette.randomGradient(seed: question.question).colors.first ?? AppColors.primaryText
                    ]
                )
            )
        }

        return title
    }

    private func makeInputView() -> ReflectionQuestionInput {
        switch question.type {
        case .number:
            return ReflectionNumberInput(question: question)
        case .text:
            return ReflectionTextInput(question: question)
        case .textarea:
            return ReflectionTextArea(question: question)
        case .boolean:
            return ReflectionBooleanInput(question: question)
        case .singleChoice:
            return ReflectionSingleChoiceInput(question: question)
        case .multipleChoice:
            return ReflectionMultipleChoiceInput(question: question)
        }
    }
}

private class ReflectionQuestionInput: UIView {
    var onChange: ((ReflectionAnswerValue?) -> Void)?

    func isValid(required: Bool) -> Bool {
        !required
    }

    func normalizedText(_ text: String?) -> String {
        text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}

private class ReflectionTextInput: ReflectionQuestionInput, UITextFieldDelegate {
    private let question: TaskReflectionQuestion
    private let textField = UITextField()

    init(question: TaskReflectionQuestion) {
        self.question = question
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        let value = normalizedText(textField.text)
        guard required || !value.isEmpty else { return true }
        guard !value.isEmpty else { return false }
        if value.count < question.minimumCharacters { return false }
        if let maximumCharacters = question.maximumCharacters, value.count > maximumCharacters { return false }
        return true
    }

    private func configure() {
        configureBaseTextField(textField)
        textField.placeholder = question.placeholder
        applyStyledPlaceholder(to: textField)
        textField.keyboardType = .default
        textField.addTarget(self, action: #selector(valueDidChange), for: .editingChanged)
        textField.addTarget(self, action: #selector(didBeginEditing), for: .editingDidBegin)
        textField.addTarget(self, action: #selector(didEndEditing), for: .editingDidEnd)
        addPinnedSubview(textField)
    }

    @objc private func didBeginEditing() {
        updateInputFocus(textField, focused: true)
    }

    @objc private func didEndEditing() {
        updateInputFocus(textField, focused: false)
    }

    @objc private func valueDidChange() {
        let value = normalizedText(textField.text)
        onChange?(value.isEmpty ? nil : .string(value))
    }
}

private final class ReflectionNumberInput: ReflectionQuestionInput {
    private let numberQuestion: TaskReflectionQuestion
    private let numberField = UITextField()

    init(question: TaskReflectionQuestion) {
        self.numberQuestion = question
        super.init(frame: .zero)
        configureNumber()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        let text = normalizedText(numberField.text)
        guard required || !text.isEmpty else { return true }
        guard let number = Double(text) else { return false }
        if let minValue = numberQuestion.minValue, number < minValue { return false }
        if let maxValue = numberQuestion.maxValue, number > maxValue { return false }
        return true
    }

    private func configureNumber() {
        configureBaseTextField(numberField)
        numberField.placeholder = numberQuestion.placeholder
        applyStyledPlaceholder(to: numberField)
        numberField.keyboardType = .numberPad
        numberField.addTarget(self, action: #selector(numberDidChange), for: .editingChanged)
        numberField.addTarget(self, action: #selector(didBeginEditing), for: .editingDidBegin)
        numberField.addTarget(self, action: #selector(didEndEditing), for: .editingDidEnd)
        addPinnedSubview(numberField)
    }

    @objc private func didBeginEditing() {
        updateInputFocus(numberField, focused: true)
    }

    @objc private func didEndEditing() {
        updateInputFocus(numberField, focused: false)
    }

    @objc private func numberDidChange() {
        let text = normalizedText(numberField.text)
        guard let number = Double(text) else {
            onChange?(nil)
            return
        }

        onChange?(.number(number))
    }
}

private final class ReflectionTextArea: ReflectionQuestionInput, UITextViewDelegate {
    private let question: TaskReflectionQuestion
    private let textView = PlaceholderTextView()

    init(question: TaskReflectionQuestion) {
        self.question = question
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        let value = normalizedText(textView.text)
        guard required || !value.isEmpty else { return true }
        guard !value.isEmpty else { return false }
        if value.count < question.minimumCharacters { return false }
        if let maximumCharacters = question.maximumCharacters, value.count > maximumCharacters { return false }
        return true
    }

    private func configure() {
        textView.delegate = self
        textView.placeholder = question.placeholder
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
        textView.heightAnchor.constraint(greaterThanOrEqualToConstant: 136).isActive = true
        addPinnedSubview(textView)
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        updateInputFocus(textView, focused: true)
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        updateInputFocus(textView, focused: false)
    }

    func textViewDidChange(_ textView: UITextView) {
        let value = normalizedText(textView.text)
        onChange?(value.isEmpty ? nil : .string(value))
    }
}

private final class ReflectionBooleanInput: ReflectionQuestionInput {
    private let stack = UIStackView()
    private let yesButton = UIButton(type: .system)
    private let noButton = UIButton(type: .system)
    private var value: Bool?

    init(question: TaskReflectionQuestion) {
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        !required || value != nil
    }

    private func configure() {
        stack.axis = .horizontal
        stack.spacing = Theme.Spacing.sm
        stack.distribution = .fillEqually

        configureChoiceButton(yesButton, title: "Sí")
        configureChoiceButton(noButton, title: "No")
        yesButton.addTarget(self, action: #selector(didTapYes), for: .touchUpInside)
        noButton.addTarget(self, action: #selector(didTapNo), for: .touchUpInside)

        stack.addArrangedSubview(yesButton)
        stack.addArrangedSubview(noButton)
        addPinnedSubview(stack)
    }

    @objc private func didTapYes() {
        setValue(true)
    }

    @objc private func didTapNo() {
        setValue(false)
    }

    private func setValue(_ nextValue: Bool) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        value = nextValue
        updateButton(yesButton, selected: nextValue)
        updateButton(noButton, selected: !nextValue)
        onChange?(.boolean(nextValue))
    }
}

private final class ReflectionSingleChoiceInput: ReflectionQuestionInput {
    private let question: TaskReflectionQuestion
    private let stack = UIStackView()
    private var buttons: [UIButton] = []
    private var selectedOption: String?

    init(question: TaskReflectionQuestion) {
        self.question = question
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        !required || selectedOption != nil
    }

    private func configure() {
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs

        if question.options.isEmpty {
            stack.addArrangedSubview(makeMissingOptionsLabel())
        } else {
            question.options.forEach { option in
                let button = UIButton(type: .system)
                configureChoiceButton(button, title: option)
                button.addTarget(self, action: #selector(didTapOption(_:)), for: .touchUpInside)
                buttons.append(button)
                stack.addArrangedSubview(button)
            }
        }

        addPinnedSubview(stack)
    }

    @objc private func didTapOption(_ sender: UIButton) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedOption = sender.title(for: .normal)
        buttons.forEach { button in
            updateButton(button, selected: button == sender)
        }

        if let selectedOption {
            onChange?(.string(selectedOption))
        }
    }
}

private final class ReflectionMultipleChoiceInput: ReflectionQuestionInput {
    private let question: TaskReflectionQuestion
    private let stack = UIStackView()
    private var buttons: [UIButton] = []
    private var selectedOptions = Set<String>()

    init(question: TaskReflectionQuestion) {
        self.question = question
        super.init(frame: .zero)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func isValid(required: Bool) -> Bool {
        !required || !selectedOptions.isEmpty
    }

    private func configure() {
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs

        if question.options.isEmpty {
            stack.addArrangedSubview(makeMissingOptionsLabel())
        } else {
            question.options.forEach { option in
                let button = UIButton(type: .system)
                configureChoiceButton(button, title: option)
                button.addTarget(self, action: #selector(didTapOption(_:)), for: .touchUpInside)
                buttons.append(button)
                stack.addArrangedSubview(button)
            }
        }

        addPinnedSubview(stack)
    }

    @objc private func didTapOption(_ sender: UIButton) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        guard let option = sender.title(for: .normal) else { return }

        if selectedOptions.contains(option) {
            selectedOptions.remove(option)
        } else {
            selectedOptions.insert(option)
        }

        buttons.forEach { button in
            guard let title = button.title(for: .normal) else { return }
            updateButton(button, selected: selectedOptions.contains(title))
        }

        let selectedValues = question.options.filter { selectedOptions.contains($0) }
        onChange?(selectedValues.isEmpty ? nil : .strings(selectedValues))
    }
}

private final class PlaceholderTextView: UITextView {
    private let placeholderLabel = UILabel()

    var placeholder: String? {
        didSet {
            placeholderLabel.text = placeholder
            placeholderLabel.isHidden = placeholder?.isEmpty ?? true
        }
    }

    override var text: String! {
        didSet { updatePlaceholderVisibility() }
    }

    override var font: UIFont? {
        didSet { placeholderLabel.font = font }
    }

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        configure()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func configure() {
        placeholderLabel.textColor = AppColors.tertiaryText
        placeholderLabel.numberOfLines = 0
        placeholderLabel.isUserInteractionEnabled = false

        addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            placeholderLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(textDidChange),
            name: UITextView.textDidChangeNotification,
            object: self
        )
    }

    @objc private func textDidChange() {
        updatePlaceholderVisibility()
    }

    private func updatePlaceholderVisibility() {
        placeholderLabel.isHidden = !(text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

private func configureBaseTextField(_ textField: UITextField) {
    textField.textColor = AppColors.primaryText
    textField.tintColor = UIColor(hex: 0xFFD60A)
    textField.font = AppTypography.body
    textField.keyboardAppearance = .dark
    textField.backgroundColor = UIColor.white.withAlphaComponent(0.075)
    textField.layer.cornerRadius = 18
    textField.layer.cornerCurve = .continuous
    textField.layer.borderWidth = 1
    textField.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
    textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: Theme.Spacing.md, height: 1))
    textField.leftViewMode = .always
    textField.heightAnchor.constraint(equalToConstant: 52).isActive = true
}

private func applyStyledPlaceholder(to textField: UITextField) {
    textField.attributedPlaceholder = NSAttributedString(
        string: textField.placeholder ?? "",
        attributes: [.foregroundColor: AppColors.tertiaryText]
    )
}

private func updateInputFocus(_ view: UIView, focused: Bool) {
    UIView.animate(withDuration: Theme.Animation.short) {
        view.layer.borderColor = focused
            ? UIColor(hex: 0xFFD60A).withAlphaComponent(0.74).cgColor
            : UIColor.white.withAlphaComponent(0.14).cgColor
        view.backgroundColor = focused
            ? UIColor.white.withAlphaComponent(0.11)
            : UIColor.white.withAlphaComponent(0.075)
    }
}

private func configureChoiceButton(_ button: UIButton, title: String) {
    button.setTitle(title, for: .normal)
    button.titleLabel?.font = AppTypography.captionSemibold
    button.titleLabel?.numberOfLines = 0
    button.titleLabel?.textAlignment = .center
    button.tintColor = AppColors.primaryText
    button.backgroundColor = UIColor.white.withAlphaComponent(0.075)
    button.layer.cornerRadius = 18
    button.layer.cornerCurve = .continuous
    button.layer.borderWidth = 1
    button.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
    button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 14, bottom: 12, right: 14)
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
}

private func updateButton(_ button: UIButton, selected: Bool) {
    let accent = UIColor(hex: 0xFFD60A)
    button.backgroundColor = selected
        ? accent.withAlphaComponent(0.18)
        : UIColor.white.withAlphaComponent(0.075)
    button.tintColor = selected ? accent : AppColors.primaryText
    button.layer.borderColor = selected
        ? accent.withAlphaComponent(0.55).cgColor
        : UIColor.white.withAlphaComponent(0.14).cgColor
}

private func makeMissingOptionsLabel() -> UIView {
    let label = ValereCaptionLabel()
    label.text = "Sin opciones configuradas."
    label.textColor = AppColors.warning
    label.numberOfLines = 0
    return label
}

private extension UIView {
    func addPinnedSubview(_ child: UIView) {
        addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: topAnchor),
            child.leadingAnchor.constraint(equalTo: leadingAnchor),
            child.trailingAnchor.constraint(equalTo: trailingAnchor),
            child.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
