//
//  ProfileViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

@MainActor
final class ProfileViewController: BaseViewController {
    private let viewModel: ProfileViewModel
    private let authService: AuthService
    private let sessionService: SessionService

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let headerView = ProfileHeaderView()
    private let identityCard = ProfileIdentityCardView()
    private let statsGridView = ProfileStatsGridView()
    private lazy var settingsSection = ProfileSettingsSectionView(items: settingsItems)
    private lazy var accountSection = ProfileAccountSectionView()
    private let logoutButtonView = ProfileLogoutButtonView()
    private let footerStack = UIStackView()
    private let loadingView = ValereLoadingView()
    private let messageLabel = ValereBodyLabel()

    private var settingsItems: [ProfileSettingsItem] {
        [
            ProfileSettingsItem(title: "Editar perfil", subtitle: nil, symbolName: "person.fill", action: { [weak self] in self?.showPendingFeature("Editar perfil") }),
            ProfileSettingsItem(title: "Cambiar foto", subtitle: nil, symbolName: "camera.fill", action: { [weak self] in self?.showPendingFeature("Cambiar foto") }),
            ProfileSettingsItem(title: "Notificaciones", subtitle: nil, symbolName: "bell.fill", action: { [weak self] in self?.showPendingFeature("Notificaciones") }),
            ProfileSettingsItem(title: "Privacidad", subtitle: nil, symbolName: "lock.fill", action: { [weak self] in self?.showPendingFeature("Privacidad") }),
            ProfileSettingsItem(title: "Restaurar compras", subtitle: nil, symbolName: "arrow.clockwise.circle.fill", action: { [weak self] in self?.restorePurchases() }),
            ProfileSettingsItem(title: "Ayuda y soporte", subtitle: nil, symbolName: "questionmark.circle.fill", action: { [weak self] in self?.showPendingFeature("Ayuda y soporte") }),
            ProfileSettingsItem(title: "Enviar comentarios", subtitle: nil, symbolName: "bubble.left.fill", action: { [weak self] in self?.showPendingFeature("Enviar comentarios") }),
            ProfileSettingsItem(title: "Términos y privacidad", subtitle: nil, symbolName: "doc.text.fill", action: { [weak self] in self?.showPendingFeature("Términos y privacidad") })
        ]
    }

