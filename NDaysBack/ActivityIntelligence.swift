//
//  ActivityIntelligence.swift
//  NDaysBack
//
//  Created by Codex on 5/23/26.
//

import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

@MainActor
final class ActivityIntelligence {
    static let shared = ActivityIntelligence()

    enum State: Equatable {
        case available
        case unavailable
    }

    var state: State {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            return SystemLanguageModel.default.isAvailable ? .available : .unavailable
        }
        #endif

        return .unavailable
    }

    func suggestion(for title: String) async -> ActivitySuggestion? {
        let cleanedTitle = ActivitySuggestion.displayTitle(for: title)
        guard !cleanedTitle.isEmpty else { return nil }

        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            guard SystemLanguageModel.default.isAvailable else { return nil }

            do {
                let session = LanguageModelSession(instructions: Self.instructions)
                let response = try await session.respond(to: Self.prompt(for: cleanedTitle))
                return Self.decodeSuggestion(response.content, fallbackTitle: cleanedTitle)
            } catch {
                return nil
            }
        }
        #endif

        return nil
    }

    static func decodeSuggestion(_ rawResponse: String, fallbackTitle: String) -> ActivitySuggestion? {
        let trimmed = rawResponse.trimmingCharacters(in: .whitespacesAndNewlines)
        let json = extractJSONObject(from: trimmed)
        guard let data = json.data(using: .utf8) else { return nil }

        do {
            let decoded = try JSONDecoder().decode(ActivitySuggestion.self, from: data)
            return validated(decoded, fallbackTitle: fallbackTitle)
        } catch {
            return nil
        }
    }

    private static let instructions = """
    You help a personal tracking app understand a short activity name.
    Return only compact JSON. Do not include markdown.
    The JSON keys are actionPhrase, symbolName, tintName, reminderIntervalDays.
    actionPhrase must fit after the word "You", such as "watched a movie" or "called mom".
    Prefer a natural verb phrase. Avoid generic phrases like "logged dental check" when a common phrase exists.
    For healthcare appointments and checkups, use phrases like "had a dental checkup", "had a doctor appointment", "had an eye exam", or "went to therapy".
    symbolName must be one allowed SF Symbol.
    tintName must be one allowed tint.
    reminderIntervalDays should be a practical default from 1 to 365.
    Keep wording natural, friendly, and short.
    """

    private static func prompt(for title: String) -> String {
        """
        Activity: \(title)

        Allowed SF Symbols:
        \(ActivitySuggestion.allowedSymbolNames.joined(separator: ", "))

        Allowed tints:
        \(ActivitySuggestion.allowedTintNames.joined(separator: ", "))

        Example:
        {"actionPhrase":"watched a movie","symbolName":"film.fill","tintName":"indigo","reminderIntervalDays":30}

        Dental example:
        {"actionPhrase":"had a dental checkup","symbolName":"cross.case.fill","tintName":"teal","reminderIntervalDays":180}

        Doctor appointment example:
        {"actionPhrase":"had a doctor appointment","symbolName":"cross.case.fill","tintName":"teal","reminderIntervalDays":365}
        """
    }

    private static func validated(_ suggestion: ActivitySuggestion, fallbackTitle: String) -> ActivitySuggestion? {
        let fallback = ActivitySuggestion.make(for: fallbackTitle)
        let decodedActionPhrase = suggestion.actionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        let actionPhrase = shouldPreferFallbackAction(decodedActionPhrase, fallback: fallback)
            ? fallback.actionPhrase
            : decodedActionPhrase
        let symbolName = ActivitySuggestion.allowedSymbolNames.contains(suggestion.symbolName)
            ? suggestion.symbolName
            : fallback.symbolName
        let tintName = ActivitySuggestion.allowedTintNames.contains(suggestion.tintName)
            ? suggestion.tintName
            : fallback.tintName
        let reminderIntervalDays = suggestion.reminderIntervalDays.map { min(max($0, 1), 365) }

        guard !actionPhrase.isEmpty else { return nil }

        return ActivitySuggestion(
            actionPhrase: actionPhrase,
            symbolName: symbolName,
            tintName: tintName,
            reminderIntervalDays: reminderIntervalDays
        )
    }

    private static func shouldPreferFallbackAction(_ actionPhrase: String, fallback: ActivitySuggestion) -> Bool {
        let action = actionPhrase.lowercased()
        let fallbackAction = fallback.actionPhrase.lowercased()

        return action.hasPrefix("logged ")
            && !fallbackAction.hasPrefix("logged ")
            && !fallbackAction.isEmpty
    }

    private static func extractJSONObject(from text: String) -> String {
        guard
            let start = text.firstIndex(of: "{"),
            let end = text.lastIndex(of: "}"),
            start <= end
        else {
            return text
        }

        return String(text[start...end])
    }
}
