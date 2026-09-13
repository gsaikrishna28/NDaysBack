//
//  ActivitySuggestion.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import Foundation

struct ActivitySuggestion: Codable, Equatable {
    let actionPhrase: String
    let symbolName: String
    let tintName: String
    let reminderIntervalDays: Int?

    static let allowedSymbolNames = [
        "airplane",
        "basket.fill",
        "bed.double.fill",
        "book.fill",
        "briefcase.fill",
        "camera.fill",
        "car.fill",
        "cart.fill",
        "creditcard.fill",
        "cross.case.fill",
        "cup.and.saucer.fill",
        "drop.fill",
        "dumbbell.fill",
        "figure.mind.and.body",
        "figure.run",
        "figure.walk",
        "film.fill",
        "fork.knife",
        "fuelpump.fill",
        "gamecontroller.fill",
        "leaf.fill",
        "mug.fill",
        "music.note",
        "pawprint.fill",
        "phone.fill",
        "pills.fill",
        "person.2.fill",
        "scissors",
        "sparkles",
        "trash.fill",
        "washer.fill",
        "wrench.and.screwdriver.fill"
    ]

    static let allowedTintNames = [
        "amber",
        "blue",
        "green",
        "indigo",
        "pink",
        "teal"
    ]

    init(actionPhrase: String, symbolName: String, tintName: String, reminderIntervalDays: Int? = nil) {
        self.actionPhrase = actionPhrase
        self.symbolName = symbolName
        self.tintName = tintName
        self.reminderIntervalDays = reminderIntervalDays
    }

    static func fallback(for rawTitle: String) -> ActivitySuggestion {
        let title = normalized(rawTitle).lowercased()

        return ActivitySuggestion(
            actionPhrase: "",
            symbolName: "sparkles",
            tintName: tintName(for: title)
        )
    }

    static func displayTitle(for rawTitle: String) -> String {
        let title = normalized(rawTitle)
        guard !title.contains(where: { $0.isUppercase }) else { return title }
        return title.localizedCapitalized
    }

    private static func normalized(_ rawTitle: String) -> String {
        rawTitle
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func tintName(for title: String) -> String {
        let palette = ItemTint.all.map(\.name)
        let total = title.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[total % palette.count]
    }
}
