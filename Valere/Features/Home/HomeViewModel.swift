import Combine
import Foundation

@MainActor
final class HomeViewModel {
    enum State {
        case loading
        case guest
        case empty(Profile)
        case loaded(HomePresentation)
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
            self?.render(state)
        }
    }

    func refresh() {
        Task { await appSession.refresh() }
    }

    private func render(_ state: AppSession.State) {
        if state.isLoading {
            onStateChange?(.loading)
        } else if state.authUser == nil {
            onStateChange?(.guest)
        } else if let error = state.errorMessage, state.profile == nil {
            onStateChange?(.error(error))
        } else if let profile = state.profile {
            let completedTaskIDs = Set(state.taskProgress.filter { $0.status == .completed }.map(\.taskID))
            let suggestedTask = state.tasks
                .sorted { ($0.day, $0.orderIndex) < ($1.day, $1.orderIndex) }
                .first { !completedTaskIDs.contains($0.id) }

            let moduleItems = state.modules.map { module in
                let tasks = state.tasks.filter { $0.moduleID == module.id }
                let completed = tasks.filter { completedTaskIDs.contains($0.id) }.count
                return HomeModulePresentation(
                    title: module.title,
                    completedTasks: completed,
                    totalTasks: tasks.count
                )
            }

            if suggestedTask == nil, moduleItems.isEmpty {
                onStateChange?(.empty(profile))
            } else {
                onStateChange?(.loaded(HomePresentation(
                    profile: profile,
                    completedMissions: completedTaskIDs.count,
                    suggestedTask: suggestedTask,
                    modules: moduleItems
                )))
            }
        }
    }
}

struct HomePresentation {
    let profile: Profile
    let completedMissions: Int
    let suggestedTask: ModuleTask?
    let modules: [HomeModulePresentation]
}

struct HomeModulePresentation {
    let title: String
    let completedTasks: Int
    let totalTasks: Int

    var progress: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }
}