    init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
        self.authService = AuthService()
        self.sessionService = .shared
        super.init(nibName: nil, bundle: nil)
    }

    init(
        viewModel: ProfileViewModel,
        authService: AuthService,
        sessionService: SessionService
    ) {
        self.viewModel = viewModel
        self.authService = authService
        self.sessionService = sessionService
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        view.addSubview(loadingView)
        view.addSubview(messageLabel)

        contentStack.addArrangedSubview(headerView)
        contentStack.addArrangedSubview(identityCard)
        contentStack.addArrangedSubview(sectionTitle("Tu progreso"))
        contentStack.addArrangedSubview(statsGridView)
        contentStack.addArrangedSubview(sectionTitle("Ajustes"))
        contentStack.addArrangedSubview(settingsSection)
        contentStack.addArrangedSubview(sectionTitle("Cuenta"))
        contentStack.addArrangedSubview(accountSection)
        contentStack.addArrangedSubview(logoutButtonView)
        contentStack.addArrangedSubview(footerStack)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: 40),
            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func setupStyle() {
        title = nil
        navigationItem.title = nil
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = .black

        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .automatic

        contentStack.axis = .vertical
        contentStack.spacing = 24

        configureFooter()
        configureActions()
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.isHidden = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        viewModel.refreshSubscription()
    }

    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
        viewModel.start()
    }

    private func render(_ state: ProfileViewModel.State) {
        loadingView.stopAnimating()
        scrollView.isHidden = true
        messageLabel.isHidden = true

        switch state {
        case .loading:
            loadingView.startAnimating()
        case .guest:
            messageLabel.text = "Inicia sesión para ver tu perfil."
            messageLabel.isHidden = false
        case .error(let message):
            messageLabel.text = message
            messageLabel.isHidden = false
        case .loaded(let presentation):
            scrollView.isHidden = false
            identityCard.configure(with: presentation)
            statsGridView.configure(with: presentation)
            accountSection.configure(email: presentation.email, plan: presentation.subscriptionName)
        }
    }

    private func configureFooter() {
        let nameLabel = UILabel()
        let versionLabel = UILabel()

        nameLabel.text = "Valere"
        nameLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        nameLabel.textColor = .secondaryLabel
        nameLabel.textAlignment = .center

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        versionLabel.text = version.map { "Versión \($0)" } ?? "Versión no disponible"
        versionLabel.font = .systemFont(ofSize: 12, weight: .regular)
        versionLabel.textColor = .tertiaryLabel
        versionLabel.textAlignment = .center

        footerStack.axis = .vertical
        footerStack.alignment = .center
        footerStack.spacing = 4
        footerStack.isLayoutMarginsRelativeArrangement = true
        footerStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 8, leading: 0, bottom: 70, trailing: 0)
        footerStack.addArrangedSubview(nameLabel)
        footerStack.addArrangedSubview(versionLabel)
    }

    private func configureActions() {
        settingsSection.onSelectItem = { item in
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            item.action()
        }

        accountSection.onManageSubscription = { [weak self] in
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            self?.manageSubscription()
        }

        logoutButtonView.onTap = { [weak self] in
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            self?.confirmLogout()
        }
    }

    private func restorePurchases() {
        Task { [weak self] in
            guard let self else { return }
            let restored = await viewModel.restorePurchases()
            showMessage(
                title: restored ? "Compras restauradas" : "Sin compras activas",
                message: restored ? "Tu suscripción premium está activa." : "No encontramos una suscripción activa para restaurar."
            )
        }
    }

    private func manageSubscription() {
        // TODO: Abrir la pantalla oficial de administración de suscripciones cuando se defina el flujo final.
        showMessage(title: "Suscripción", message: "La administración de suscripción quedará conectada al flujo final de StoreKit.")
    }

    private func confirmLogout() {
        let alert = UIAlertController(
            title: "Cerrar sesión",
            message: "Tu progreso permanecerá guardado y podrás volver a entrar cuando quieras.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Cerrar sesión", style: .destructive) { [weak self] _ in
            self?.handleLogout()
        })

        present(alert, animated: true)
    }

    private func handleLogout() {
        Task { [weak self] in
            guard let self else { return }
            do {
                try await authService.signOut()
            } catch {
                sessionService.clear()
            }

            await MainActor.run {
                self.viewModel.refresh()
                NotificationCenter.default.post(name: .valereDidRequestLogout, object: nil)
            }
        }
    }

    private func showPendingFeature(_ title: String) {
        // TODO: Conectar navegación cuando exista la pantalla correspondiente.
        showMessage(title: title, message: "Esta sección quedará conectada en una siguiente iteración.")
    }

    private func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func sectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .white
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }
}

private struct ProfileSettingsItem {
    let title: String
    let subtitle: String?
    let symbolName: String
    let action: () -> Void
}

private final class ProfileHeaderView: UIView {
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 6
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text = "Tu espacio"
        titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = .white

