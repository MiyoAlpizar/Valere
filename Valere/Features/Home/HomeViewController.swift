//
//  HomeViewController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class HomeViewController: BaseViewController {
    private let dataProvider: MockDataProvider

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let largeTitleLabel = ValereLargeTitleLabel(title: "Inicio")
    private lazy var inlineTitleCoordinator = ValereInlineTitleScrollCoordinator(
        title: "Inicio",
        navigationItem: navigationItem
    )

    init(dataProvider: MockDataProvider) {
        self.dataProvider = dataProvider
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(largeTitleLabel)
        contentStack.addArrangedSubview(makeBrandHeader())
        contentStack.addArrangedSubview(makeHeroView())
        contentStack.addArrangedSubview(makeSectionTitle("Misión sugerida"))

        if let mission = dataProvider.modules.first?.missions.first(where: { !$0.isCompleted }) {
            contentStack.addArrangedSubview(makeMissionCard(mission))
        }

        contentStack.addArrangedSubview(makeSectionTitle("Progreso del MVP"))
        dataProvider.modules.forEach { module in
            contentStack.addArrangedSubview(makeModuleProgressRow(module))
        }
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.md),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.md),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.lg)
        ])
    }

    override func setupStyle() {
        navigationItem.largeTitleDisplayMode = .never
        scrollView.contentInsetAdjustmentBehavior = .automatic
        inlineTitleCoordinator.attach(to: scrollView)
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
    }

    private func makeBrandHeader() -> UIView {
        let stack = UIStackView()
        let brandLabel = UILabel()
        let subtitleLabel = UILabel()

        brandLabel.attributedText = NSAttributedString(
            string: "VALERE",
            attributes: [
                .font: AppTypography.captionSemibold,
                .foregroundColor: AppColors.secondaryText,
                .kern: 1.4
            ]
        )

        subtitleLabel.text = "El valor de actuar"
        subtitleLabel.font = AppTypography.title3
        subtitleLabel.textColor = AppColors.primaryText

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.xs
        stack.addArrangedSubview(brandLabel)
        stack.addArrangedSubview(subtitleLabel)
        return stack
    }

    private func makeHeroView() -> UIView {
        let user = dataProvider.currentUser
        let container = ValereCardView(applyShadow: true)
        let stack = UIStackView()
        let nameLabel = UILabel()
        let levelLabel = UILabel()
        let metricsStack = UIStackView()
        let badge = GradientBadge(
            text: "Nivel \(user.completedMissions)",
            gradient: AppGradientPalette.randomGradient(seed: user.name)
        )

        nameLabel.text = user.name
        nameLabel.font = AppTypography.title1
        nameLabel.textColor = AppColors.primaryText

        levelLabel.text = user.currentLevel.rawValue
        levelLabel.font = AppTypography.subheadline
        levelLabel.textColor = AppColors.secondaryText

        metricsStack.axis = .horizontal
        metricsStack.distribution = .fillEqually
        metricsStack.spacing = Theme.Spacing.sm
        metricsStack.addArrangedSubview(makeMetric(title: "Misiones", value: "\(user.completedMissions)"))
        metricsStack.addArrangedSubview(makeMetric(title: "Racha", value: "\(user.streakDays)d"))

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(badge)
        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(levelLabel)
        stack.addArrangedSubview(metricsStack)

        container.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])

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

    private func makeSectionTitle(_ title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.font = AppTypography.title3
        label.textColor = AppColors.primaryText
        return label
    }

    private func makeMissionCard(_ mission: Mission) -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()
        let titleLabel = UILabel()
        let descriptionLabel = UILabel()
        let pointsLabel = UILabel()

        titleLabel.text = mission.title
        titleLabel.font = AppTypography.headline
        titleLabel.textColor = AppColors.primaryText

        descriptionLabel.text = mission.description
        descriptionLabel.font = AppTypography.body
        descriptionLabel.textColor = AppColors.secondaryText
        descriptionLabel.numberOfLines = 0

        pointsLabel.text = "+\(mission.points) pts"
        pointsLabel.font = AppTypography.captionSemibold
        pointsLabel.textColor = AppGradientPalette.randomGradient(seed: mission.title).colors.first

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(descriptionLabel)
        stack.addArrangedSubview(pointsLabel)

        container.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])

        return container
    }

    private func makeModuleProgressRow(_ module: Module) -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()
        let titleLabel = UILabel()
        let progressView = ValereProgressView()

        titleLabel.text = module.title
        titleLabel.font = AppTypography.headline
        titleLabel.textColor = AppColors.primaryText

        progressView.setProgress(module.progress, animated: false)

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(progressView)

        container.addContentSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])

        return container
    }
}
