//
//  AchievementsViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class AchievementsViewController: BaseViewController {
    private let badges: [Badge]
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    init(badges: [Badge]) {
        self.badges = badges
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        badges.forEach { contentStack.addArrangedSubview(makeBadgeRow($0)) }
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
        navigationItem.title = "Logros"
        title = "Logros"
        navigationItem.largeTitleDisplayMode = .automatic
        scrollView.contentInsetAdjustmentBehavior = .automatic
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.title = "Logros"
        title = "Logros"
        navigationItem.largeTitleDisplayMode = .automatic
        ThemeApplier.applyNavigationBarStyle(to: navigationController?.navigationBar)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func makeBadgeRow(_ badge: Badge) -> UIView {
        let container = ValereCardView()
        let horizontalStack = UIStackView()
        let imageView = UIImageView(image: UIImage(systemName: badge.systemImageName))
        let textStack = UIStackView()
        let titleLabel = UILabel()
        let descriptionLabel = UILabel()
        let statusBadge = GradientBadge(
            text: badge.isUnlocked ? "Desbloqueado" : "Bloqueado",
            gradient: AppGradientPalette.randomGradient(seed: badge.title)
        )

        imageView.tintColor = badge.isUnlocked ? .white : AppColors.tertiaryText
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 38),
            imageView.heightAnchor.constraint(equalToConstant: 38)
        ])

        titleLabel.text = badge.title
        titleLabel.font = AppTypography.headline
        titleLabel.textColor = badge.isUnlocked ? AppColors.primaryText : AppColors.tertiaryText

        descriptionLabel.text = badge.description
        descriptionLabel.font = AppTypography.subheadline
        descriptionLabel.textColor = AppColors.secondaryText
        descriptionLabel.numberOfLines = 0

        textStack.axis = .vertical
        textStack.spacing = Theme.Spacing.xs
        textStack.addArrangedSubview(statusBadge)
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(descriptionLabel)

        horizontalStack.axis = .horizontal
        horizontalStack.alignment = .center
        horizontalStack.spacing = Theme.Spacing.md
        horizontalStack.addArrangedSubview(imageView)
        horizontalStack.addArrangedSubview(textStack)

        container.addContentSubview(horizontalStack)
        horizontalStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            horizontalStack.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            horizontalStack.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            horizontalStack.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            horizontalStack.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor)
        ])

        container.alpha = badge.isUnlocked ? 1 : 0.62
        return container
    }
}
