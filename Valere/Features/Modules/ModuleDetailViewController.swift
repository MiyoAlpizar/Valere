//
//  ModuleDetailViewController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class ModuleDetailViewController: BaseViewController {
    private let module: ValereModule
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let descriptionLabel = ValereBodyLabel()
    private let startButton = ValerePrimaryButton(title: "Comenzar")

    init(module: ValereModule) {
        self.module = module
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(descriptionLabel)
        contentStack.addArrangedSubview(startButton)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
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
        title = ""
        navigationItem.largeTitleDisplayMode = .never

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.lg

        titleLabel.text = module.title
        titleLabel.font = Theme.Typography.title1
        titleLabel.numberOfLines = 0

        descriptionLabel.text = module.description ?? module.subtitle ?? ""
        descriptionLabel.textColor = Theme.Colors.secondaryText
        descriptionLabel.numberOfLines = 0
    }
}
