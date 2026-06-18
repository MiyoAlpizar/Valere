//
//  ModuleTasksViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModuleTasksViewController: BaseViewController {
    var onTaskSelected: ((ModuleTask) -> Void)?

    private let module: ValereModule
    private let viewModel: ModuleTasksViewModel
    private var tasks: [ModuleTask] = []

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let headerStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let progressLabel = ValereCaptionLabel()
    private let dailyLockLabel = ValereCaptionLabel()
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()
    private let retryButton = ValereSecondaryButton(title: "Reintentar")

    init(module: ValereModule, viewModel: ModuleTasksViewModel) {
        self.module = module
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        headerStack.addArrangedSubview(titleLabel)
        headerStack.addArrangedSubview(progressLabel)
        headerStack.addArrangedSubview(dailyLockLabel)
        contentStack.addArrangedSubview(headerStack)
        view.addSubview(loadingView)
        view.addSubview(messageLabel)
        view.addSubview(retryButton)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.md),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.md),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.lg),

            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.Spacing.lg),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.Spacing.lg),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -Theme.Spacing.lg),

            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: Theme.Spacing.md),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func setupStyle() {
        title = "Misiones"
        navigationItem.largeTitleDisplayMode = .never
        scrollView.contentInsetAdjustmentBehavior = .automatic

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md

        headerStack.axis = .vertical
        headerStack.spacing = Theme.Spacing.xs

        titleLabel.text = module.title
        titleLabel.font = AppTypography.title2
        titleLabel.numberOfLines = 0

        progressLabel.text = "Día 1 de 7"
        progressLabel.textColor = AppColors.secondaryText
        dailyLockLabel.text = "Misión de hoy completada. La siguiente se desbloquea mañana."
        dailyLockLabel.textColor = AppGradientPalette.randomGradient(seed: module.title).colors.first
        dailyLockLabel.numberOfLines = 0
        dailyLockLabel.isHidden = true

        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        retryButton.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }

        retryButton.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        viewModel.loadTasks()
    }

    private func render(_ state: ModuleTasksViewState) {
        switch state {
        case .idle:
            showMessage(nil)
        case .loading:
            clearTaskCards()
            scrollView.isHidden = true
            retryButton.isHidden = true
            messageLabel.isHidden = true
            loadingView.startAnimating()
        case .loaded(let tasks):
            self.tasks = tasks
            loadingView.stopAnimating()
            scrollView.isHidden = false
            showMessage(nil)
            renderTaskCards(tasks)
        case .error(let message):
            clearTaskCards()
            scrollView.isHidden = true
            loadingView.stopAnimating()
            showMessage(message)
            retryButton.isHidden = false
        }
    }

    private func renderTaskCards(_ tasks: [ModuleTask]) {
        clearTaskCards()

        guard !tasks.isEmpty else {
            showMessage("No hay tareas disponibles.")
            return
        }

        let visibleDay = min(viewModel.currentAvailableDay, tasks.count)
        progressLabel.text = "Día \(visibleDay) de \(tasks.count)"
        dailyLockLabel.isHidden = viewModel.canCompleteToday

        tasks.forEach { task in
            let availability = viewModel.availability(for: task, tasks: tasks)
            contentStack.addArrangedSubview(makeTaskCard(task, availability: availability))
        }
    }

    private func makeTaskCard(_ task: ModuleTask, availability: ModuleTaskAvailability) -> UIView {
        let card = ValereCardView()
        let stack = UIStackView()
        let metaLabel = ValereCaptionLabel()
        let titleLabel = UILabel()
        let footerStack = UIStackView()
        let xpLabel = GradientBadge(text: "+\(task.xpReward) XP", gradient: AppGradientPalette.randomGradient(seed: task.title))
        let statusLabel = ValereCaptionLabel()
        let isUnlocked = availability == .unlocked
        let isCompleted = availability == .completed
        let iconView = UIImageView(image: UIImage(systemName: isCompleted ? "checkmark.circle.fill" : (isUnlocked ? "figure.walk" : "lock.fill")))

        metaLabel.text = "Día \(task.day)"
        metaLabel.textColor = isCompleted ? AppColors.success : AppGradientPalette.randomGradient(seed: task.title).colors.first

        titleLabel.text = task.title
        titleLabel.font = AppTypography.headline
        titleLabel.textColor = isUnlocked || isCompleted ? AppColors.primaryText : AppColors.secondaryText
        titleLabel.numberOfLines = 0

        iconView.tintColor = isCompleted ? AppColors.success : (isUnlocked ? .white : AppColors.tertiaryText)
        iconView.contentMode = .scaleAspectFit

        statusLabel.text = "Estado: \(statusText(for: availability))"
        statusLabel.textColor = statusColor(for: availability)

        footerStack.axis = .horizontal
        footerStack.spacing = Theme.Spacing.sm
        footerStack.distribution = .equalSpacing
        footerStack.addArrangedSubview(xpLabel)
        footerStack.addArrangedSubview(statusLabel)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(metaLabel)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(footerStack)

        card.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30),
            stack.topAnchor.constraint(equalTo: card.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor)
        ])

        card.alpha = isUnlocked || isCompleted ? 1 : 0.62
        card.accessibilityTraits = isUnlocked ? [.button] : [.button, .notEnabled]

        if isUnlocked {
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapTaskCard(_:)))
            card.addGestureRecognizer(tapGesture)
            card.isUserInteractionEnabled = true
        }

        return card
    }

    private func statusText(for availability: ModuleTaskAvailability) -> String {
        switch availability {
        case .locked:
            return "bloqueado"
        case .unlocked:
            return "disponible"
        case .completed:
            return "completado"
        }
    }

    private func statusColor(for availability: ModuleTaskAvailability) -> UIColor {
        switch availability {
        case .locked:
            return AppColors.tertiaryText
        case .unlocked:
            return AppGradientPalette.options[0].colors.first ?? .systemBlue
        case .completed:
            return AppColors.success
        }
    }

    private func clearTaskCards() {
        contentStack.arrangedSubviews
            .filter { $0 !== headerStack }
            .forEach { view in
                contentStack.removeArrangedSubview(view)
                view.removeFromSuperview()
            }
    }

    private func showMessage(_ message: String?) {
        messageLabel.text = message
        messageLabel.isHidden = message == nil
        retryButton.isHidden = true
    }

    @objc private func didTapRetry() {
        viewModel.loadTasks()
    }

    @objc private func didTapTaskCard(_ gesture: UITapGestureRecognizer) {
        guard let selectedIndex = contentStack.arrangedSubviews
            .filter({ $0 !== headerStack })
            .firstIndex(where: { $0 === gesture.view }),
            tasks.indices.contains(selectedIndex) else {
            return
        }

        onTaskSelected?(tasks[selectedIndex])
    }
}
