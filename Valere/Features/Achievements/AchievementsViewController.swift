import UIKit

@MainActor
final class AchievementsViewController: BaseViewController {
    private let viewModel: AchievementsViewModel
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()
    private let retryButton = ValereSecondaryButton(title: "Reintentar")

    init(viewModel: AchievementsViewModel) {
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
            scrollView.topAnchor.constraint(equalTo: view.topAnchor), scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor), scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.md),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.md),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.lg),
            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor), loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.Spacing.lg),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.Spacing.lg), messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: Theme.Spacing.md), retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func setupStyle() {
        navigationItem.title = "Logros"
        scrollView.contentInsetAdjustmentBehavior = .automatic
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] in self?.render($0) }
        retryButton.addTarget(self, action: #selector(retry), for: .touchUpInside)
        viewModel.start()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "Logros"
        title = "Logros"
        navigationItem.largeTitleDisplayMode = .automatic
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func render(_ state: AchievementsViewModel.State) {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        loadingView.stopAnimating()
        scrollView.isHidden = true
        messageLabel.isHidden = true
        retryButton.isHidden = true
        switch state {
        case .loading: loadingView.startAnimating()
        case .guest: show("Inicia sesión para ver tus logros.")
        case .empty: show("Aún no hay logros disponibles.")
        case .error(let message): show(message, retry: true)
        case .loaded(let badges):
            scrollView.isHidden = false
            badges.forEach { contentStack.addArrangedSubview(makeBadgeRow($0)) }
        }
    }

    private func show(_ text: String, retry: Bool = false) {
        messageLabel.text = text
        messageLabel.isHidden = false
        retryButton.isHidden = !retry
    }

    @objc private func retry() { viewModel.refresh() }

    private func makeBadgeRow(_ badge: Badge) -> UIView {
        let container = ValereCardView()
        let row = UIStackView()
        let icon = UIImageView(image: UIImage(systemName: badge.systemImageName))
        let text = UIStackView()
        let title = UILabel()
        let description = UILabel()
        let status = GradientBadge(text: badge.isUnlocked ? "Desbloqueado" : "Bloqueado", gradient: AppGradientPalette.randomGradient(seed: badge.title))
        icon.tintColor = badge.isUnlocked ? .white : AppColors.tertiaryText
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([icon.widthAnchor.constraint(equalToConstant: 38), icon.heightAnchor.constraint(equalToConstant: 38)])
        title.text = badge.title
        title.font = AppTypography.headline
        title.textColor = badge.isUnlocked ? AppColors.primaryText : AppColors.tertiaryText
        description.text = badge.description
        description.font = AppTypography.subheadline
        description.textColor = AppColors.secondaryText
        description.numberOfLines = 0
        text.axis = .vertical
        text.spacing = Theme.Spacing.xs
        [status, title, description].forEach(text.addArrangedSubview)
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = Theme.Spacing.md
        row.addArrangedSubview(icon)
        row.addArrangedSubview(text)
        container.addContentSubview(row)
        row.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([row.topAnchor.constraint(equalTo: container.contentView.topAnchor), row.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor), row.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor), row.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)])
        container.alpha = badge.isUnlocked ? 1 : 0.62
        return container
    }
}
