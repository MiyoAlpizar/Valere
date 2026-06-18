//
//  ModuleDetailViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ModuleDetailViewController: BaseViewController {
    var onStartTapped: ((ValereModule) -> Void)?

    private let module: ValereModule
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let descriptionLabel = ValereBodyLabel()
    private let startButton: GradientPrimaryButton

    private var gradient: GradientOption {
        AppGradientPalette.randomGradient(seed: module.title)
    }

    init(module: ValereModule) {
        self.module = module
        self.startButton = GradientPrimaryButton(title: "Comenzar", symbolName: "arrow.right", gradient: AppGradientPalette.randomGradient(seed: module.title))
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(makeHeroCard())
        contentStack.addArrangedSubview(AppSectionHeader(title: "Ruta", subtitle: "Avanza una misión por día. Sin prisa, con intención.", symbolName: "calendar"))
        contentStack.addArrangedSubview(startButton)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.lg),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.lg),
            contentStack.bottomAnchor.constraint(lessThanOrEqualTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl)
        ])
    }

    override func setupStyle() {
        title = "Módulo"
        navigationItem.largeTitleDisplayMode = .never
        scrollView.contentInsetAdjustmentBehavior = .automatic

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.lg

        titleLabel.text = module.title
        titleLabel.font = AppTypography.title1
        titleLabel.numberOfLines = 0

        descriptionLabel.text = module.description ?? module.subtitle ?? ""
        descriptionLabel.textColor = AppColors.secondaryText
        descriptionLabel.numberOfLines = 0
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
    }

    override func bindViewModel() {
        startButton.addTarget(self, action: #selector(didTapStart), for: .touchUpInside)
    }

    @objc private func didTapStart() {
        onStartTapped?(module)
    }

    private func makeHeroCard() -> UIView {
        let card = ValereCardView(applyShadow: true)
        let stack = UIStackView()
        let symbol = UIImageView(image: UIImage(systemName: "sparkles.rectangle.stack.fill"))
        let badge = GradientBadge(text: "\(module.minimumDays) días", gradient: gradient)

        symbol.tintColor = .white
        symbol.contentMode = .scaleAspectFit
        symbol.translatesAutoresizingMaskIntoConstraints = false

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(symbol)
        stack.addArrangedSubview(badge)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(descriptionLabel)

        card.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            symbol.widthAnchor.constraint(equalToConstant: 44),
            symbol.heightAnchor.constraint(equalToConstant: 44),
            stack.topAnchor.constraint(equalTo: card.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor)
        ])

        return card
    }
}
