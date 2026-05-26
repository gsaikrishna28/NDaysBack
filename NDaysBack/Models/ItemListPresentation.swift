//
//  ItemListPresentation.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import Foundation

extension Item {
    var lastLoggedAtLabel: String {
        guard logCount > 0 else { return "No memories yet" }
        return lastCompletedAt.formatted(date: .abbreviated, time: .omitted)
    }

    var activitySummary: String {
        guard logCount > 0 else { return "Tap plus to log the first memory" }
        return actionPhrase.sentenceCased
    }

    var compactMetadata: String {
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
        guard logCount > 0 else { return "New" }

        switch daysBack.days {
        case 0:
            return "Today"
        case 1:
            return "1d"
        default:
            return "\(daysBack.days)d"
        }
    }

    var daysBackAccessibilityLabel: String {
        guard logCount > 0 else { return "New activity" }
        return daysBack.sentenceLabel
    }
}

private extension String {
    var sentenceCased: String {
        guard let first else { return self }
        return first.uppercased() + String(dropFirst())
    }
}

