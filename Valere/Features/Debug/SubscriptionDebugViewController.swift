//
//  SubscriptionDebugViewController.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Combine
import UIKit

/// Internal StoreKit testing surface. Keep this view controller separate so it can be removed before release.
@MainActor
final class SubscriptionDebugViewController: BaseViewController {
    private let manager: StoreKitSubscriptionManager
    private var cancellables = Set<AnyCancellable>()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let statusCardView = ValereCardView()
    private let statusStack = UIStackView()
    private let stateLabel = ValereBodyLabel()
    private let priceLabel = ValereBodyLabel()
    private let resultLabel = ValereCaptionLabel()
    private let errorLabel = ValereCaptionLabel()
    private let loadProductsButton = ValerePrimaryButton(title: "Cargar productos")
    private let purchaseButton = ValerePrimaryButton(title: "Comprar suscripcion")
    private let restoreButton = ValereSecondaryButton(title: "Restaurar compras")
    private let refreshStatusButton = ValereSecondaryButton(title: "Refrescar estado")

    init() {
        self.manager = StoreKitSubscriptionManager()
        super.init(nibName: nil, bundle: nil)
    }

    init(manager: StoreKitSubscriptionManager) {
        self.manager = manager
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        manager.startListeningForTransactions()

        Task { [weak self] in
            guard let self else { return }
            await manager.loadProducts()
            await manager.refreshSubscriptionStatus()
            refreshContent()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        manager.stopListeningForTransactions()
    }

    override func setupHierarchy() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(statusCardView)
        statusCardView.addContentSubview(statusStack)
        statusStack.addArrangedSubview(stateLabel)
        statusStack.addArrangedSubview(priceLabel)
        statusStack.addArrangedSubview(resultLabel)
        statusStack.addArrangedSubview(errorLabel)
        contentStack.addArrangedSubview(loadProductsButton)
        contentStack.addArrangedSubview(purchaseButton)
        contentStack.addArrangedSubview(restoreButton)
        contentStack.addArrangedSubview(refreshStatusButton)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        statusStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.md),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.md),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.lg),

            statusStack.topAnchor.constraint(equalTo: statusCardView.contentView.topAnchor),
            statusStack.leadingAnchor.constraint(equalTo: statusCardView.contentView.leadingAnchor),
            statusStack.trailingAnchor.constraint(equalTo: statusCardView.contentView.trailingAnchor),
            statusStack.bottomAnchor.constraint(equalTo: statusCardView.contentView.bottomAnchor)
        ])
    }

    override func setupStyle() {
        title = "StoreKit"
        titleLabel.text = "StoreKit Debug"

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md

        statusStack.axis = .vertical
        statusStack.spacing = Theme.Spacing.sm

        [stateLabel, priceLabel, resultLabel, errorLabel].forEach {
            $0.numberOfLines = 0
        }

        errorLabel.textColor = .systemRed
        refreshContent()
    }

    override func bindViewModel() {
        loadProductsButton.addTarget(self, action: #selector(didTapLoadProducts), for: .touchUpInside)
        purchaseButton.addTarget(self, action: #selector(didTapPurchase), for: .touchUpInside)
        restoreButton.addTarget(self, action: #selector(didTapRestore), for: .touchUpInside)
        refreshStatusButton.addTarget(self, action: #selector(didTapRefreshStatus), for: .touchUpInside)

        manager.$subscriptionState
            .sink { [weak self] _ in
                self?.refreshContent()
            }
            .store(in: &cancellables)

        manager.$monthlyProduct
            .sink { [weak self] _ in
                self?.refreshContent()
            }
            .store(in: &cancellables)

        manager.$isLoading
            .sink { [weak self] _ in
                self?.refreshContent()
            }
            .store(in: &cancellables)

        manager.$errorMessage
            .sink { [weak self] _ in
                self?.refreshContent()
            }
            .store(in: &cancellables)
    }

    private func refreshContent() {
        stateLabel.text = "Estado: \(subscriptionStateDescription)"
        priceLabel.text = "Precio mensual: \(manager.displayPrice)"
        errorLabel.text = manager.errorMessage
        setButtonsEnabled(!manager.isLoading)
    }

    private func setButtonsEnabled(_ isEnabled: Bool) {
        loadProductsButton.isEnabled = isEnabled
        purchaseButton.isEnabled = isEnabled
        restoreButton.isEnabled = isEnabled
        refreshStatusButton.isEnabled = isEnabled
    }

    @objc private func didTapLoadProducts() {
        setButtonsEnabled(false)

        Task { [weak self] in
            guard let self else { return }
            await manager.loadProducts()
            resultLabel.text = "Productos cargados."
            refreshContent()
        }
    }

    @objc private func didTapPurchase() {
        setButtonsEnabled(false)

        Task { [weak self] in
            guard let self else { return }
            let result = await manager.purchaseMonthlySubscription()
            resultLabel.text = "Compra: \(description(for: result))"
            refreshContent()
        }
    }

    @objc private func didTapRestore() {
        setButtonsEnabled(false)

        Task { [weak self] in
            guard let self else { return }
            let restored = await manager.restorePurchases()
            resultLabel.text = restored ? "Compra restaurada." : "No hay compras activas."
            refreshContent()
        }
    }

    @objc private func didTapRefreshStatus() {
        setButtonsEnabled(false)

        Task { [weak self] in
            guard let self else { return }
            await manager.refreshSubscriptionStatus()
            resultLabel.text = "Estado actualizado."
            refreshContent()
        }
    }

    private var subscriptionStateDescription: String {
        switch manager.subscriptionState {
        case .unknown:
            return "Desconocido"
        case .loading:
            return "Cargando"
        case .notSubscribed:
            return "Sin suscripcion activa"
        case .active(let productID, let originalTransactionID, let latestTransactionID):
            return [
                "Activa",
                "Producto: \(productID)",
                "Original transaction: \(originalTransactionID ?? "N/A")",
                "Latest transaction: \(latestTransactionID ?? "N/A")"
            ].joined(separator: "\n")
        case .expired:
            return "Expirada"
        case .cancelled:
            return "Cancelada"
        case .failed(let message):
            return "Error: \(message)"
        }
    }

    private func description(for result: PurchaseSubscriptionResult) -> String {
        switch result {
        case .success:
            return "Exitosa"
        case .cancelled:
            return "Cancelada por el usuario"
        case .pending:
            return "Pendiente"
        case .failed(let message):
            return "Error: \(message)"
        }
    }
}
