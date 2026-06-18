//
//  SupabaseDebugViewController.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import UIKit

final class SupabaseDebugViewController: BaseViewController {
    private let healthCheckService: SupabaseHealthCheckService
    private let provider: SupabaseClientProvider

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let titleLabel = ValereTitleLabel()
    private let environmentLabel = ValereCaptionLabel()
    private let cardView = ValereCardView()
    private let detailsStack = UIStackView()
    private let urlLabel = ValereBodyLabel()
    private let configStatusLabel = ValereBodyLabel()
    private let healthStatusLabel = ValereBodyLabel()
    private let verifyButton = ValerePrimaryButton(title: "Verificar configuracion")

    init(
        provider: SupabaseClientProvider = .shared,
        healthCheckService: SupabaseHealthCheckService = SupabaseHealthCheckService()
    ) {
        self.provider = provider
        self.healthCheckService = healthCheckService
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
        contentStack.addArrangedSubview(environmentLabel)
        contentStack.addArrangedSubview(cardView)
        cardView.addContentSubview(detailsStack)
        detailsStack.addArrangedSubview(urlLabel)
        detailsStack.addArrangedSubview(configStatusLabel)
        detailsStack.addArrangedSubview(healthStatusLabel)
        contentStack.addArrangedSubview(verifyButton)
    }

    override func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        detailsStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.lg),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.md),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.md),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.lg),

            detailsStack.topAnchor.constraint(equalTo: cardView.contentView.topAnchor),
            detailsStack.leadingAnchor.constraint(equalTo: cardView.contentView.leadingAnchor),
            detailsStack.trailingAnchor.constraint(equalTo: cardView.contentView.trailingAnchor),
            detailsStack.bottomAnchor.constraint(equalTo: cardView.contentView.bottomAnchor)
        ])
    }

    override func setupStyle() {
        title = "Supabase"
        scrollView.contentInsetAdjustmentBehavior = .automatic
        titleLabel.text = "Supabase"
        environmentLabel.text = SupabaseEnvironment.current.diagnosticDescription
        environmentLabel.textColor = Theme.Colors.secondaryText

        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.md

        detailsStack.axis = .vertical
        detailsStack.spacing = Theme.Spacing.sm

        [urlLabel, configStatusLabel, healthStatusLabel].forEach {
            $0.numberOfLines = 0
        }

        refreshConfigurationStatus()
    }

    override func bindViewModel() {
        verifyButton.addTarget(self, action: #selector(didTapVerifyConfiguration), for: .touchUpInside)
    }

    private func refreshConfigurationStatus() {
        let config = try? provider.config()
        urlLabel.text = "URL: \(config?.url.absoluteString ?? "No configurada")"
        configStatusLabel.text = "Configuracion: \(provider.configurationStatusDescription)"
        healthStatusLabel.text = "Health Check: Pendiente"
    }

    @objc private func didTapVerifyConfiguration() {
        verifyButton.isEnabled = false
        healthStatusLabel.text = "Health Check: Verificando..."

        Task { [weak self] in
            guard let self else { return }

            do {
                try await healthCheckService.verifyConnection()
                healthStatusLabel.text = "Health Check: Correcto"
            } catch {
                healthStatusLabel.text = "Health Check: \(error.localizedDescription)"
            }

            verifyButton.isEnabled = true
        }
    }
}
