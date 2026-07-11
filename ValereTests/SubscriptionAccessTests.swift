import Foundation
import Testing
@testable import Valere

@MainActor
struct SubscriptionAccessTests {
    private let now = Date(timeIntervalSince1970: 2_000_000_000)

    @Test func guestCannotAccessPremium() {
        #expect(decision(authenticated: false, profile: nil, storeKit: .notSubscribed) == .loginRequired)
    }

    @Test func userWithoutSubscriptionCannotAccessPremium() {
        #expect(decision(profile: profile(status: .active), storeKit: .notSubscribed) == .subscriptionRequired)
    }

    @Test func activeTrialCanAccessPremium() {
        let trial = profile(status: .trial, trialEndsAt: now.addingTimeInterval(3600))
        #expect(decision(profile: trial, storeKit: .notSubscribed) == .allowed)
    }

    @Test func activeStoreKitSubscriptionCanAccessPremium() {
        #expect(decision(profile: profile(status: .active), storeKit: .active(productID: "monthly", originalTransactionID: nil, latestTransactionID: nil)) == .allowed)
    }

    @Test func expiredSubscriptionCannotAccessPremium() {
        #expect(decision(profile: profile(status: .expired), storeKit: .expired) == .subscriptionRequired)
    }

    @Test func revokedCancellationCannotAccessWithoutKnownEffectiveExpiration() {
        #expect(decision(profile: profile(status: .cancelled), storeKit: .cancelled) == .subscriptionRequired)
    }

    @Test func unknownStatusFailsClosed() {
        #expect(decision(profile: profile(status: .active), storeKit: .unknown) == .statusLoading)
    }

    @Test func failedStatusFailsClosed() {
        #expect(decision(profile: profile(status: .active), storeKit: .failed("not exposed")) == .verificationFailed)
    }

    @Test func sessionLoadingErrorFailsClosed() {
        let value = SubscriptionAccessSnapshot(
            isAuthenticated: true,
            profile: profile(status: .active),
            subscriptionState: .notSubscribed,
            isLoading: false,
            hasLoadingError: true
        )
        #expect(AppSessionSubscriptionStatusProvider.decision(for: value, now: now) == .verificationFailed)
    }

    @Test func restorationFollowedByActiveEntitlementAllowsAccess() {
        let session = FakeSubscriptionSession(snapshot: snapshot(profile: profile(status: .active), storeKit: .notSubscribed))
        let provider = AppSessionSubscriptionStatusProvider(session: session, now: { now })
        #expect(provider.premiumAccessDecision() == .subscriptionRequired)

        session.snapshot = snapshot(
            profile: profile(status: .active),
            storeKit: .active(productID: "monthly", originalTransactionID: nil, latestTransactionID: nil)
        )
        #expect(provider.premiumAccessDecision() == .allowed)
    }

    private func decision(
        authenticated: Bool = true,
        profile: Profile?,
        storeKit: SubscriptionState
    ) -> PremiumAccessDecision {
        let session = FakeSubscriptionSession(snapshot: snapshot(authenticated: authenticated, profile: profile, storeKit: storeKit))
        return AppSessionSubscriptionStatusProvider(session: session, now: { now }).premiumAccessDecision()
    }

    private func snapshot(
        authenticated: Bool = true,
        profile: Profile?,
        storeKit: SubscriptionState
    ) -> SubscriptionAccessSnapshot {
        SubscriptionAccessSnapshot(
            isAuthenticated: authenticated,
            profile: profile,
            subscriptionState: storeKit,
            isLoading: false,
            hasLoadingError: false
        )
    }

    private func profile(status: AccessStatus, trialEndsAt: Date? = nil) -> Profile {
        Profile(
            id: UUID(), email: "fixture@example.invalid", displayName: nil, avatarURL: nil,
            currentXP: 0, currentLevel: 1, currentStreak: 0, accessStatus: status,
            trialStartedAt: trialEndsAt.map { $0.addingTimeInterval(-7200) }, trialEndsAt: trialEndsAt,
            appleOriginalTransactionID: nil, appleLatestTransactionID: nil, appleProductID: nil,
            subscriptionSyncedAt: nil, createdAt: now, updatedAt: now
        )
    }
}

