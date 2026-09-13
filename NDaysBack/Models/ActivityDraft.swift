//
//  ActivityDraft.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

struct ActivityDraft {
    var title: String
    var customActionPhrase: String
    var lastCompletedAt: Date
    var notes: String
    var reminderEnabled: Bool
    var reminderIntervalDays: Int
    var challengeEnabled: Bool
    var challengeTargetCount: Int
    var challengeWeekdaysRawValue: Int
    var intelligentSuggestion: ActivitySuggestion?

    static let blank = ActivityDraft(
        title: "",
        customActionPhrase: "",
        lastCompletedAt: .now,
        notes: "",
        reminderEnabled: false,
        reminderIntervalDays: 30,
        challengeEnabled: false,
        challengeTargetCount: 100,
        challengeWeekdaysRawValue: ChallengeWeekdaySet.all.rawValue,
        intelligentSuggestion: nil
    )

    init(
        title: String,
        customActionPhrase: String,
        lastCompletedAt: Date,
        notes: String,
        reminderEnabled: Bool,
        reminderIntervalDays: Int,
        challengeEnabled: Bool,
        challengeTargetCount: Int,
        challengeWeekdaysRawValue: Int,
        intelligentSuggestion: ActivitySuggestion? = nil
    ) {
        self.title = title
        self.customActionPhrase = customActionPhrase
        self.lastCompletedAt = lastCompletedAt
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalDays = reminderIntervalDays
        self.challengeEnabled = challengeEnabled
        self.challengeTargetCount = challengeTargetCount
        self.challengeWeekdaysRawValue = challengeWeekdaysRawValue
        self.intelligentSuggestion = intelligentSuggestion
    }

    init(item: Item) {
        self.title = item.title
        self.customActionPhrase = item.actionPhrase
        self.lastCompletedAt = item.lastCompletedAt
        self.notes = item.notes
        self.reminderEnabled = item.reminderEnabled
        self.reminderIntervalDays = item.reminderIntervalDays
        self.challengeEnabled = item.challengeEnabled
        self.challengeTargetCount = item.challengeTargetCount
        self.challengeWeekdaysRawValue = item.challengeWeekdaysRawValue
        self.intelligentSuggestion = ActivitySuggestion(
            actionPhrase: item.actionPhrase,
            symbolName: item.symbolName,
            tintName: item.tintName
        )
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var tint: Color {
        ItemTint.color(named: tintName)
    }

    var actionPhrase: String {
        if challengeEnabled {
            return title.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let phrase = customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        if !phrase.isEmpty { return phrase }
        return intelligentSuggestion?.actionPhrase.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    var symbolName: String {
        if challengeEnabled {
            return "flag.fill"
        }

        return suggestion.symbolName
    }

    var tintName: String {
        if challengeEnabled {
            return "indigo"
        }

        return suggestion.tintName
    }

    var reminderSummary: String {
        reminderEnabled ? "A gentle reminder after \(reminderIntervalDays) days." : "No pings unless you ask."
    }

    var challengeWeekdays: ChallengeWeekdaySet {
        ChallengeWeekdaySet(rawValue: challengeWeekdaysRawValue).isEmpty
            ? .all
            : ChallengeWeekdaySet(rawValue: challengeWeekdaysRawValue)
    }

    var challengeSummary: String {
        guard challengeEnabled else { return "Keep this as a regular days-since activity." }
        return "\(challengeTargetCount) tracked days on \(challengeWeekdays.summary.lowercased())."
    }

    func cleaned() -> ActivityDraft {
        let cleanedWeekdays = ChallengeWeekdaySet(rawValue: challengeWeekdaysRawValue).isEmpty
            ? ChallengeWeekdaySet.all.rawValue
            : ChallengeWeekdaySet(rawValue: challengeWeekdaysRawValue).normalizedRawValue

        return ActivityDraft(
            title: ActivitySuggestion.displayTitle(for: title),
            customActionPhrase: customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines),
            lastCompletedAt: lastCompletedAt,
            notes: challengeEnabled ? "" : notes.trimmingCharacters(in: .whitespacesAndNewlines),
            reminderEnabled: reminderEnabled,
            reminderIntervalDays: reminderIntervalDays,
            challengeEnabled: challengeEnabled,
            challengeTargetCount: min(max(challengeTargetCount, 1), 999),
            challengeWeekdaysRawValue: cleanedWeekdays,
            intelligentSuggestion: intelligentSuggestion
        )
    }

    func makeItem() -> Item {
        let cleanedDraft = cleaned()

        return Item(
            title: cleanedDraft.title,
            actionPhrase: cleanedDraft.actionPhrase,
            symbolName: cleanedDraft.symbolName,
            tintName: cleanedDraft.tintName,
            lastCompletedAt: cleanedDraft.lastCompletedAt,
            notes: cleanedDraft.notes,
            reminderEnabled: cleanedDraft.reminderEnabled,
            reminderIntervalDays: cleanedDraft.reminderIntervalDays,
            challengeEnabled: cleanedDraft.challengeEnabled,
            challengeTargetCount: cleanedDraft.challengeTargetCount,
            challengeWeekdaysRawValue: cleanedDraft.challengeWeekdaysRawValue,
            logs: cleanedDraft.challengeEnabled ? [] : nil
        )
    }

    private var suggestion: ActivitySuggestion {
        intelligentSuggestion ?? ActivitySuggestion.fallback(for: title)
    }
}
