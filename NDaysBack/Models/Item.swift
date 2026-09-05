//
//  Item.swift
//  NDaysBack
//
//  Created by Sai Krishna Gunda on 5/23/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var title: String = ""
    var actionPhrase: String = ""
    var symbolName: String = "sparkles"
    var tintName: String = "teal"
    var lastCompletedAt: Date = Date.now
    var createdAt: Date = Date.now
    var notes: String = ""
    var reminderEnabled: Bool = false
    var reminderIntervalDays: Int = 30
    var challengeEnabled: Bool = false
    var challengeTargetCount: Int = 100
    var challengeWeekdaysRawValue: Int = ChallengeWeekdaySet.all.rawValue
    @Relationship(deleteRule: .cascade, inverse: \ActivityLog.item) var logs: [ActivityLog]?
    
    init(
        title: String,
        actionPhrase: String,
        symbolName: String,
        tintName: String,
        lastCompletedAt: Date,
        createdAt: Date = .now,
        notes: String = "",
        reminderEnabled: Bool = false,
        reminderIntervalDays: Int = 30,
        challengeEnabled: Bool = false,
        challengeTargetCount: Int = 100,
        challengeWeekdaysRawValue: Int = ChallengeWeekdaySet.all.rawValue,
        logs: [ActivityLog]? = nil
    ) {
        self.title = title
        self.actionPhrase = actionPhrase
        self.symbolName = symbolName
        self.tintName = tintName
        self.lastCompletedAt = lastCompletedAt
        self.createdAt = createdAt
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalDays = reminderIntervalDays
        self.challengeEnabled = challengeEnabled
        self.challengeTargetCount = challengeTargetCount
        self.challengeWeekdaysRawValue = challengeWeekdaysRawValue
        self.logs = logs ?? [ActivityLog(completedAt: lastCompletedAt, note: notes)]
    }
}

@Model
final class ActivityLog {
    var completedAt: Date = Date.now
    var note: String = ""
    var createdAt: Date = Date.now
    var item: Item?

    init(completedAt: Date, note: String = "", createdAt: Date = .now) {
        self.completedAt = completedAt
        self.note = note
        self.createdAt = createdAt
    }
}
