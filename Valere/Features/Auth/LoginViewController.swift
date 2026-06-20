//
//  LoginViewController.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class LoginViewController: BaseViewController {
    var onLoginSuccess: (() -> Void)?
    var onShowRegister: (() -> Void)?

    private let viewModel: LoginViewModel
    private let backgroundView = AuthBackgroundView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let heroIconView = AuthHeroIconView(symbolName: "person.crop.circle.badge.checkmark", tintColor: UIColor(hex: 0x64D2FF))
    private let titleLabel = ValereTitleLabel()
    private let subtitleLabel = ValereBodyLabel()
    private let formCard = GlassCard(cornerRadius: 30)
    private let formStack = UIStackView()
    private let emailField = AuthFormTextField(placeholder: "Email", keyboardType: .emailAddress, symbolName: "envelope.fill", tintColor: UIColor(hex: 0x64D2FF))
    private let passwordField = AuthFormTextField(placeholder: "Password", isSecure: true, symbolName: "lock.fill", tintColor: UIColor(hex: 0x64D2FF))
    private let errorLabel = ValereCaptionLabel()
    private let submitButton = GradientPrimaryButton(
        title: "Iniciar sesión",
        symbolName: "arrow.right",
        gradient: GradientOption(colors: [UIColor(hex: 0x0A84FF), UIColor(hex: 0xBF5AF2)])
    )
    private let registerButton = ValereGhostButton(title: "Crear cuenta gratis")
    private var isObservingKeyboard = false

    init() {
        self.viewModel = LoginViewModel()
        super.init(nibName: nil, bundle: nil)
    }

    init(viewModel: LoginViewModel) {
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
        [heroIconView, titleLabel, subtitleLabel, formCard, submitButton, registerButton].forEach {
            contentStack.addArrangedSubview($0)
        }
        formCard.addContentSubview(formStack)
        [emailField, passwordField, errorLabel].forEach {
            formStack.addArrangedSubview($0)
        }
    }

    override func setupLayout() {
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        formStack.translatesAutoresizingMaskIntoConstraints = false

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

            formStack.topAnchor.constraint(equalTo: formCard.contentView.topAnchor),
            formStack.leadingAnchor.constraint(equalTo: formCard.contentView.leadingAnchor),
            formStack.trailingAnchor.constraint(equalTo: formCard.contentView.trailingAnchor),
            formStack.bottomAnchor.constraint(equalTo: formCard.contentView.bottomAnchor)
        ])
    }

    override func setupStyle() {
        title = ""
        navigationItem.backButtonTitle = ""
        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = Theme.Spacing.md
        formStack.axis = .vertical
        formStack.spacing = Theme.Spacing.md

        titleLabel.text = "Bienvenido de vuelta"
        titleLabel.font = Theme.Typography.largeTitle
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center

        subtitleLabel.text = "Inicia sesión para continuar tu progreso."
        subtitleLabel.textColor = Theme.Colors.secondaryText
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center

        emailField.textContentType = .emailAddress
        passwordField.textContentType = .password

        errorLabel.textColor = Theme.Colors.error
        errorLabel.numberOfLines = 0

        contentStack.setCustomSpacing(Theme.Spacing.lg, after: heroIconView)
        contentStack.setCustomSpacing(Theme.Spacing.lg, after: subtitleLabel)
        refreshState()
    }

    override func bindViewModel() {
        [emailField, passwordField].forEach {
            $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        }

        submitButton.addTarget(self, action: #selector(didTapSubmit), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(didTapRegister), for: .touchUpInside)

        viewModel.onStateChange = { [weak self] in
            self?.refreshState()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopObservingKeyboard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        observeKeyboard()
    }

    private func refreshState() {
        errorLabel.text = viewModel.errorMessage
        errorLabel.isHidden = viewModel.errorMessage == nil
        submitButton.isEnabled = viewModel.isFormValid && !viewModel.isLoading
        registerButton.isEnabled = !viewModel.isLoading
        submitButton.title = viewModel.isLoading ? "Iniciando sesión..." : "Iniciar sesión"
    }

    private func observeKeyboard() {
        guard !isObservingKeyboard else { return }

        isObservingKeyboard = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    private func stopObservingKeyboard() {
        guard isObservingKeyboard else { return }

        isObservingKeyboard = false
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func textFieldDidChange() {
        viewModel.email = emailField.text ?? ""
        viewModel.password = passwordField.text ?? ""
    }

    @objc private func didTapSubmit() {
        view.endEditing(true)

        Task { [weak self] in
            guard let self else { return }
            let didLogin = await viewModel.login()
            if didLogin {
                onLoginSuccess?()
            }
        }
    }

    @objc private func didTapRegister() {
        onShowRegister?()
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let convertedFrame = view.convert(frame, from: nil)
        let bottomInset = max(view.bounds.maxY - convertedFrame.minY, 0)
        scrollView.contentInset.bottom = bottomInset + Theme.Spacing.md
        scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
    }

    @objc private func keyboardWillHide() {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
}
