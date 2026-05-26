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

    static func make(for rawTitle: String) -> ActivitySuggestion {
        let title = normalized(rawTitle)
        let lowercased = title.lowercased()

        if matches(lowercased, "salon", "haircut", "hair cut", "barber", "spa", "massage", "nails", "manicure", "pedicure") {
            return ActivitySuggestion(actionPhrase: "went to the salon", symbolName: "scissors", tintName: "pink")
        }

        if matches(lowercased, "beer", "wine", "cocktail", "drink", "bar") {
            return ActivitySuggestion(actionPhrase: "drank beer", symbolName: "mug.fill", tintName: "amber")
        }

        if matches(lowercased, "coffee", "tea", "latte", "cafe") {
            return ActivitySuggestion(actionPhrase: "drank coffee", symbolName: "cup.and.saucer.fill", tintName: "amber")
        }

        if matches(lowercased, "water") {
            return ActivitySuggestion(actionPhrase: "drank water", symbolName: "drop.fill", tintName: "blue")
        }

        if matches(lowercased, "movie", "film", "cinema", "theater", "show") {
            return ActivitySuggestion(actionPhrase: "watched a movie", symbolName: "film.fill", tintName: "indigo")
        }

        if matches(lowercased, "restaurant", "dinner", "lunch", "brunch", "breakfast", "takeout", "take out", "food") {
            return ActivitySuggestion(actionPhrase: "ate at a restaurant", symbolName: "fork.knife", tintName: "amber")
        }

        if matches(lowercased, "read", "book", "reading") {
            return ActivitySuggestion(actionPhrase: "read a book", symbolName: "book.fill", tintName: "green")
        }

        if matches(lowercased, "study", "learn", "course", "class", "homework") {
            return ActivitySuggestion(actionPhrase: "studied", symbolName: "graduationcap.fill", tintName: "indigo")
        }

        if matches(lowercased, "gym", "workout", "exercise", "lift", "weights") {
            return ActivitySuggestion(actionPhrase: "worked out", symbolName: "dumbbell.fill", tintName: "blue")
        }

        if matches(lowercased, "walk", "steps", "stroll") {
            return ActivitySuggestion(actionPhrase: "went for a walk", symbolName: "figure.walk", tintName: "green")
        }

        if matches(lowercased, "run", "jog") {
            return ActivitySuggestion(actionPhrase: "went for a run", symbolName: "figure.run", tintName: "blue")
        }

        if matches(lowercased, "yoga", "meditation", "meditate", "mindfulness") {
            return ActivitySuggestion(actionPhrase: "practiced \(lowercased)", symbolName: "figure.mind.and.body", tintName: "teal")
        }

        if matches(lowercased, "dental", "dentist", "teeth", "tooth", "orthodontist") {
            return ActivitySuggestion(actionPhrase: "had a dental checkup", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 180)
        }

        if matches(lowercased, "doctor", "physician", "clinic", "medical", "health check", "annual physical", "physical", "checkup", "check up", "eye exam", "eye check", "vision", "optometrist", "therapy", "therapist", "vaccination", "vaccine") {
            return healthcareSuggestion(for: lowercased)
        }

        if matches(lowercased, "medicine", "meds", "pill", "vitamin", "supplement") {
            return ActivitySuggestion(actionPhrase: "took \(lowercased)", symbolName: "pills.fill", tintName: "teal")
        }

        if matches(lowercased, "sleep", "nap", "bed") {
            return ActivitySuggestion(actionPhrase: "slept", symbolName: "bed.double.fill", tintName: "indigo")
        }

        if matches(lowercased, "shopping", "shop", "store", "mall") {
            return ActivitySuggestion(actionPhrase: "went shopping", symbolName: "cart.fill", tintName: "teal")
        }

        if matches(lowercased, "groceries", "grocery", "market") {
            return ActivitySuggestion(actionPhrase: "bought groceries", symbolName: "basket.fill", tintName: "green")
        }

        if matches(lowercased, "laundry", "wash clothes") {
            return ActivitySuggestion(actionPhrase: "did laundry", symbolName: "washer.fill", tintName: "blue")
        }

        if matches(lowercased, "clean", "cleaning", "vacuum", "dishes", "chores") {
            return ActivitySuggestion(actionPhrase: "cleaned", symbolName: "sparkles", tintName: "teal")
        }

        if matches(lowercased, "plants", "plant", "garden", "watering") {
            return ActivitySuggestion(actionPhrase: "watered the plants", symbolName: "leaf.fill", tintName: "green")
        }

        if matches(lowercased, "trash", "garbage", "recycling") {
            return ActivitySuggestion(actionPhrase: "took out the trash", symbolName: "trash.fill", tintName: "teal")
        }

        if matches(lowercased, "car wash", "wash car") {
            return ActivitySuggestion(actionPhrase: "washed the car", symbolName: "car.fill", tintName: "blue")
        }

        if matches(lowercased, "oil change", "car service", "mechanic", "maintenance") {
            return ActivitySuggestion(actionPhrase: "serviced the car", symbolName: "wrench.and.screwdriver.fill", tintName: "amber")
        }

        if matches(lowercased, "gas", "fuel") {
            return ActivitySuggestion(actionPhrase: "filled gas", symbolName: "fuelpump.fill", tintName: "amber")
        }

        if matches(lowercased, "rent", "bill", "payment", "paid", "tax") {
            return ActivitySuggestion(actionPhrase: "paid \(lowercased)", symbolName: "creditcard.fill", tintName: "green")
        }

        if matches(lowercased, "call", "called", "phone") {
            return ActivitySuggestion(actionPhrase: "called someone", symbolName: "phone.fill", tintName: "blue")
        }

        if matches(lowercased, "friend", "family", "parents", "mom", "dad", "date") {
            return ActivitySuggestion(actionPhrase: "spent time with \(lowercased)", symbolName: "person.2.fill", tintName: "pink")
        }

        if matches(lowercased, "game", "gaming", "played") {
            return ActivitySuggestion(actionPhrase: "played a game", symbolName: "gamecontroller.fill", tintName: "indigo")
        }

        if matches(lowercased, "concert", "music", "karaoke") {
            return ActivitySuggestion(actionPhrase: "listened to music", symbolName: "music.note", tintName: "pink")
        }

        if matches(lowercased, "photo", "photography", "camera") {
            return ActivitySuggestion(actionPhrase: "took photos", symbolName: "camera.fill", tintName: "indigo")
        }

        if matches(lowercased, "travel", "flight", "airport", "trip") {
            return ActivitySuggestion(actionPhrase: "traveled", symbolName: "airplane", tintName: "blue")
        }

        if matches(lowercased, "pet", "dog", "cat", "vet") {
            return ActivitySuggestion(actionPhrase: "cared for \(lowercased)", symbolName: "pawprint.fill", tintName: "amber")
        }

        if matches(lowercased, "work", "office", "meeting") {
            return ActivitySuggestion(actionPhrase: "worked on \(lowercased)", symbolName: "briefcase.fill", tintName: "indigo")
        }

        guard !lowercased.isEmpty else {
            return ActivitySuggestion(actionPhrase: "", symbolName: "sparkles", tintName: "teal")
        }

        return ActivitySuggestion(actionPhrase: genericActionPhrase(for: title), symbolName: "sparkles", tintName: tintName(for: lowercased))
    }

    static func displayTitle(for rawTitle: String) -> String {
        let title = normalized(rawTitle)
        guard !title.contains(where: { $0.isUppercase }) else { return title }
        return title.localizedCapitalized
    }

    static func genericActionPhrase(for rawTitle: String) -> String {
        let title = normalized(rawTitle).lowercased()
        guard !title.isEmpty else { return "" }
        return "logged \(title)"
    }

    private static func normalized(_ rawTitle: String) -> String {
        rawTitle
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func matches(_ title: String, _ keywords: String...) -> Bool {
        keywords.contains { title.contains($0) }
    }

    private static func article(for word: String) -> String {
        guard let first = word.first else { return "a" }
        return "aeiou".contains(first) ? "an" : "a"
    }

    private static func healthcareSuggestion(for title: String) -> ActivitySuggestion {
        if matches(title, "eye exam", "eye check", "vision", "optometrist") {
            return ActivitySuggestion(actionPhrase: "had an eye exam", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
        }

        if matches(title, "therapy", "therapist") {
            return ActivitySuggestion(actionPhrase: "went to therapy", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 14)
        }

        if matches(title, "vaccination", "vaccine") {
            return ActivitySuggestion(actionPhrase: "got a vaccine", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
        }

        if matches(title, "annual physical", "physical") {
            return ActivitySuggestion(actionPhrase: "had a physical", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
        }

        if matches(title, "checkup", "check up", "health check") {
            return ActivitySuggestion(actionPhrase: "had a health checkup", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
        }

        if matches(title, "doctor", "physician", "clinic", "medical") {
            return ActivitySuggestion(actionPhrase: "had a doctor appointment", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
        }

        return ActivitySuggestion(actionPhrase: "had a medical appointment", symbolName: "cross.case.fill", tintName: "teal", reminderIntervalDays: 365)
    }

    private static func tintName(for title: String) -> String {
        let palette = ItemTint.all.map(\.name)
        let total = title.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[total % palette.count]
    }
}
