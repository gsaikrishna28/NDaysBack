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
    var intelligentSuggestion: ActivitySuggestion?

    static let blank = ActivityDraft(
        title: "",
        customActionPhrase: "",
        lastCompletedAt: .now,
        notes: "",
        reminderEnabled: false,
        reminderIntervalDays: 30,
        intelligentSuggestion: nil
    )

    init(
        title: String,
        customActionPhrase: String,
        lastCompletedAt: Date,
        notes: String,
        reminderEnabled: Bool,
        reminderIntervalDays: Int,
        intelligentSuggestion: ActivitySuggestion? = nil
    ) {
        self.title = title
        self.customActionPhrase = customActionPhrase
        self.lastCompletedAt = lastCompletedAt
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalDays = reminderIntervalDays
        self.intelligentSuggestion = intelligentSuggestion
    }

    init(item: Item) {
        let suggestedPhrase = ActivitySuggestion.make(for: item.title).actionPhrase
        self.title = item.title
        self.customActionPhrase = item.actionPhrase == suggestedPhrase ? "" : item.actionPhrase
        self.lastCompletedAt = item.lastCompletedAt
        self.notes = item.notes
        self.reminderEnabled = item.reminderEnabled
        self.reminderIntervalDays = item.reminderIntervalDays
        self.intelligentSuggestion = nil
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var tint: Color {
        ItemTint.color(named: tintName)
    }

    var actionPhrase: String {
        let phrase = customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        return phrase.isEmpty ? suggestion.actionPhrase : phrase
    }

    var symbolName: String {
        suggestion.symbolName
    }

    var tintName: String {
        suggestion.tintName
    }

    var reminderSummary: String {
        reminderEnabled ? "A gentle reminder after \(reminderIntervalDays) days." : "No pings unless you ask."
    }

    func cleaned() -> ActivityDraft {
        ActivityDraft(
            title: ActivitySuggestion.displayTitle(for: title),
            customActionPhrase: customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines),
            lastCompletedAt: lastCompletedAt,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            reminderEnabled: reminderEnabled,
            reminderIntervalDays: reminderIntervalDays,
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
            reminderIntervalDays: cleanedDraft.reminderIntervalDays
        )
    }

    private var suggestion: ActivitySuggestion {
        intelligentSuggestion ?? ActivitySuggestion.make(for: title)
    }
}

