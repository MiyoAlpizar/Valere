//
//  AppSession.swift
//  Valere
//

import Combine
import Foundation

@MainActor
final class AppSession: ObservableObject, SubscriptionSessionProviding {
    struct State {
        var authUser: AuthUser?
        var profile: Profile?
        var modules: [ValereModule] = []
        var tasks: [ModuleTask] = []
        var moduleProgress: [UserModuleProgress] = []
        var taskProgress: [UserTaskProgress] = []
        var badges: [Badge] = []
        var userBadges: [UserBadge] = []
        var subscriptionState: SubscriptionState = .unknown
        var isLoading = false
        var errorMessage: String?

        static let empty = State()
    }

    @Published private(set) var state: State = .empty

    var authUser: AuthUser? { state.authUser }
    var profile: Profile? { state.profile }
    var currentXP: Int? { state.profile?.currentXP }
    var currentLevel: Int? { state.profile?.currentLevel }
    var moduleProgress: [UserModuleProgress] { state.moduleProgress }
    var taskProgress: [UserTaskProgress] { state.taskProgress }
    var badges: [Badge] { state.badges }
    var subscriptionState: SubscriptionState { state.subscriptionState }

    private let authService: AuthService
    private let profileService: ProfileService
    private let modulesRepository: ModulesRepositoryProtocol
    private let progressRepository: UserProgressRepositoryProtocol
    private let badgesRepository: BadgesRepositoryProtocol
    private let subscriptionManager: StoreKitSubscriptionManager
    private var subscriptionStateCancellable: AnyCancellable?

    init(
        authService: AuthService,
        profileService: ProfileService,
        modulesRepository: ModulesRepositoryProtocol,
        progressRepository: UserProgressRepositoryProtocol,
        badgesRepository: BadgesRepositoryProtocol,
        subscriptionManager: StoreKitSubscriptionManager
    ) {
        self.authService = authService
        self.profileService = profileService
        self.modulesRepository = modulesRepository
        self.progressRepository = progressRepository
        self.badgesRepository = badgesRepository
        self.subscriptionManager = subscriptionManager
    }

    @discardableResult
    func refresh() async -> Bool {
        state.isLoading = true
        state.errorMessage = nil

        guard let user = await authService.getCurrentUser() else {
            clear()
            return false
        }

        do {
            async let profile = profileService.fetchCurrentProfile(userId: user.id)
            async let modules = modulesRepository.fetchActiveModules()
            async let moduleProgress = progressRepository.fetchModuleProgress(userID: user.id)
            async let taskProgress = progressRepository.fetchTaskProgress(userID: user.id)
            async let badgeCatalog = badgesRepository.fetchBadges()
            async let userBadges = badgesRepository.fetchUserBadges(userID: user.id)

            let loadedProfile = try await profile
            let loadedModules = try await modules
            let loadedModuleProgress = try await moduleProgress
            let loadedTaskProgress = try await taskProgress
            let loadedBadgeCatalog = try await badgeCatalog
            let loadedUserBadges = try await userBadges
            let unlockedBadgeIDs = Set(loadedUserBadges.map(\.badgeID))
            let resolvedBadges = loadedBadgeCatalog.map { badge in
                Badge(
                    id: badge.id,
                    title: badge.title,
                    description: badge.description,
                    systemImageName: badge.systemImageName,
                    isUnlocked: unlockedBadgeIDs.contains(badge.id),
                    unlockCondition: badge.unlockCondition,
                    xpReward: badge.xpReward
                )
            }
            let loadedTasks = try await fetchTasks(for: loadedModules)

            await subscriptionManager.refreshSubscriptionStatus()

            state = State(
                authUser: user,
                profile: loadedProfile,
                modules: loadedModules,
                tasks: loadedTasks,
                moduleProgress: loadedModuleProgress,
                taskProgress: loadedTaskProgress,
                badges: resolvedBadges,
                userBadges: loadedUserBadges,
                subscriptionState: subscriptionManager.subscriptionState,
                isLoading: false,
                errorMessage: nil
            )
            return true
        } catch {
            state.authUser = user
            state.isLoading = false
            state.errorMessage = error.localizedDescription
            return false
        }
    }

    func refreshSubscriptionStatus() async {
        await subscriptionManager.refreshSubscriptionStatus()
        state.subscriptionState = subscriptionManager.subscriptionState
    }

    func startSubscriptionObservation() {
        guard subscriptionStateCancellable == nil else { return }
        subscriptionManager.startListeningForTransactions()
        subscriptionStateCancellable = subscriptionManager.$subscriptionState
            .removeDuplicates(by: { $0.debugName == $1.debugName })
            .sink { [weak self] subscriptionState in
                guard let self else { return }
                self.state.subscriptionState = subscriptionState
                Self.logSubscriptionChange(subscriptionState)
            }
    }

    func purchaseMonthlySubscription() async -> PurchaseSubscriptionResult {
        let result = await subscriptionManager.purchaseMonthlySubscription()
        await subscriptionManager.refreshSubscriptionStatus()
        state.subscriptionState = subscriptionManager.subscriptionState
        return result
    }

    func restorePurchases() async -> Bool {
        let restored = await subscriptionManager.restorePurchases()
        state.subscriptionState = subscriptionManager.subscriptionState
        return restored
    }

    func clear() {
        state = .empty
    }

    var subscriptionAccessSnapshot: SubscriptionAccessSnapshot {
        SubscriptionAccessSnapshot(
            isAuthenticated: state.authUser != nil,
            profile: state.profile,
            subscriptionState: state.subscriptionState,
            isLoading: state.isLoading,
            hasLoadingError: state.errorMessage != nil
        )
    }

    private func fetchTasks(for modules: [ValereModule]) async throws -> [ModuleTask] {
        var tasks: [ModuleTask] = []
        for module in modules {
            tasks.append(contentsOf: try await modulesRepository.fetchTasks(moduleID: module.id))
        }
        return tasks
    }

    private static func logSubscriptionChange(_ state: SubscriptionState) {
        #if DEBUG
        print("[Subscription] State changed: \(state.debugName)")
        #endif
    }
}

private extension SubscriptionState {
    var debugName: String {
        switch self {
        case .unknown: return "unknown"
        case .loading: return "loading"
        case .notSubscribed: return "not_subscribed"
        case .active: return "active"
        case .expired: return "expired"
        case .cancelled: return "cancelled"
        case .failed: return "failed"
        }
    }
}
