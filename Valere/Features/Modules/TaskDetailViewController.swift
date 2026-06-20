//
//  TaskDetailViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

enum TaskDetailMode {
    case completion
    case summary
}

final class TaskDetailViewController: BaseViewController {
    var onCompleteTapped: ((ModuleTask) -> Void)?
    var onSummaryTapped: ((ModuleTask) -> Void)?

    private let task: ModuleTask
    private let mode: TaskDetailMode
    private let ambientBackgroundView = MissionAmbientBackgroundView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let ctaContainer = UIView()
    private let ctaBlurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let ctaStack = UIStackView()
    private let primaryButton = PrimaryGoldButton(title: "Continuar")
    private let secondaryButton = UIButton(type: .system)

    private lazy var flowView = TaskFlowView(totalSteps: steps.count)
    private var currentStepIndex = 0

    private lazy var steps: [TaskFlowStep] = [
        TaskFlowStep(
            kind: .introduction,
            eyebrow: "Día \(task.day)",
            title: task.title,
            body: task.description,
            examples: [],
            xpReward: task.xpReward
        ),
        TaskFlowStep(
            kind: .objective,
            eyebrow: "Paso 2",
            title: "Objetivo",
            body: normalizedText(task.objective) ?? "Demostrarle a tu cerebro que puedes iniciar contacto con desconocidos.",
            examples: [],
            xpReward: nil
        ),
        TaskFlowStep(
            kind: .howToComplete,
            eyebrow: "Paso 3",
            title: "Cómo completarla",
            body: normalizedText(task.howToComplete) ?? "Saluda durante el día usando frases simples. No necesitas continuar la conversación: si saludaste, la misión cuenta.",
            examples: [],
            xpReward: nil
        ),
        TaskFlowStep(
            kind: .examples,
            eyebrow: "Paso 4",
            title: "Ejemplos",
            body: examplesBody,
            examples: parsedExampleChips,
            xpReward: nil
        )
    ]

    private var examplesBody: String {
        let examples = parsedExampleChips
        if !examples.isEmpty {
            return examples.joined(separator: "\n")
        }

        return normalizedText(task.examples) ?? "No hay ejemplos definidos para esta misión."
    }

    private var parsedExampleChips: [String] {
        guard let examples = normalizedText(task.examples) else {
            return []
        }

        let rawExamples = parsedListItems(from: examples)

        guard rawExamples.count > 1 else {
            return []
        }

        return rawExamples
    }

    init(task: ModuleTask, mode: TaskDetailMode = .completion) {
        self.task = task
        self.mode = mode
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
        view.addSubview(ctaContainer)
        ctaContainer.addSubview(ctaBlurView)
        ctaContainer.addSubview(ctaStack)

        contentStack.addArrangedSubview(flowView)
        ctaStack.addArrangedSubview(secondaryButton)
        ctaStack.addArrangedSubview(primaryButton)
    }

