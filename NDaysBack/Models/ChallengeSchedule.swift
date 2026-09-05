//
//  ChallengeSchedule.swift
//  NDaysBack
//
//  Created by Codex on 6/21/26.
//

import Foundation

enum ChallengeWeekday: Int, CaseIterable, Identifiable {
    case sunday = 1
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var id: Int { rawValue }

    var bit: Int {
        1 << (rawValue - 1)
    }

    var shortLabel: String {
        switch self {
        case .sunday:
            return "S"
        case .monday:
            return "M"
        case .tuesday:
            return "T"
        case .wednesday:
            return "W"
        case .thursday:
            return "T"
        case .friday:
            return "F"
        case .saturday:
            return "S"
        }
    }

    var compactName: String {
        switch self {
        case .sunday:
            return "Sun"
        case .monday:
            return "Mon"
        case .tuesday:
            return "Tue"
        case .wednesday:
            return "Wed"
        case .thursday:
            return "Thu"
        case .friday:
            return "Fri"
        case .saturday:
            return "Sat"
        }
    }

    var fullName: String {
        switch self {
        case .sunday:
            return "Sunday"
        case .monday:
            return "Monday"
        case .tuesday:
            return "Tuesday"
        case .wednesday:
            return "Wednesday"
        case .thursday:
            return "Thursday"
        case .friday:
            return "Friday"
        case .saturday:
            return "Saturday"
        }
    }

    static let displayOrder: [ChallengeWeekday] = [
        .monday,
        .tuesday,
        .wednesday,
        .thursday,
        .friday,
        .saturday,
        .sunday
    ]
}
struct ChallengeWeekdaySet: Equatable {
    var rawValue: Int

    static let all = ChallengeWeekdaySet(rawValue: ChallengeWeekday.allCases.reduce(0) { $0 | $1.bit })
    static let weekdays = ChallengeWeekdaySet(rawValue: ChallengeWeekday.displayOrder.prefix(5).reduce(0) { $0 | $1.bit })

    var isEmpty: Bool {
        normalizedRawValue == 0
    }

    var normalizedRawValue: Int {
        rawValue & Self.all.rawValue
    }

    var summary: String {
        let normalized = normalizedRawValue

        if normalized == Self.all.rawValue {
            return "Every day"
        }

        if normalized == Self.weekdays.rawValue {
            return "Weekdays"
        }

        let weekendRawValue = ChallengeWeekday.saturday.bit | ChallengeWeekday.sunday.bit
        if normalized == weekendRawValue {
            return "Weekends"
        }

        let selectedNames = ChallengeWeekday.displayOrder
            .filter { contains($0) }
            .map(\.compactName)

        return selectedNames.isEmpty ? "Every day" : selectedNames.joined(separator: ", ")
    }

    func contains(_ weekday: ChallengeWeekday) -> Bool {
        normalizedRawValue & weekday.bit != 0
    }

    mutating func set(_ weekday: ChallengeWeekday, isIncluded: Bool) {
        if isIncluded {
            rawValue |= weekday.bit
        } else {
            rawValue &= ~weekday.bit
        }

        if normalizedRawValue == 0 {
            rawValue = weekday.bit
        }
    }
}

struct ChallengeProgress: Equatable {
    let completedDays: Int
    let targetDays: Int
    let scheduleSummary: String

    var displayedCompletedDays: Int {
        min(completedDays, targetDays)
    }

    var fraction: Double {
        guard targetDays > 0 else { return 0 }
        return min(1, Double(completedDays) / Double(targetDays))
    }

    var isComplete: Bool {
        completedDays >= targetDays
    }

    var countLabel: String {
        "\(displayedCompletedDays) / \(targetDays) days"
    }

    var statusLabel: String {
        isComplete ? "Challenge complete" : "\(Int((fraction * 100).rounded()))% complete"
    }

    var accessibilityLabel: String {
        "\(countLabel), \(statusLabel), \(scheduleSummary)"
    }
}