@MainActor
private final class FakeSubscriptionSession: SubscriptionSessionProviding {
    var snapshot: SubscriptionAccessSnapshot
    var subscriptionAccessSnapshot: SubscriptionAccessSnapshot { snapshot }
    init(snapshot: SubscriptionAccessSnapshot) { self.snapshot = snapshot }
}

@MainActor
struct CompleteTaskSubscriptionTests {
    @Test func freeMissionCompletesWithoutSubscription() async throws {
        let fixture = CompleteTaskFixture(requiresSubscription: false, decision: .subscriptionRequired)
        try await fixture.useCase.execute(userID: fixture.userID, taskID: fixture.task.id)
        #expect(fixture.progress.didCompleteTask)
    }

    @Test func premiumMissionCompletesWithActiveSubscription() async throws {
        let fixture = CompleteTaskFixture(requiresSubscription: true, decision: .allowed)
        try await fixture.useCase.execute(userID: fixture.userID, taskID: fixture.task.id)
        #expect(fixture.progress.didCompleteTask)
    }

    @Test func premiumMissionWithoutSubscriptionIsRejected() async {
        let fixture = CompleteTaskFixture(requiresSubscription: true, decision: .subscriptionRequired)
        await #expect(throws: RepositoryError.premiumAccessRequired) {
            try await fixture.useCase.execute(userID: fixture.userID, taskID: fixture.task.id)
        }
        #expect(!fixture.progress.didCompleteTask)
    }
}

@MainActor
private final class CompleteTaskFixture {
    let userID = UUID()
    let task: ModuleTask
    let progress: FakeProgressRepository
    let useCase: CompleteTaskUseCase

    init(requiresSubscription: Bool, decision: PremiumAccessDecision) {
        let moduleID = UUID()
        let now = Date()
        task = ModuleTask(
            id: UUID(), moduleID: moduleID, day: 1, title: "Fixture", description: "Fixture",
            objective: nil, howToComplete: nil, examples: nil, xpReward: 10, orderIndex: 1,
            isRequired: false, minimumFeedbackCharacters: 0, isActive: true, createdAt: now, updatedAt: now
        )
        let module = ValereModule(
            id: moduleID, title: "Fixture", subtitle: nil, description: nil, videoURL: nil,
            orderIndex: 1, isActive: true, requiredLevel: 1, minimumDays: 1, createdAt: now, updatedAt: now
        )
        let modules = FakeModulesRepository(module: module, task: task, requiresSubscription: requiresSubscription)
        let progress = FakeProgressRepository(userID: userID, now: now)
        self.progress = progress
        useCase = CompleteTaskUseCase(
            modulesRepository: modules,
            progressRepository: progress,
            badgesRepository: FakeBadgesRepository(),
            levelsRepository: FakeLevelsRepository(now: now),
            subscriptionStatusProvider: FixedSubscriptionProvider(decision: decision)
        )
    }
}

@MainActor
private final class FixedSubscriptionProvider: SubscriptionStatusProviderProtocol {
    let decision: PremiumAccessDecision
    init(decision: PremiumAccessDecision) { self.decision = decision }
    func premiumAccessDecision() -> PremiumAccessDecision { decision }
}

