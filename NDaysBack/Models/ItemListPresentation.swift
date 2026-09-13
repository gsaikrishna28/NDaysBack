//
//  ItemListPresentation.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import Foundation

enum ReminderDueStatus: Equatable {
    case overdue(days: Int)
    case dueToday
    case upcoming(days: Int)
    case none

    var compactLabel: String? {
        switch self {
        case .overdue(let days):
            return "\(days)d late"
        case .dueToday:
            return "Today"
        case .upcoming(let days):
            return days == 1 ? "Tomorrow" : "\(days)d"
        case .none:
            return nil
        }
    }

    var accessibilityLabel: String? {
        switch self {
        case .overdue(let days):
            return days == 1 ? "Overdue by 1 day" : "Overdue by \(days) days"
        case .dueToday:
            return "Due today"
        case .upcoming(let days):
            return days == 1 ? "Due tomorrow" : "Due in \(days) days"
        case .none:
            return nil
        }
    }

    var isActionable: Bool {
        switch self {
        case .overdue, .dueToday:
            return true
        case .upcoming, .none:
            return false
        }
    }
}

extension Item {
    var cardTitle: String {
        guard !challengeEnabled else { return title }

        let generatedPhrase = actionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        return generatedPhrase.isEmpty ? title : generatedPhrase.sentenceCased
    }

    var lastLoggedAtLabel: String {
        guard logCount > 0 else { return "No memories yet" }
        return lastCompletedAt.formatted(date: .abbreviated, time: .omitted)
    }

    var compactMetadata: String {
        if let challengeProgress {
            return "\(challengeProgress.targetDays)-day challenge • \(challengeProgress.scheduleSummary)"
        }

        guard logCount > 0 else { return "No memories yet" }
        return "\(compactLastLoggedAtLabel) • \(compactHistorySummary)"
    }

    var compactLastLoggedAtLabel: String {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: .now)
        let loggedYear = calendar.component(.year, from: lastCompletedAt)

        if loggedYear == currentYear {
            return lastCompletedAt.formatted(.dateTime.month(.abbreviated).day())
        }

        return lastCompletedAt.formatted(.dateTime.month(.abbreviated).day().year())
    }

    var compactHistorySummary: String {
        switch logCount {
        case 1:
            return "1 memory"
        default:
            return "\(logCount) memories"
        }
    }

    var compactDaysBackLabel: String {
        if let challengeProgress {
            return "\(challengeProgress.displayedCompletedDays)/\(challengeProgress.targetDays)"
        }

        guard logCount > 0 else { return "New" }

        switch daysBack.days {
        case 0:
            return "Logged today"
        case 1:
            return "1d ago"
        default:
            return "\(daysBack.days)d ago"
        }
    }

    var daysBackAccessibilityLabel: String {
        if let challengeProgress {
            return challengeProgress.accessibilityLabel
        }

        guard logCount > 0 else { return "New activity" }
        return daysBack.sentenceLabel
    }

    var reminderDueStatus: ReminderDueStatus {
        reminderDueStatus(calendar: .current, now: .now)
    }

    func reminderDueStatus(calendar: Calendar, now: Date) -> ReminderDueStatus {
        guard reminderEnabled,
              logCount > 0,
              let nextReminderDate
        else {
            return .none
        }

        let dueDay = calendar.startOfDay(for: nextReminderDate)
        let today = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: today, to: dueDay).day ?? 0

        if days < 0 {
            return .overdue(days: abs(days))
        }

        if days == 0 {
            return .dueToday
        }

        return .upcoming(days: days)
    }

    var reminderStatusLabel: String? {
        reminderDueStatus.compactLabel
    }

    var reminderStatusAccessibilityLabel: String? {
        reminderDueStatus.accessibilityLabel
    }

    var reminderSortGroup: Int {
        switch reminderDueStatus {
        case .overdue:
            return 0
        case .dueToday:
            return 1
        case .upcoming:
            return 2
        case .none:
            return 3
        }
    }
}

private extension String {
    var sentenceCased: String {
        guard let first else { return self }
        return first.uppercased() + String(dropFirst())
    }
}
