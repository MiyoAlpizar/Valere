//
//  AuthLandingViewController.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class AuthLandingViewController: BaseViewController {
    var onCreateAccount: (() -> Void)?
    var onLogin: (() -> Void)?
    var onContinueAsGuest: (() -> Void)?
    var showsGuestButton = true {
        didSet {
            guestButton.isHidden = !showsGuestButton
        }
    }

    private let viewModel: AuthLandingViewModel
    private let backgroundView = AuthBackgroundView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let heroIconView = AuthHeroIconView(symbolName: "sparkles", tintColor: UIColor(hex: 0x8E8CFF))
    private let titleLabel = ValereTitleLabel()
    private let subtitleLabel = ValereBodyLabel()
    private let benefitsCard = GlassCard(cornerRadius: 30)
    private let benefitsStack = UIStackView()
    private let loginButton = GradientPrimaryButton(
        title: "Iniciar sesión",
        symbolName: "arrow.right",
        gradient: GradientOption(colors: [UIColor(hex: 0x0A84FF), UIColor(hex: 0xBF5AF2)])
    )
    private let createAccountButton = GlassSecondaryButton(title: "Crear cuenta gratis")
    private let guestButton = ValereGhostButton(title: "Continuar como invitado")

    init() {
        self.viewModel = AuthLandingViewModel()
        super.init(nibName: nil, bundle: nil)
    }

    init(viewModel: AuthLandingViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(backgroundView)
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(heroIconView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(subtitleLabel)
        contentStack.addArrangedSubview(benefitsCard)
        benefitsCard.addContentSubview(benefitsStack)
        contentStack.addArrangedSubview(loginButton)
        contentStack.addArrangedSubview(createAccountButton)
        contentStack.addArrangedSubview(guestButton)
    }

    override func setupLayout() {
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        benefitsStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.lg),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.lg),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl),

            benefitsStack.topAnchor.constraint(equalTo: benefitsCard.contentView.topAnchor),
            benefitsStack.leadingAnchor.constraint(equalTo: benefitsCard.contentView.leadingAnchor),
            benefitsStack.trailingAnchor.constraint(equalTo: benefitsCard.contentView.trailingAnchor),
            benefitsStack.bottomAnchor.constraint(equalTo: benefitsCard.contentView.bottomAnchor)
        ])
    }

    override func setupStyle() {
        navigationItem.hidesBackButton = true
        title = ""
        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = Theme.Spacing.md

        titleLabel.text = viewModel.title
        titleLabel.font = Theme.Typography.largeTitle
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center

        subtitleLabel.text = viewModel.subtitle
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textColor = Theme.Colors.secondaryText
        subtitleLabel.textAlignment = .center

        benefitsStack.axis = .vertical
        benefitsStack.spacing = Theme.Spacing.md

        let benefitIcons = ["checkmark.seal.fill", "gift.fill", "sparkles", "flame.fill"]
        let benefitColors = [
            UIColor(hex: 0x64D2FF),
            UIColor(hex: 0x8E8CFF),
            UIColor(hex: 0xBF5AF2),
            UIColor(hex: 0x30D158)
        ]

        viewModel.benefits.enumerated().forEach { index, benefit in
            benefitsStack.addArrangedSubview(
                AuthBenefitRow(
                    symbolName: benefitIcons[index % benefitIcons.count],
                    text: benefit,
                    tintColor: benefitColors[index % benefitColors.count]
                )
            )
        }

        contentStack.setCustomSpacing(Theme.Spacing.lg, after: heroIconView)
        contentStack.setCustomSpacing(Theme.Spacing.xl, after: benefitsCard)
        guestButton.isHidden = !showsGuestButton
    }

    override func bindViewModel() {
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        createAccountButton.addTarget(self, action: #selector(didTapCreateAccount), for: .touchUpInside)
        guestButton.addTarget(self, action: #selector(didTapGuest), for: .touchUpInside)
    }

    @objc private func didTapCreateAccount() {
        onCreateAccount?()
    }

    @objc private func didTapLogin() {
        onLogin?()
    }

    @objc private func didTapGuest() {
        onContinueAsGuest?()
    }
}
