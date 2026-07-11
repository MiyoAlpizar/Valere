import Foundation

@MainActor
protocol SubscriptionSessionProviding: AnyObject {
    var subscriptionAccessSnapshot: SubscriptionAccessSnapshot { get }
}

struct SubscriptionAccessSnapshot {
    let isAuthenticated: Bool
    let profile: Profile?
    let subscriptionState: SubscriptionState
    let isLoading: Bool
    let hasLoadingError: Bool
}

@MainActor
final class AppSessionSubscriptionStatusProvider: SubscriptionStatusProviderProtocol {
    private unowned let session: SubscriptionSessionProviding
    private let now: () -> Date

    init(session: SubscriptionSessionProviding, now: @escaping () -> Date = Date.init) {
        self.session = session
        self.now = now
    }

    func premiumAccessDecision() -> PremiumAccessDecision {
        Self.decision(for: session.subscriptionAccessSnapshot, now: now())
    }

    static func decision(for snapshot: SubscriptionAccessSnapshot, now: Date) -> PremiumAccessDecision {
        guard snapshot.isAuthenticated else { return .loginRequired }
        guard !snapshot.isLoading else { return .statusLoading }

        if snapshot.profile?.accessStatus == .trial,
           let trialEndsAt = snapshot.profile?.trialEndsAt,
           trialEndsAt > now {
            return .allowed
        }

        switch snapshot.subscriptionState {
        case .loading, .unknown:
            return .statusLoading
        case .failed:
            return .verificationFailed
        case .active:
            return .allowed
        case .notSubscribed, .expired, .cancelled:
            break
        }

        guard !snapshot.hasLoadingError else { return .verificationFailed }

        return .subscriptionRequired
    }
}
