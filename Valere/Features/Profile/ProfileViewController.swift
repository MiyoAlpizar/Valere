//
//  ProfileViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class ProfileViewController: BaseViewController {
    private let user: User
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(makeProfileHeader())
        contentStack.addArrangedSubview(makeStatsCard())
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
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
        navigationItem.title = "Perfil"
        title = "Perfil"
        navigationItem.largeTitleDisplayMode = .automatic
        scrollView.contentInsetAdjustmentBehavior = .automatic
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "Perfil"
        title = "Perfil"
        navigationItem.largeTitleDisplayMode = .automatic
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func makeProfileHeader() -> UIView {
        let container = ValereCardView(applyShadow: true)
        let stack = UIStackView()
        let avatarView = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
        let nameLabel = UILabel()
        let levelLabel = UILabel()
        let badge = GradientBadge(text: "Perfil", gradient: AppGradientPalette.randomGradient(seed: user.name))

        avatarView.tintColor = .white
        avatarView.contentMode = .scaleAspectFit
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 72),
            avatarView.heightAnchor.constraint(equalToConstant: 72)
        ])

        nameLabel.text = user.name
        nameLabel.font = AppTypography.title1
        nameLabel.textColor = AppColors.primaryText
        nameLabel.textAlignment = .center

        levelLabel.text = user.currentLevel.rawValue
        levelLabel.font = AppTypography.headline
        levelLabel.textColor = AppColors.secondaryText
        levelLabel.textAlignment = .center

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(badge)
        stack.addArrangedSubview(avatarView)
        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(levelLabel)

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

    private func makeStatsCard() -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.md
        stack.addArrangedSubview(AppSectionHeader(title: "Actividad", subtitle: "Resumen personal", symbolName: "chart.bar.fill"))
        stack.addArrangedSubview(makeStatRow(title: "Misiones completadas", value: "\(user.completedMissions)"))
        stack.addArrangedSubview(makeStatRow(title: "Racha actual", value: "\(user.streakDays) días"))
        stack.addArrangedSubview(makeStatRow(title: "Insignias", value: "\(user.earnedBadgeIDs.count)"))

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

    private func makeStatRow(title: String, value: String) -> UIView {
        let stack = UIStackView()
        let titleLabel = UILabel()
        let valueLabel = UILabel()

        titleLabel.text = title
        titleLabel.font = AppTypography.body
        titleLabel.textColor = AppColors.secondaryText

        valueLabel.text = value
        valueLabel.font = AppTypography.headline
        valueLabel.textColor = AppColors.primaryText
        valueLabel.textAlignment = .right

        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(valueLabel)
        return stack
    }
}
