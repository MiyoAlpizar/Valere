import UIKit

@MainActor
final class HomeViewController: BaseViewController {
    private let viewModel: HomeViewModel
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()
    private let retryButton = ValereSecondaryButton(title: "Reintentar")

    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        view.addSubview(loadingView)
        view.addSubview(messageLabel)
        view.addSubview(retryButton)
    }

    override func setupLayout() {
        [scrollView, contentStack, messageLabel, retryButton].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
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
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: Theme.Spacing.md),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func setupStyle() {
        scrollView.contentInsetAdjustmentBehavior = .automatic
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        retryButton.isHidden = true
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] in self?.render($0) }
        retryButton.addTarget(self, action: #selector(retry), for: .touchUpInside)
        viewModel.start()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "Inicio"
        title = "Inicio"
        navigationItem.largeTitleDisplayMode = .automatic
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    private func render(_ state: HomeViewModel.State) {
        clearContent()
        loadingView.stopAnimating()
        scrollView.isHidden = true
        messageLabel.isHidden = true
        retryButton.isHidden = true

        switch state {
        case .loading:
            loadingView.startAnimating()
        case .guest:
            showMessage("Inicia sesión para ver tu progreso.")
        case .empty(let profile):
            scrollView.isHidden = false
            contentStack.addArrangedSubview(makeBrandHeader())
            contentStack.addArrangedSubview(makeHero(profile: profile, completedMissions: 0))
            contentStack.addArrangedSubview(makeEmptyCard("Aún no hay progreso disponible."))
        case .loaded(let presentation):
            scrollView.isHidden = false
            contentStack.addArrangedSubview(makeBrandHeader())
            contentStack.addArrangedSubview(makeHero(profile: presentation.profile, completedMissions: presentation.completedMissions))
            contentStack.addArrangedSubview(makeSectionTitle("Misión sugerida"))
            if let task = presentation.suggestedTask {
                contentStack.addArrangedSubview(makeMissionCard(task))
            } else {
                contentStack.addArrangedSubview(makeEmptyCard("No hay una misión pendiente."))
            }
            contentStack.addArrangedSubview(makeSectionTitle("Progreso"))
            if presentation.modules.isEmpty {
                contentStack.addArrangedSubview(makeEmptyCard("No hay módulos disponibles."))
            } else {
                presentation.modules.forEach { contentStack.addArrangedSubview(makeModuleProgressRow($0)) }
            }
        case .error(let message):
            showMessage(message, allowsRetry: true)
        }
    }

    private func showMessage(_ message: String, allowsRetry: Bool = false) {
        messageLabel.text = message
        messageLabel.isHidden = false
        retryButton.isHidden = !allowsRetry
    }

    private func clearContent() {
        contentStack.arrangedSubviews.forEach { view in
            contentStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    @objc private func retry() { viewModel.refresh() }

    private func makeBrandHeader() -> UIView {
        let stack = UIStackView()
        let brand = UILabel()
        let subtitle = UILabel()
        brand.attributedText = NSAttributedString(string: "VALERE", attributes: [.font: AppTypography.captionSemibold, .foregroundColor: AppColors.secondaryText, .kern: 1.4])
        subtitle.text = "El valor de actuar"
        subtitle.font = AppTypography.title3
        subtitle.textColor = AppColors.primaryText
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(brand)
        stack.addArrangedSubview(subtitle)
        return stack
    }

    private func makeHero(profile: Profile, completedMissions: Int) -> UIView {
        let container = ValereCardView(applyShadow: true)
        let stack = UIStackView()
        let name = UILabel()
        let level = UILabel()
        let metrics = UIStackView()
        let badge = GradientBadge(text: "Nivel \(profile.currentLevel)", gradient: AppGradientPalette.randomGradient(seed: profile.id.uuidString))
        name.text = profile.displayName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? profile.displayName : "Perfil sin nombre"
        name.font = AppTypography.title1
        name.textColor = AppColors.primaryText
        level.text = "\(profile.currentXP) XP"
        level.font = AppTypography.subheadline
        level.textColor = AppColors.secondaryText
        metrics.axis = .horizontal
        metrics.distribution = .fillEqually
        metrics.spacing = Theme.Spacing.sm
        metrics.addArrangedSubview(makeMetric(title: "Misiones", value: "\(completedMissions)"))
        metrics.addArrangedSubview(makeMetric(title: "Racha", value: "\(profile.currentStreak)d"))
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        [badge, name, level, metrics].forEach(stack.addArrangedSubview)
        pin(stack, in: container)
        return container
    }

    private func makeMetric(title: String, value: String) -> UIView {
        let stack = UIStackView()
        let valueLabel = UILabel()
        let titleLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = AppTypography.title3
        valueLabel.textColor = AppColors.primaryText
        titleLabel.text = title
        titleLabel.font = AppTypography.caption
        titleLabel.textColor = AppColors.secondaryText
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(valueLabel)
        stack.addArrangedSubview(titleLabel)
        return stack
    }

    private func makeSectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = AppTypography.title3
        label.textColor = AppColors.primaryText
        return label
    }

    private func makeMissionCard(_ task: ModuleTask) -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()
        let title = UILabel()
        let description = UILabel()
        let reward = UILabel()
        title.text = task.title
        title.font = AppTypography.headline
        title.textColor = AppColors.primaryText
        description.text = task.description
        description.font = AppTypography.body
        description.textColor = AppColors.secondaryText
        description.numberOfLines = 0
        reward.text = "+\(task.xpReward) XP"
        reward.font = AppTypography.captionSemibold
        reward.textColor = AppGradientPalette.randomGradient(seed: task.title).colors.first
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        [title, description, reward].forEach(stack.addArrangedSubview)
        pin(stack, in: container)
        return container
    }

    private func makeModuleProgressRow(_ item: HomeModulePresentation) -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()
        let title = UILabel()
        let detail = UILabel()
        let progress = ValereProgressView()
        title.text = item.title
        title.font = AppTypography.headline
        title.textColor = AppColors.primaryText
        detail.text = item.totalTasks > 0 ? "\(item.completedTasks) de \(item.totalTasks) misiones" : "Sin misiones disponibles"
        detail.font = AppTypography.caption
        detail.textColor = AppColors.secondaryText
        progress.setProgress(item.progress, animated: false)
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        [title, detail, progress].forEach(stack.addArrangedSubview)
        pin(stack, in: container)
        return container
    }

    private func makeEmptyCard(_ text: String) -> UIView {
        let container = ValereCardView()
        let label = ValereBodyLabel()
        label.text = text
        label.textAlignment = .center
        label.numberOfLines = 0
        pin(label, in: container)
        return container
    }

    private func pin(_ child: UIView, in container: ValereCardView) {
        container.addContentSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            child.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])
    }
}
