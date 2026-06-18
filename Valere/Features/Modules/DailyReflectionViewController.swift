//
//  DailyReflectionViewController.swift
//  Valere
//
//  Created by Codex on 16/06/26.
//

import UIKit

final class DailyReflectionViewController: BaseViewController {
    private let task: ModuleTask
    private let contentStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let bodyLabel = ValereBodyLabel()

    init(task: ModuleTask) {
        self.task = task
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(contentStack)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(bodyLabel)
    }

    override func setupLayout() {
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Theme.Spacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.Spacing.lg),
            contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.Spacing.lg)
        ])
    }

    override func setupStyle() {
        title = "Reflexión"
        navigationItem.largeTitleDisplayMode = .never

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md

        titleLabel.text = "Reflexión diaria"
        titleLabel.font = Theme.Typography.title1
        titleLabel.numberOfLines = 0

        bodyLabel.text = "Día \(task.day) · \(task.title)"
        bodyLabel.textColor = Theme.Colors.secondaryText
        bodyLabel.numberOfLines = 0
    }
}
