import Foundation

struct ModuleUnlockRule: Identifiable {
    let id: UUID
    let moduleID: UUID
    let requiredPreviousModuleID: UUID?
    let requiresSubscription: Bool
    let requiredMinimumDays: Int
    let requiredTasksCompleted: Int
    let requiredReflectionsCompleted: Int
    let requiredLevel: Int
    let createdAt: Date
    let updatedAt: Date
}
