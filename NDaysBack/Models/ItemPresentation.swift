//
//  ItemPresentation.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import Foundation
import SwiftUI

struct ItemTint: Identifiable {
    let name: String
    let color: Color

    var id: String { name }

    static let all = [
        ItemTint(name: "teal", color: .teal),
        ItemTint(name: "blue", color: .blue),
        ItemTint(name: "pink", color: .pink),
        ItemTint(name: "amber", color: .orange),
        ItemTint(name: "green", color: .green),
        ItemTint(name: "indigo", color: .indigo)
    ]

    static func color(named name: String) -> Color {
        all.first { $0.name == name }?.color ?? .accentColor
    }
}

extension Item {
    var tint: Color {
        ItemTint.color(named: tintName)
    }

    var daysBack: DaysBackValue {
        DaysBackValue(date: lastCompletedAt)
    }

    var timelineSentence: String {
        guard logCount > 0 else { return "No memories logged yet." }
        return "You \(actionPhrase) \(daysBack.sentenceLabel)."
    }

    var sortedLogs: [ActivityLog] {
        (logs ?? []).sorted { $0.completedAt > $1.completedAt }
    }

    var latestNote: String {
        guard let latestLog = sortedLogs.first else {
            return ""
        }

        let logNote = latestLog.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !logNote.isEmpty { return logNote }

        guard latestLog.completedAt == lastCompletedAt else { return "" }
        return notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var logCount: Int {
        logs?.count ?? 0
    }

    var historySummary: String {
        switch logCount {
        case 0:
            return "No memories yet"
        case 1:
            return "1 memory saved"
        default:
            return "\(logCount) memories saved"
        }
    }

    func matchesSearch(_ query: String) -> Bool {
        let searchTerms = query
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)

        guard !searchTerms.isEmpty else { return true }

        let searchableText = ([title, actionPhrase, notes] + sortedLogs.map(\.note))
            .joined(separator: " ")

        return searchTerms.allSatisfy { term in
            searchableText.range(
                of: term,
                options: [.caseInsensitive, .diacriticInsensitive]
            ) != nil
        }
    }

    var reminderSummary: String {
        guard logCount > 0 else { return "Log once to start reminders" }
        guard reminderEnabled else { return "No reminder set" }
        guard let nextReminderDate else { return "Reminder ready" }

        let daysUntil = DaysUntilValue(date: nextReminderDate)
        return "Nudge \(daysUntil.sentenceLabel)"
    }

    func addLog(_ log: ActivityLog) {
        var existingLogs = logs ?? []
        log.item = self
        existingLogs.append(log)
        logs = existingLogs
    }

    func removeLog(_ log: ActivityLog) {
        logs = (logs ?? []).filter { $0 !== log }
    }

    func syncLastCompletedAtFromLogs() {
        if let latestDate = sortedLogs.first?.completedAt {
            lastCompletedAt = latestDate
        }
    }
}

struct DaysBackValue {
    let days: Int

    init(date: Date, calendar: Calendar = .current, now: Date = .now) {
        let startDate = calendar.startOfDay(for: date)
        let startNow = calendar.startOfDay(for: now)
        days = max(0, calendar.dateComponents([.day], from: startDate, to: startNow).day ?? 0)
    }

    var sentenceLabel: String {
        switch days {
        case 0:
            return "today"
        case 1:
            return "1 day ago"
        default:
            return "\(days) days ago"
        }
    }

    var shortLabel: String {
        switch days {
        case 0:
            return "Today"
        case 1:
            return "1 day"
        default:
            return "\(days) days"
        }
    }
}

private struct DaysUntilValue {
    let days: Int

    init(date: Date, calendar: Calendar = .current, now: Date = .now) {
        let startDate = calendar.startOfDay(for: date)
        let startNow = calendar.startOfDay(for: now)
        days = max(0, calendar.dateComponents([.day], from: startNow, to: startDate).day ?? 0)
    }

    var sentenceLabel: String {
        switch days {
        case 0:
            return "today"
        case 1:
            return "tomorrow"
        default:
            return "in \(days) days"
        }
    }
}