    override func setupLayout() {
        ambientBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        ctaContainer.translatesAutoresizingMaskIntoConstraints = false
        ctaBlurView.translatesAutoresizingMaskIntoConstraints = false
        ctaStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            ambientBackgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            ambientBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ambientBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ambientBackgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: ctaContainer.topAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.md),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.lg),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.lg),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl),

            ctaContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ctaContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ctaContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            ctaBlurView.topAnchor.constraint(equalTo: ctaContainer.topAnchor, constant: Theme.Spacing.sm),
            ctaBlurView.leadingAnchor.constraint(equalTo: ctaContainer.leadingAnchor, constant: Theme.Spacing.md),
            ctaBlurView.trailingAnchor.constraint(equalTo: ctaContainer.trailingAnchor, constant: -Theme.Spacing.md),
            ctaBlurView.bottomAnchor.constraint(equalTo: ctaContainer.bottomAnchor, constant: -Theme.Spacing.sm),

            ctaStack.topAnchor.constraint(equalTo: ctaBlurView.contentView.topAnchor, constant: Theme.Spacing.sm),
            ctaStack.leadingAnchor.constraint(equalTo: ctaBlurView.contentView.leadingAnchor, constant: Theme.Spacing.sm),
            ctaStack.trailingAnchor.constraint(equalTo: ctaBlurView.contentView.trailingAnchor, constant: -Theme.Spacing.sm),
            ctaStack.bottomAnchor.constraint(equalTo: ctaBlurView.contentView.bottomAnchor, constant: -Theme.Spacing.sm),
            secondaryButton.widthAnchor.constraint(equalToConstant: 54),
            secondaryButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }

    override func setupStyle() {
        title = "Misión"
        navigationItem.largeTitleDisplayMode = .never
        if mode == .completion {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "checkmark.circle"),
                style: .plain,
                target: self,
                action: #selector(didTapQuickComplete)
            )
        }

        view.backgroundColor = AppColors.background
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.xl

        ctaContainer.backgroundColor = .clear
        ctaBlurView.layer.cornerRadius = 32
        ctaBlurView.layer.cornerCurve = .continuous
        ctaBlurView.layer.borderWidth = 1
        ctaBlurView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        ctaBlurView.clipsToBounds = true

        ctaStack.axis = .horizontal
        ctaStack.alignment = .center
        ctaStack.distribution = .fill
        ctaStack.spacing = Theme.Spacing.sm
        primaryButton.setContentHuggingPriority(.defaultLow, for: .horizontal)
        primaryButton.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        secondaryButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        secondaryButton.tintColor = AppColors.primaryText
        secondaryButton.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        secondaryButton.layer.cornerRadius = 27
        secondaryButton.layer.cornerCurve = .continuous
        secondaryButton.layer.borderWidth = 1
        secondaryButton.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        secondaryButton.isHidden = true
        ambientBackgroundView.startAnimating()

        renderCurrentStep(animated: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    override func bindViewModel() {
        primaryButton.addTarget(self, action: #selector(didTapPrimaryButton), for: .touchUpInside)
        secondaryButton.addTarget(self, action: #selector(didTapSecondaryButton), for: .touchUpInside)
    }

    private func renderCurrentStep(animated: Bool) {
        flowView.show(step: steps[currentStepIndex], index: currentStepIndex, animated: animated)
        navigationItem.rightBarButtonItem?.isHidden = currentStepIndex != 0
        secondaryButton.isHidden = currentStepIndex == 0
        primaryButton.isEnabled = true
        let finalTitle = mode == .summary ? "Ver respuestas" : "Marcar como completada"
        primaryButton.setTitle(currentStepIndex == steps.count - 1 ? finalTitle : "Continuar", for: .normal)
        // The scrolled-to-top resting position is y = -adjustedContentInset.top (which
        // accounts for the nav bar + safe area), not y = 0. Using .zero scrolls past that
        // inset, hiding exactly the inset's worth of content (the progress bar row) above
        // the viewport. This only shows up after the screen has appeared once, since the
        // inset isn't established yet during the very first render from viewDidLoad.
        view.layoutIfNeeded()
        let topInset = -scrollView.adjustedContentInset.top
        scrollView.setContentOffset(CGPoint(x: 0, y: topInset), animated: animated)
    }

    private func transitionContent(to nextView: UIView) {
        nextView.translatesAutoresizingMaskIntoConstraints = false
        guard let currentView = contentStack.arrangedSubviews.first else {
            contentStack.addArrangedSubview(nextView)
            return
        }

        UIView.transition(
            with: contentStack,
            duration: Theme.Animation.medium,
            options: [.transitionCrossDissolve, .allowUserInteraction]
        ) {
            self.contentStack.removeArrangedSubview(currentView)
            currentView.removeFromSuperview()
            self.contentStack.addArrangedSubview(nextView)
        }
    }

    private func completeTask() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        onCompleteTapped?(task)
    }

    private func normalizedText(_ text: String?) -> String? {
        let normalized = text?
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
            .replacingOccurrences(of: "\\t", with: "\t")
            .replacingOccurrences(of: "/t", with: "\t")
        let trimmed = normalized?.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed?.isEmpty == false ? trimmed : nil
    }

    private func parsedListItems(from text: String) -> [String] {
        let separators = CharacterSet.newlines.union(CharacterSet(charactersIn: ",;•"))
        return text
            .components(separatedBy: separators)
            .map { item in
                item
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "-–—"))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
    }

    @objc private func didTapPrimaryButton() {
        guard currentStepIndex == steps.count - 1 else {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            currentStepIndex += 1
            renderCurrentStep(animated: true)
            return
        }
        if mode == .summary {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onSummaryTapped?(task)
        } else {
            completeTask()
        }
    }

    @objc private func didTapSecondaryButton() {
        guard currentStepIndex > 0 else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        currentStepIndex -= 1
        renderCurrentStep(animated: true)
    }

    @objc private func didTapQuickComplete() {
        let alertController = UIAlertController(
            title: "¿Ya realizaste esta tarea en la vida real?",
            message: nil,
            preferredStyle: .alert
        )
        alertController.addAction(
            UIAlertAction(title: "Aún no", style: .cancel)
        )
        alertController.addAction(
            UIAlertAction(title: "Sí, completar", style: .default) { [weak self] _ in
                self?.completeTask()
            }
        )
        present(alertController, animated: true)
    }
}
