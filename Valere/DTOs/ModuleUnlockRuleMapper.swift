import Foundation

enum ModuleUnlockRuleMapper {
    static func map(_ dto: ModuleUnlockRuleDTO) -> ModuleUnlockRule {
        ModuleUnlockRule(
            id: dto.id,
            moduleID: dto.moduleId,
            requiredPreviousModuleID: dto.requiredPreviousModuleId,
            requiresSubscription: dto.requiresSubscription,
            requiredMinimumDays: dto.requiredMinimumDays,
            requiredTasksCompleted: dto.requiredTasksCompleted,
            requiredReflectionsCompleted: dto.requiredReflectionsCompleted,
            requiredLevel: dto.requiredLevel,
            createdAt: dto.createdAt,
            updatedAt: dto.updatedAt
        )
    }
}
