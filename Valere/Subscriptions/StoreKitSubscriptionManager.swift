//
//  StoreKitSubscriptionManager.swift
//  Valere
//
//  Created by Codex on 19/06/26.
//

import Combine
import Foundation
import StoreKit

let monthlyProductID = "com.valere.premium.monthly"

enum SubscriptionState {
    case unknown
    case loading
    case notSubscribed
    case active(productID: String, originalTransactionID: String?, latestTransactionID: String?)
    case expired
    case cancelled
    case failed(String)
}

enum PurchaseSubscriptionResult {
    case success
    case cancelled
    case pending
    case failed(String)
}

private enum StoreKitSubscriptionError: LocalizedError {
    case failedVerification
    case productNotFound

    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return "No se pudo verificar la compra."
        case .productNotFound:
            return "No se encontro la suscripcion mensual."
        }
    }
}

@MainActor
final class StoreKitSubscriptionManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var monthlyProduct: Product?
    @Published var subscriptionState: SubscriptionState = .unknown
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private var transactionListenerTask: Task<Void, Never>?

    deinit {
        transactionListenerTask?.cancel()
    }

    func loadProducts() async {
        isLoading = true
        errorMessage = nil

        do {
            let loadedProducts = try await Product.products(for: [monthlyProductID])
            products = loadedProducts
            monthlyProduct = loadedProducts.first { $0.id == monthlyProductID }
        } catch {
            errorMessage = error.localizedDescription
            subscriptionState = .failed(error.localizedDescription)
        }

        isLoading = false
    }

    func refreshSubscriptionStatus() async {
        subscriptionState = .loading
        errorMessage = nil

        do {
            for await result in Transaction.currentEntitlements {
                let transaction = try verify(result)

                guard transaction.productID == monthlyProductID else {
                    continue
                }

                updateSubscriptionState(with: transaction)
                return
            }

            subscriptionState = .notSubscribed
        } catch {
            errorMessage = error.localizedDescription
            subscriptionState = .failed(error.localizedDescription)
        }
    }

    func purchaseMonthlySubscription() async -> PurchaseSubscriptionResult {
        isLoading = true
        errorMessage = nil

        if monthlyProduct == nil {
            await loadProducts()
        }

        guard let product = monthlyProduct else {
            let message = StoreKitSubscriptionError.productNotFound.localizedDescription
            errorMessage = message
            subscriptionState = .failed(message)
            isLoading = false
            return .failed(message)
        }

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try verify(verification)
                updateSubscriptionState(with: transaction)
                await transaction.finish()
                isLoading = false
                return .success

            case .userCancelled:
                isLoading = false
                return .cancelled

            case .pending:
                isLoading = false
                return .pending

            @unknown default:
                let message = "Resultado de compra no soportado."
                errorMessage = message
                isLoading = false
                return .failed(message)
            }
        } catch StoreKitSubscriptionError.failedVerification {
            let message = "No se pudo verificar la compra."
            errorMessage = message
            subscriptionState = .failed(message)
            isLoading = false
            return .failed(message)
        } catch {
            errorMessage = error.localizedDescription
            subscriptionState = .failed(error.localizedDescription)
            isLoading = false
            return .failed(error.localizedDescription)
        }
    }

    func restorePurchases() async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            try await AppStore.sync()
            await refreshSubscriptionStatus()
            isLoading = false
            return isSubscribed
        } catch {
            errorMessage = error.localizedDescription
            subscriptionState = .failed(error.localizedDescription)
            isLoading = false
            return false
        }
    }

    func startListeningForTransactions() {
        guard transactionListenerTask == nil else { return }

        transactionListenerTask = Task { [weak self] in
            guard let self else { return }

            for await result in Transaction.updates {
                guard !Task.isCancelled else { return }

                do {
                    let transaction = try self.verify(result)

                    guard transaction.productID == monthlyProductID else {
                        await transaction.finish()
                        continue
                    }

                    self.updateSubscriptionState(with: transaction)
                    await transaction.finish()
                } catch {
                    self.errorMessage = error.localizedDescription
                    self.subscriptionState = .failed(error.localizedDescription)
                }
            }
        }
    }

    func stopListeningForTransactions() {
        transactionListenerTask?.cancel()
        transactionListenerTask = nil
    }

    func verify<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safeValue):
            return safeValue
        case .unverified:
            throw StoreKitSubscriptionError.failedVerification
        }
    }

    var isSubscribed: Bool {
        if case .active = subscriptionState {
            return true
        }

        return false
    }

    var displayPrice: String {
        monthlyProduct?.displayPrice ?? ""
    }

    var canAccessFullVersion: Bool {
        isSubscribed
    }

    private func updateSubscriptionState(with transaction: Transaction) {
        if transaction.revocationDate != nil {
            subscriptionState = .cancelled
            return
        }

        if let expirationDate = transaction.expirationDate, expirationDate < Date() {
            subscriptionState = .expired
            return
        }

        subscriptionState = .active(
            productID: transaction.productID,
            originalTransactionID: String(transaction.originalID),
            latestTransactionID: String(transaction.id)
        )
    }
}
