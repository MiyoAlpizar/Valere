//
//  SubscriptionStatusProviderProtocol.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

enum PremiumAccessDecision: Equatable {
    case allowed
    case loginRequired
    case subscriptionRequired
    case statusLoading
    case verificationFailed
}

@MainActor
protocol SubscriptionStatusProviderProtocol {
    func premiumAccessDecision() -> PremiumAccessDecision
}