        subtitleLabel.text = "Progreso, identidad y preferencias"
        subtitleLabel.font = .systemFont(ofSize: 17, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

private final class ProfileIdentityCardView: UIView {
    private let avatarView = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let levelBadge = PaddingLabel()
    private let xpValueLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let progressLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        let headerStack = UIStackView()
        let textStack = UIStackView()
        let xpHeaderStack = UIStackView()
        let rootStack = UIStackView()

        addPremiumCardStyle(cornerRadius: 30)

        avatarView.tintColor = UIColor(hex: 0x8E83FF)
        avatarView.contentMode = .scaleAspectFit
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.layer.shadowColor = UIColor(hex: 0x8E83FF).cgColor
        avatarView.layer.shadowOpacity = 0.28
        avatarView.layer.shadowRadius = 18
        avatarView.layer.shadowOffset = .zero

        nameLabel.font = .systemFont(ofSize: 28, weight: .bold)
        nameLabel.textColor = .white

        subtitleLabel.text = "Construyendo confianza cada día"
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0

        levelBadge.font = .systemFont(ofSize: 14, weight: .semibold)
        levelBadge.textColor = .white
        levelBadge.backgroundColor = UIColor(hex: 0x0A84FF)
        levelBadge.layer.cornerRadius = 16
        levelBadge.clipsToBounds = true
        levelBadge.contentInsets = UIEdgeInsets(top: 7, left: 14, bottom: 7, right: 14)

        textStack.axis = .vertical
        textStack.spacing = 6
        textStack.addArrangedSubview(nameLabel)
        textStack.addArrangedSubview(subtitleLabel)

        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = 16
        headerStack.addArrangedSubview(avatarView)
        headerStack.addArrangedSubview(textStack)
        headerStack.addArrangedSubview(levelBadge)

        let xpTitleLabel = UILabel()
        xpTitleLabel.text = "XP Total"
        xpTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        xpTitleLabel.textColor = .secondaryLabel

        xpValueLabel.font = .systemFont(ofSize: 20, weight: .bold)
        xpValueLabel.textColor = .white
        xpValueLabel.textAlignment = .right

        xpHeaderStack.axis = .horizontal
        xpHeaderStack.alignment = .lastBaseline
        xpHeaderStack.distribution = .equalSpacing
        xpHeaderStack.addArrangedSubview(xpTitleLabel)
        xpHeaderStack.addArrangedSubview(xpValueLabel)

        progressView.progress = 0
        progressView.trackTintColor = UIColor.white.withAlphaComponent(0.11)
        progressView.progressTintColor = UIColor(hex: 0x64D2FF)
        progressView.layer.cornerRadius = 4
        progressView.clipsToBounds = true

        progressLabel.font = .systemFont(ofSize: 13, weight: .medium)
        progressLabel.textColor = UIColor(hex: 0x64D2FF)

        rootStack.axis = .vertical
        rootStack.spacing = 22
        rootStack.isLayoutMarginsRelativeArrangement = true
        rootStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 24, leading: 22, bottom: 24, trailing: 22)
        rootStack.addArrangedSubview(headerStack)
        rootStack.addArrangedSubview(xpHeaderStack)
        rootStack.addArrangedSubview(progressView)
        rootStack.addArrangedSubview(progressLabel)

        addSubview(rootStack)
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 80),
            avatarView.heightAnchor.constraint(equalToConstant: 80),
            progressView.heightAnchor.constraint(equalToConstant: 8),
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func configure(with presentation: ProfilePresentation) {
        nameLabel.text = presentation.displayName ?? "Perfil sin nombre"
        levelBadge.text = "Nivel \(presentation.profile.currentLevel)"
        xpValueLabel.text = "\(presentation.profile.currentXP) XP"
        progressView.isHidden = true
        progressLabel.text = "Progreso al siguiente nivel no disponible"
    }
}

private final class ProfileStatsGridView: UIView {
    private let rootStack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        addSubview(rootStack)
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func configure(with presentation: ProfilePresentation) {
        rootStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let topRow = UIStackView()
        let bottomRow = UIStackView()

        [topRow, bottomRow].forEach {
            $0.axis = .horizontal
            $0.spacing = 12
            $0.distribution = .fillEqually
        }

        topRow.addArrangedSubview(ProfileStatCardView(symbolName: "flame.fill", value: "\(presentation.profile.currentStreak)", title: "Días de racha", tintColor: UIColor(hex: 0xFF9F0A)))
        topRow.addArrangedSubview(ProfileStatCardView(symbolName: "trophy.fill", value: "\(presentation.completedMissions)", title: "Misiones", tintColor: UIColor(hex: 0xFFD60A)))
        bottomRow.addArrangedSubview(ProfileStatCardView(symbolName: "star.fill", value: "\(presentation.unlockedBadges)", title: "Insignias", tintColor: UIColor(hex: 0xBF5AF2)))
        bottomRow.addArrangedSubview(ProfileStatCardView(symbolName: "book.fill", value: "\(presentation.completedModules)", title: "Módulos", tintColor: UIColor(hex: 0x64D2FF)))

        rootStack.axis = .vertical
        rootStack.spacing = 12
        rootStack.addArrangedSubview(topRow)
        rootStack.addArrangedSubview(bottomRow)

    }
}

