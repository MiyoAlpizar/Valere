//
//  ModuleDailyProgressRules.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct ModuleDailyProgressSummary {
    let completedDays: Int
    let currentAvailableDay: Int
    let canCompleteToday: Bool
    let nextAvailableDate: Date?
    let completedTaskIDs: Set<UUID>
}

enum ModuleTaskAvailability: Equatable {
    case locked
    case unlocked
    case completed
}

enum ModuleDailyProgressRules {
    static func summary(
        tasks: [ModuleTask],
        progress: [UserTaskProgress],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> ModuleDailyProgressSummary {
        let completedProgress = progress.filter { $0.status == .completed }
        let completedTaskIDs = Set(completedProgress.map(\.taskID))
        let completedDays = tasks
            .filter { completedTaskIDs.contains($0.id) }
            .map(\.day)
            .reduce(into: Set<Int>()) { $0.insert($1) }
            .count
        let completedToday = completedProgress.contains {
            calendar.isDate($0.progressDate, inSameDayAs: today)
        }
        let nextDate = completedToday ? calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: today)) : nil
        let nextDay = min(completedDays + 1, max(tasks.count, 1))

        return ModuleDailyProgressSummary(
            completedDays: completedDays,
            currentAvailableDay: nextDay,
            canCompleteToday: !completedToday,
            nextAvailableDate: nextDate,
            completedTaskIDs: completedTaskIDs
        )
    }

    static func availability(
        for task: ModuleTask,
        tasks: [ModuleTask],
        progress: [UserTaskProgress],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> ModuleTaskAvailability {
        
        return .unlocked
        
        let summary = summary(tasks: tasks, progress: progress, today: today, calendar: calendar)

        if summary.completedTaskIDs.contains(task.id) {
            return .completed
        }

        guard summary.canCompleteToday, task.day == summary.currentAvailableDay else {
            return .locked
        }

        let previousRequiredTasks = tasks.filter { $0.isRequired && $0.day < task.day }
        let completedPreviousTasks = previousRequiredTasks.allSatisfy {
            summary.completedTaskIDs.contains($0.id)
        }

        return completedPreviousTasks ? .unlocked : .locked
    }
}
