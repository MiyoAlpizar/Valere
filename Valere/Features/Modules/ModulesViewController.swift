//
//  ModulesViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModulesViewController: BaseViewController {
    var onModuleSelected: ((ValereModule) -> Void)?

    private let viewModel: ModulesViewModel
    private var modules: [ValereModule] = []

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()
    private let retryButton = ValereSecondaryButton(title: "Reintentar")

    init(viewModel: ModulesViewModel) {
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
        navigationItem.title = "Módulos"
        title = "Módulos"
        navigationItem.largeTitleDisplayMode = .automatic
        scrollView.contentInsetAdjustmentBehavior = .automatic

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md

        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        retryButton.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "Módulos"
        title = "Módulos"
        navigationItem.largeTitleDisplayMode = .automatic
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }

        retryButton.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        viewModel.loadModules()
    }

    private func render(_ state: ModulesViewState) {
        switch state {
        case .idle:
            showMessage(nil)
        case .loading:
            modules = []
            clearModuleCards()
            scrollView.isHidden = true
            retryButton.isHidden = true
            messageLabel.isHidden = true
            loadingView.startAnimating()
        case .loaded(let modules):
            self.modules = modules
            loadingView.stopAnimating()
            scrollView.isHidden = false
            showMessage(nil)
            renderModuleCards(modules)
        case .error(let message):
            modules = []
            clearModuleCards()
            scrollView.isHidden = true
            loadingView.stopAnimating()
            showMessage(message)
            retryButton.isHidden = false
        }
    }

    private func renderModuleCards(_ modules: [ValereModule]) {
        clearModuleCards()

        guard !modules.isEmpty else {
            showMessage("No hay módulos disponibles.")
            return
        }

        modules.enumerated().forEach { index, module in
            let status: ModuleVisualStatus = index == 0 ? .unlocked : .locked
            contentStack.addArrangedSubview(makeModuleCard(module, status: status, index: index))
        }
    }

    private func makeModuleCard(_ module: ValereModule, status: ModuleVisualStatus, index: Int) -> UIView {
        let container = ValereCardView(applyShadow: status != .locked)
        let stack = UIStackView()
        let headerStack = UIStackView()
        let titleLabel = UILabel()
        let statusLabel = GradientBadge(
            text: status.title,
            gradient: AppGradientPalette.randomGradient(seed: module.title)
        )
        let subtitleLabel = UILabel()
        let iconView = UIImageView(image: UIImage(systemName: index == 0 ? "figure.walk.motion" : "lock.fill"))

        titleLabel.text = module.title
        titleLabel.font = AppTypography.title3
        titleLabel.textColor = status == .locked ? AppColors.secondaryText : AppColors.primaryText
        titleLabel.numberOfLines = 0

        subtitleLabel.text = module.subtitle ?? module.description ?? ""
        subtitleLabel.font = AppTypography.subheadline
        subtitleLabel.textColor = AppColors.secondaryText
        subtitleLabel.numberOfLines = 0

        iconView.tintColor = status == .locked ? AppColors.tertiaryText : .white
        iconView.contentMode = .scaleAspectFit

        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = Theme.Spacing.sm
        headerStack.addArrangedSubview(iconView)
        headerStack.addArrangedSubview(titleLabel)
        headerStack.addArrangedSubview(statusLabel)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(headerStack)
        stack.addArrangedSubview(subtitleLabel)

        container.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 26),
            iconView.heightAnchor.constraint(equalToConstant: 26),
            stack.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])

        container.alpha = status == .locked ? 0.62 : 1
        container.accessibilityTraits = status == .locked ? [.button, .notEnabled] : [.button]

        if status != .locked {
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapModuleCard(_:)))
            container.addGestureRecognizer(tapGesture)
            container.isUserInteractionEnabled = true
        }

        return container
    }

    private func clearModuleCards() {
        contentStack.arrangedSubviews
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
        viewModel.loadModules()
    }

    @objc private func didTapModuleCard(_ gesture: UITapGestureRecognizer) {
        guard let selectedIndex = contentStack.arrangedSubviews.firstIndex(where: { $0 === gesture.view }),
              modules.indices.contains(selectedIndex) else {
            return
        }

        let module = modules[selectedIndex]
        guard module.title == "Rompiendo la Barrera Social" else {
            return
        }

        onModuleSelected?(module)
    }
}

private enum ModuleVisualStatus {
    case locked
    case unlocked
    case inProgress
    case completed

    var title: String {
        switch self {
        case .locked:
            return "Bloqueado"
        case .unlocked:
            return "Disponible"
        case .inProgress:
            return "En curso"
        case .completed:
            return "Completado"
        }
    }

    var textColor: UIColor {
        switch self {
        case .locked:
            return AppColors.tertiaryText
        case .unlocked:
            return AppGradientPalette.options[0].colors.first ?? .systemBlue
        case .inProgress:
            return AppGradientPalette.options[4].colors.first ?? .systemPurple
        case .completed:
            return AppColors.success
        }
    }

    var backgroundColor: UIColor {
        textColor.withAlphaComponent(0.12)
    }
}