private final class FakeModulesRepository: ModulesRepositoryProtocol {
    let module: ValereModule
    let task: ModuleTask
    let requiresSubscription: Bool
    init(module: ValereModule, task: ModuleTask, requiresSubscription: Bool) {
        self.module = module; self.task = task; self.requiresSubscription = requiresSubscription
    }
    func fetchModules() async throws -> [ValereModule] { [module] }
    func fetchActiveModules() async throws -> [ValereModule] { [module] }
    func fetchModule(id: UUID) async throws -> ValereModule { module }
    func fetchLessons(moduleID: UUID) async throws -> [ModuleLesson] { [] }
    func fetchTasks(moduleID: UUID) async throws -> [ModuleTask] { [task] }
    func fetchTask(id: UUID) async throws -> ModuleTask { task }
    func fetchUnlockRule(moduleID: UUID) async throws -> ModuleUnlockRule? {
        ModuleUnlockRule(
            id: UUID(), moduleID: moduleID, requiredPreviousModuleID: nil,
            requiresSubscription: requiresSubscription, requiredMinimumDays: 1,
            requiredTasksCompleted: 0, requiredReflectionsCompleted: 0, requiredLevel: 1,
            createdAt: module.createdAt, updatedAt: module.updatedAt
        )
    }
    func fetchReflectionQuestions(moduleID: UUID) async throws -> [ReflectionQuestion] { [] }
    func fetchReflectionQuestions(moduleID: UUID, day: Int) async throws -> [ReflectionQuestion] { [] }
}

private final class FakeProgressRepository: UserProgressRepositoryProtocol {
    let userID: UUID
    let now: Date
    var didCompleteTask = false
    init(userID: UUID, now: Date) { self.userID = userID; self.now = now }
    func fetchProfile(userID: UUID) async throws -> UserProfile {
        UserProfile(id: userID, email: "fixture@example.invalid", displayName: nil, avatarURL: nil, currentXP: 0, currentLevel: 1, currentStreak: 0, createdAt: now, updatedAt: now)
    }
    func updateProfile(userID: UUID, currentXP: Int?, currentLevel: Int?, currentStreak: Int?) async throws {}
    func fetchModuleProgress(userID: UUID) async throws -> [UserModuleProgress] { [] }
    func upsertModuleProgress(userID: UUID, moduleID: UUID, status: UserProgressStatus, startedAt: Date?, completedAt: Date?) async throws {}
    func fetchTaskProgress(userID: UUID) async throws -> [UserTaskProgress] { [] }
    func fetchTaskProgress(userID: UUID, moduleID: UUID) async throws -> [UserTaskProgress] { [] }
    func fetchTaskProgress(userID: UUID, moduleID: UUID, progressDate: Date) async throws -> [UserTaskProgress] { [] }
    func upsertTaskProgress(userID: UUID, moduleID: UUID, taskID: UUID, status: UserProgressStatus, progressDate: Date, completedAt: Date?) async throws { didCompleteTask = true }
    func fetchReflections(userID: UUID, moduleID: UUID) async throws -> [UserReflection] { [] }
    func saveReflection(userID: UUID, moduleID: UUID, taskDay: Int, questionID: UUID, answer: String) async throws {}
    func fetchTaskReflectionQuestions(taskID: UUID) async throws -> [TaskReflectionQuestion] { [] }
    func fetchTaskReflectionQuestions(moduleID: UUID, day: Int) async throws -> [TaskReflectionQuestion] { [] }
    func fetchTaskReflectionAnswers(userID: UUID, moduleID: UUID) async throws -> [UserTaskReflectionAnswerDTO] { [] }
    func upsertTaskReflectionAnswers(_ answers: [UserTaskReflectionAnswerUpsertDTO]) async throws {}
}

private final class FakeBadgesRepository: BadgesRepositoryProtocol {
    func fetchBadges() async throws -> [Badge] { [] }
    func fetchUserBadges(userID: UUID) async throws -> [UserBadge] { [] }
    func unlockBadge(userID: UUID, badgeID: UUID) async throws {}
}

private final class FakeLevelsRepository: LevelsRepositoryProtocol {
    let now: Date
    init(now: Date) { self.now = now }
    func fetchLevels() async throws -> [LevelDefinition] {
        [LevelDefinition(id: UUID(), levelNumber: 1, title: "Fixture", minXP: 0, maxXP: nil, createdAt: now, updatedAt: now)]
    }
}
