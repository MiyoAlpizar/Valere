import Combine
import Foundation

@MainActor
final class AchievementsViewModel {
    enum State {
        case loading
        case guest
        case empty
        case loaded([Badge])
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
            } else if let error = state.errorMessage, state.badges.isEmpty {
                self?.onStateChange?(.error(error))
            } else if state.badges.isEmpty {
                self?.onStateChange?(.empty)
            } else {
                self?.onStateChange?(.loaded(state.badges))
            }
        }
    }

    func refresh() {
        Task { await appSession.refresh() }
    }
}
