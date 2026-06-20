//
//  RegisterViewController.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import UIKit

final class RegisterViewController: BaseViewController {
    var onRegisterSuccess: (() -> Void)?
    var onShowLogin: (() -> Void)?

    private let viewModel: RegisterViewModel
    private let backgroundView = AuthBackgroundView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let headerView = AuthHeaderView(
        iconName: "person.badge.plus",
        title: "Crea tu cuenta",
        subtitle: "Guarda tu progreso, gana XP y empieza tu primera semana gratis.",
        badgeText: "7 días gratis"
    )
    private let formCard = GlassCard(material: .systemUltraThinMaterialDark, cornerRadius: 28)
    private let formStack = UIStackView()
    private let nameField = AuthFormTextField(placeholder: "Nombre", symbolName: "person")
    private let emailField = AuthFormTextField(placeholder: "Email", keyboardType: .emailAddress, symbolName: "envelope")
    private let passwordField = AuthFormTextField(placeholder: "Contraseña", isSecure: true, symbolName: "lock")
    private let confirmPasswordField = AuthFormTextField(placeholder: "Confirmar contraseña", isSecure: true, symbolName: "checkmark.shield")
    private let errorLabel = ValereCaptionLabel()
    private let submitButton = AuthPrimaryButton(title: "Crear cuenta gratis")
    private let loginPromptView = AuthLoginPromptView()
    private var isObservingKeyboard = false

    init() {
        self.viewModel = RegisterViewModel()
        super.init(nibName: nil, bundle: nil)
    }

    init(viewModel: RegisterViewModel) {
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
        [headerView, formCard, submitButton, loginPromptView].forEach {
            contentStack.addArrangedSubview($0)
        }
        formCard.addContentSubview(formStack)
        [nameField, emailField, passwordField, confirmPasswordField, errorLabel].forEach {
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

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.md),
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
        contentStack.spacing = Theme.Spacing.lg
        formStack.axis = .vertical
        formStack.spacing = 14

        passwordField.textContentType = .newPassword
        confirmPasswordField.textContentType = .newPassword
        emailField.textContentType = .emailAddress
        nameField.textContentType = .name

        errorLabel.textColor = Theme.Colors.error
        errorLabel.numberOfLines = 0
        errorLabel.font = AppTypography.captionSemibold

        formCard.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        formCard.layer.shadowColor = UIColor(hex: 0x8E8CFF).cgColor
        formCard.layer.shadowOpacity = 0.12
        formCard.layer.shadowRadius = 24
        formCard.layer.shadowOffset = CGSize(width: 0, height: 14)

        contentStack.setCustomSpacing(Theme.Spacing.xl, after: headerView)
        contentStack.setCustomSpacing(Theme.Spacing.md, after: submitButton)
        refreshState()
    }

    override func bindViewModel() {
        [nameField, emailField, passwordField, confirmPasswordField].forEach {
            $0.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        }

        submitButton.addTarget(self, action: #selector(didTapSubmit), for: .touchUpInside)
        loginPromptView.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)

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
        loginPromptView.isEnabled = !viewModel.isLoading
        submitButton.isLoading = viewModel.isLoading
        submitButton.title = viewModel.isLoading ? "Creando cuenta..." : "Crear cuenta gratis"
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

    @objc private func textFieldDidChange(_ sender: UITextField) {
        viewModel.name = nameField.text ?? ""
        viewModel.email = emailField.text ?? ""
        viewModel.password = passwordField.text ?? ""
        viewModel.confirmPassword = confirmPasswordField.text ?? ""
    }

    @objc private func didTapSubmit() {
        view.endEditing(true)

        Task { [weak self] in
            guard let self else { return }
            let didRegister = await viewModel.register()
            if didRegister {
                onRegisterSuccess?()
            }
        }
    }

    @objc private func didTapLogin() {
        onShowLogin?()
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
