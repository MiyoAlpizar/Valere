import Combine
import Foundation

@MainActor
final class ProfileViewModel {
    enum State {
        case loading
        case guest
        case loaded(ProfilePresentation)
        case error(String)
    }

    var onStateChange: ((State) -> Void)?
    private let appSession: AppSession
    private var cancellable: AnyCancellable?

    init(appSession: AppSession) {
        self.appSession = appSession
    }

    func start() {
        cancellable = appSession.$state.sink { [weak self] state in
            if state.isLoading {
                self?.onStateChange?(.loading)
            } else if state.authUser == nil {
                self?.onStateChange?(.guest)
            } else if let profile = state.profile, let user = state.authUser {
                self?.onStateChange?(.loaded(ProfilePresentation(
                    profile: profile,
                    email: user.email,
                    completedMissions: state.taskProgress.filter { $0.status == .completed }.count,
                    completedModules: state.moduleProgress.filter { $0.status == .completed }.count,
                    unlockedBadges: state.badges.filter(\.isUnlocked).count,
                    subscriptionState: state.subscriptionState
                )))
            } else if let error = state.errorMessage {
                self?.onStateChange?(.error(error))
            }
        }
    }

    func refresh() { Task { await appSession.refresh() } }
    func refreshSubscription() { Task { await appSession.refreshSubscriptionStatus() } }
    func restorePurchases() async -> Bool { await appSession.restorePurchases() }
}

struct ProfilePresentation {
    let profile: Profile
    let email: String
    let completedMissions: Int
    let completedModules: Int
    let unlockedBadges: Int
    let subscriptionState: SubscriptionState

    var displayName: String? {
        profile.displayName?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
    }

    var subscriptionName: String {
        switch subscriptionState {
        case .active:
            return "Valere Premium"
        case .loading, .unknown:
            return "Verificando suscripción"
        case .failed:
            return "Suscripción no disponible"
        case .expired:
            return "Suscripción expirada"
        case .cancelled:
            return "Suscripción cancelada"
        case .notSubscribed:
            if profile.accessStatus == .trial,
               let trialEndsAt = profile.trialEndsAt,
               trialEndsAt > Date() {
                return "Periodo de prueba"
            }
            return "Sin suscripción activa"
        }
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