private final class ProfileStatCardView: UIControl {
    private let iconView = UIImageView()
    private let valueLabel = UILabel()
    private let titleLabel = UILabel()

    init(symbolName: String, value: String, title: String, tintColor: UIColor) {
        super.init(frame: .zero)
        setup(symbolName: symbolName, value: value, title: title, tintColor: tintColor)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.16, delay: 0, options: [.allowUserInteraction, .curveEaseOut]) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.alpha = self.isHighlighted ? 0.82 : 1
            }
        }
    }

    private func setup(symbolName: String, value: String, title: String, tintColor: UIColor) {
        let stack = UIStackView()
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor

        iconView.image = UIImage(systemName: symbolName)
        iconView.tintColor = tintColor
        iconView.contentMode = .scaleAspectFit

        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = .white

        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = .secondaryLabel
        titleLabel.numberOfLines = 2

        stack.axis = .vertical
        stack.spacing = 10
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 18, leading: 16, bottom: 18, trailing: 16)
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(valueLabel)
        stack.addArrangedSubview(titleLabel)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 148)
        ])
    }
}

private final class ProfileSettingsSectionView: UIView {
    var onSelectItem: ((ProfileSettingsItem) -> Void)?
    private let items: [ProfileSettingsItem]

    init(items: [ProfileSettingsItem]) {
        self.items = items
        super.init(frame: .zero)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0

        addPremiumCardStyle(cornerRadius: 28)

        items.enumerated().forEach { index, item in
            let row = ProfileSettingsRowView(item: item)
            row.onTap = { [weak self] in self?.onSelectItem?(item) }
            stack.addArrangedSubview(row)

            if index < items.count - 1 {
                stack.addArrangedSubview(ProfileSeparatorView())
            }
        }

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }
}

private final class ProfileSettingsRowView: UIControl {
    var onTap: (() -> Void)?

    init(item: ProfileSettingsItem) {
        super.init(frame: .zero)
        setup(item: item)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.14, delay: 0, options: [.allowUserInteraction, .curveEaseOut]) {
                self.backgroundColor = self.isHighlighted ? UIColor.white.withAlphaComponent(0.07) : .clear
            }
        }
    }

    private func setup(item: ProfileSettingsItem) {
        let iconContainer = UIView()
        let iconView = UIImageView(image: UIImage(systemName: item.symbolName))
        let textStack = UIStackView()
        let titleLabel = UILabel()
        let subtitleLabel = UILabel()
        let chevronView = UIImageView(image: UIImage(systemName: "chevron.right"))
        let rowStack = UIStackView()

        layer.cornerRadius = 18
        addTarget(self, action: #selector(didTap), for: .touchUpInside)

        iconContainer.backgroundColor = UIColor(hex: 0x8E83FF).withAlphaComponent(0.18)
        iconContainer.layer.cornerRadius = 17
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        iconView.tintColor = UIColor(hex: 0x9B92FF)
        iconView.contentMode = .scaleAspectFit
        iconContainer.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text = item.title
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .white

        subtitleLabel.text = item.subtitle
        subtitleLabel.font = .systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.isHidden = item.subtitle == nil

        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(subtitleLabel)

        chevronView.tintColor = .tertiaryLabel
        chevronView.contentMode = .scaleAspectFit

        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.spacing = 14
        rowStack.isLayoutMarginsRelativeArrangement = true
        rowStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 18, bottom: 12, trailing: 18)
        rowStack.addArrangedSubview(iconContainer)
        rowStack.addArrangedSubview(textStack)
        rowStack.addArrangedSubview(chevronView)

        addSubview(rowStack)
        rowStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 64),
            iconContainer.widthAnchor.constraint(equalToConstant: 34),
            iconContainer.heightAnchor.constraint(equalToConstant: 34),
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 18),
            iconView.heightAnchor.constraint(equalToConstant: 18),
            chevronView.widthAnchor.constraint(equalToConstant: 12),
            rowStack.topAnchor.constraint(equalTo: topAnchor),
            rowStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rowStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rowStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @objc private func didTap() {
        onTap?()
    }
}

