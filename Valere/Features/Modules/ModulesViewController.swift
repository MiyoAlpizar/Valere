//
//  ModulesViewController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ModulesViewController: BaseViewController {
    private let modules: [Module]
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    init(modules: [Module]) {
        self.modules = modules
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        modules.forEach { contentStack.addArrangedSubview(makeModuleCard($0)) }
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
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md
    }

    private func makeModuleCard(_ module: Module) -> UIView {
        let container = ValereCardView()
        let stack = UIStackView()
        let titleLabel = UILabel()
        let subtitleLabel = UILabel()
        let progressView = ValereProgressView()
        let missionsLabel = UILabel()

        titleLabel.text = module.title
        titleLabel.font = Theme.Typography.headline
        titleLabel.textColor = Theme.Colors.primaryText

        subtitleLabel.text = module.subtitle
        subtitleLabel.font = Theme.Typography.body
        subtitleLabel.textColor = Theme.Colors.secondaryText
        subtitleLabel.numberOfLines = 0

        progressView.setProgress(module.progress, animated: false)

        let completed = module.missions.filter(\.isCompleted).count
        missionsLabel.text = "\(completed)/\(module.missions.count) misiones completadas"
        missionsLabel.font = Theme.Typography.caption
        missionsLabel.textColor = Theme.Colors.disabledText

        stack.axis = .vertical
        stack.spacing = Theme.Spacing.sm
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)
        stack.addArrangedSubview(progressView)
        stack.addArrangedSubview(missionsLabel)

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