private final class ProfileAccountSectionView: UIView {
    var onManageSubscription: (() -> Void)?

    private let emailValueLabel = UILabel()
    private let planValueLabel = UILabel()
    private let manageButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(email: String, plan: String) {
        emailValueLabel.text = email
        planValueLabel.text = plan
    }

    private func setup() {
        let stack = UIStackView()
        addPremiumCardStyle(cornerRadius: 28)

        emailValueLabel.numberOfLines = 1
        emailValueLabel.adjustsFontSizeToFitWidth = true
        emailValueLabel.minimumScaleFactor = 0.75

        planValueLabel.textColor = UIColor(hex: 0x64D2FF)

        stack.axis = .vertical
        stack.spacing = 18
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 22, leading: 20, bottom: 20, trailing: 20)
        stack.addArrangedSubview(infoRow(title: "Correo", valueLabel: emailValueLabel))
        stack.addArrangedSubview(infoRow(title: "Plan", valueLabel: planValueLabel))
        stack.addArrangedSubview(manageButton)

        manageButton.setTitle("Administrar suscripción", for: .normal)
        manageButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        manageButton.tintColor = .white
        manageButton.backgroundColor = UIColor(hex: 0x0A84FF).withAlphaComponent(0.88)
        manageButton.layer.cornerRadius = 20
        manageButton.addTarget(self, action: #selector(didTapManageSubscription), for: .touchUpInside)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            manageButton.heightAnchor.constraint(equalToConstant: 54),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func infoRow(title: String, valueLabel: UILabel) -> UIView {
        let stack = UIStackView()
        let titleLabel = UILabel()

        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15, weight: .medium)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        valueLabel.textColor = .white
        valueLabel.textAlignment = .right

        stack.axis = .horizontal
        stack.alignment = .firstBaseline
        stack.spacing = 16
        stack.distribution = .fill
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(valueLabel)

        return stack
    }

    @objc private func didTapManageSubscription() {
        onManageSubscription?()
    }
}

private final class ProfileLogoutButtonView: UIControl {
    var onTap: (() -> Void)?

    private let iconView = UIImageView(image: UIImage(systemName: "rectangle.portrait.and.arrow.right"))
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.14, delay: 0, options: [.allowUserInteraction, .curveEaseOut]) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.985, y: 0.985) : .identity
                self.alpha = self.isHighlighted ? 0.78 : 1
            }
        }
    }

    private func setup() {
        let stack = UIStackView()
        backgroundColor = UIColor.systemRed.withAlphaComponent(0.13)
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemRed.withAlphaComponent(0.22).cgColor
        addTarget(self, action: #selector(didTap), for: .touchUpInside)

        iconView.tintColor = .systemRed
        iconView.contentMode = .scaleAspectFit

        titleLabel.text = "Cerrar sesión"
        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .systemRed

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 10
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(titleLabel)

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 56),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    @objc private func didTap() {
        onTap?()
    }
}

private final class ProfileSeparatorView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 1).isActive = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class PaddingLabel: UILabel {
    var contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0) {
        didSet { invalidateIntrinsicContentSize() }
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + contentInsets.left + contentInsets.right,
            height: size.height + contentInsets.top + contentInsets.bottom
        )
    }
}

private extension UIView {
    func addPremiumCardStyle(cornerRadius: CGFloat) {
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.22
        layer.shadowRadius = 18
        layer.shadowOffset = CGSize(width: 0, height: 10)
    }
}
