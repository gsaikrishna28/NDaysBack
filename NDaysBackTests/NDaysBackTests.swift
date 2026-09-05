//
//  NDaysBackTests.swift
//  NDaysBackTests
//
//  Created by Sai Krishna Gunda on 5/23/26.
//

import Foundation
import Testing
@testable import NDaysBack

struct NDaysBackTests {

    @Test func appReviewPolicyWaitsForSustainedEngagementAndANewVersion() throws {
        let suiteName = "AppReviewRequestPolicyTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let firstVersionPolicy = AppReviewRequestPolicy(defaults: defaults, appVersion: "1.0")

        #expect(!firstVersionPolicy.recordMeaningfulEvent())
        #expect(!firstVersionPolicy.recordMeaningfulEvent())
        #expect(firstVersionPolicy.recordMeaningfulEvent())

        firstVersionPolicy.markReviewRequestMade()

        #expect(!firstVersionPolicy.recordMeaningfulEvent())
        #expect(!firstVersionPolicy.recordMeaningfulEvent())
        #expect(!firstVersionPolicy.recordMeaningfulEvent())

        let nextVersionPolicy = AppReviewRequestPolicy(defaults: defaults, appVersion: "1.1")

        #expect(nextVersionPolicy.recordMeaningfulEvent())
    }

    @MainActor
    @Test func daysBackValueUsesCalendarDays() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 23, hour: 10)))
        let twentyFiveDaysAgo = try #require(calendar.date(from: DateComponents(year: 2026, month: 4, day: 28, hour: 22)))

        let value = DaysBackValue(date: twentyFiveDaysAgo, calendar: calendar, now: now)

        #expect(value.days == 25)
        #expect(value.sentenceLabel == "25 days ago")
        #expect(value.shortLabel == "25 days")
    }

    @MainActor
    @Test func activitySuggestionRecognizesCommonCategories() async throws {
        let movie = ActivitySuggestion.make(for: "Movie")
        #expect(movie.actionPhrase == "watched a movie")
        #expect(movie.symbolName == "film.fill")

        let carWash = ActivitySuggestion.make(for: "Car Wash")
        #expect(carWash.actionPhrase == "washed the car")
        #expect(carWash.symbolName == "car.fill")

        let dentalCheck = ActivitySuggestion.make(for: "Dental Check")
        #expect(dentalCheck.actionPhrase == "had a dental checkup")
        #expect(dentalCheck.symbolName == "cross.case.fill")
        #expect(dentalCheck.reminderIntervalDays == 180)

        let doctorAppointment = ActivitySuggestion.make(for: "Doctor Appointment")
        #expect(doctorAppointment.actionPhrase == "had a doctor appointment")
        #expect(doctorAppointment.symbolName == "cross.case.fill")
        #expect(doctorAppointment.reminderIntervalDays == 365)

        let eyeCheck = ActivitySuggestion.make(for: "Eye Check")
        #expect(eyeCheck.actionPhrase == "had an eye exam")
    }

    @MainActor
    @Test func activitySuggestionHasLongTailFallback() async throws {
        let suggestion = ActivitySuggestion.make(for: "Replace air filter")

        #expect(suggestion.actionPhrase == "logged replace air filter")
        #expect(suggestion.symbolName == "sparkles")
        #expect(!suggestion.tintName.isEmpty)
    }

    @MainActor
    @Test func activityIntelligenceDecodesSafeSuggestionJSON() async throws {
        let rawResponse = """
        {"actionPhrase":"replaced the air filter","symbolName":"wrench.and.screwdriver.fill","tintName":"teal","reminderIntervalDays":90}
        """

        let suggestion = try #require(ActivityIntelligence.decodeSuggestion(rawResponse, fallbackTitle: "Replace Air Filter"))

        #expect(suggestion.actionPhrase == "replaced the air filter")
        #expect(suggestion.symbolName == "wrench.and.screwdriver.fill")
        #expect(suggestion.tintName == "teal")
        #expect(suggestion.reminderIntervalDays == 90)
    }

    @MainActor
    @Test func activityIntelligenceFallsBackForUnsupportedVisuals() async throws {
        let rawResponse = """
        {"actionPhrase":"replaced the air filter","symbolName":"made.up.symbol","tintName":"violet","reminderIntervalDays":500}
        """

        let suggestion = try #require(ActivityIntelligence.decodeSuggestion(rawResponse, fallbackTitle: "Replace Air Filter"))

        #expect(suggestion.actionPhrase == "replaced the air filter")
        #expect(suggestion.symbolName == "sparkles")
        #expect(suggestion.tintName == ActivitySuggestion.make(for: "Replace Air Filter").tintName)
        #expect(suggestion.reminderIntervalDays == 365)
    }

    @MainActor
    @Test func activityIntelligenceReplacesGenericLoggedPhraseForKnownActivities() async throws {
        let rawResponse = """
        {"actionPhrase":"logged doctor appointment","symbolName":"cross.case.fill","tintName":"teal","reminderIntervalDays":365}
        """

        let suggestion = try #require(ActivityIntelligence.decodeSuggestion(rawResponse, fallbackTitle: "Doctor Appointment"))

        #expect(suggestion.actionPhrase == "had a doctor appointment")
        #expect(suggestion.symbolName == "cross.case.fill")
        #expect(suggestion.tintName == "teal")
        #expect(suggestion.reminderIntervalDays == 365)
    }

    @MainActor
    @Test func itemInitialHistoryKeepsOptionalNote() async throws {
        let item = Item(
            title: "Restaurant",
            actionPhrase: "ate at a restaurant",
            symbolName: "fork.knife",
            tintName: "amber",
            lastCompletedAt: .now,
            notes: "Tried the new ramen place"
        )

        let firstLog = try #require(item.logs?.first)

        #expect(firstLog.note == "Tried the new ramen place")
    }

    @MainActor
    @Test func reminderDueStatusClassifiesReminderTiming() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let today = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 27, hour: 12)))
        let overdueDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 20)))
        let dueTodayDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 24)))
        let upcomingDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 25)))

        let overdue = Item(
            title: "Water plants",
            actionPhrase: "watered plants",
            symbolName: "leaf.fill",
            tintName: "green",
            lastCompletedAt: overdueDate,
            reminderEnabled: true,
            reminderIntervalDays: 3
        )
        let dueToday = Item(
            title: "Call family",
            actionPhrase: "called family",
            symbolName: "phone.fill",
            tintName: "blue",
            lastCompletedAt: dueTodayDate,
            reminderEnabled: true,
            reminderIntervalDays: 3
        )
        let upcoming = Item(
            title: "Air filter",
            actionPhrase: "replaced the air filter",
            symbolName: "wrench.and.screwdriver.fill",
            tintName: "teal",
            lastCompletedAt: upcomingDate,
            reminderEnabled: true,
            reminderIntervalDays: 7
        )
        let disabled = Item(
            title: "Movie",
            actionPhrase: "watched a movie",
            symbolName: "film.fill",
            tintName: "indigo",
            lastCompletedAt: dueTodayDate
        )

        #expect(overdue.reminderDueStatus(calendar: calendar, now: today) == .overdue(days: 4))
        #expect(dueToday.reminderDueStatus(calendar: calendar, now: today) == .dueToday)
        #expect(upcoming.reminderDueStatus(calendar: calendar, now: today) == .upcoming(days: 5))
        #expect(disabled.reminderDueStatus(calendar: calendar, now: today) == .none)
    }

    @MainActor
    @Test func latestNoteDoesNotCarryForwardWhenNewLogHasNoNote() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let previousDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 20)))
        let today = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 25)))
        let item = Item(
            title: "Beer",
            actionPhrase: "drank beer",
            symbolName: "mug.fill",
            tintName: "amber",
            lastCompletedAt: previousDate,
            notes: "Had an IPA"
        )
        let newLog = ActivityLog(completedAt: today)

        item.addLog(newLog)
        item.lastCompletedAt = today
        item.notes = ""

        #expect(item.latestNote.isEmpty)
        #expect(item.sortedLogs.last?.note == "Had an IPA")
    }

    @MainActor
    @Test func activitySearchMatchesTitleActionAndMemoryNotes() async throws {
        let item = Item(
            title: "Restaurant",
            actionPhrase: "ate at a restaurant",
            symbolName: "fork.knife",
            tintName: "amber",
            lastCompletedAt: .now,
            notes: "Tried ramen"
        )
        item.addLog(ActivityLog(completedAt: .now, note: "Spicy miso"))

        #expect(item.matchesSearch("restaurant"))
        #expect(item.matchesSearch("ate restaurant"))
        #expect(item.matchesSearch("spicy"))
        #expect(!item.matchesSearch("movie"))
    }

    @MainActor
    @Test func deletingLatestMemoryFallsBackToPreviousMemory() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let earlierDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 10)))
        let laterDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 20)))
        let item = Item(
            title: "Movie",
            actionPhrase: "watched a movie",
            symbolName: "film.fill",
            tintName: "blue",
            lastCompletedAt: earlierDate,
            notes: "First watch"
        )
        let latestLog = ActivityLog(completedAt: laterDate, note: "Second watch")

        item.addLog(latestLog)
        item.syncLastCompletedAtFromLogs()
        item.notes = item.sortedLogs.first?.note ?? ""
        item.removeLog(latestLog)
        item.syncLastCompletedAtFromLogs()
        item.notes = item.sortedLogs.first?.note ?? ""

        #expect(item.lastCompletedAt == earlierDate)
        #expect(item.latestNote == "First watch")
        #expect(item.logCount == 1)
    }

    @MainActor
    @Test func deletingOnlyMemoryLeavesActivityWithoutTimeline() async throws {
        let item = Item(
            title: "Salon",
            actionPhrase: "went to the salon",
            symbolName: "scissors",
            tintName: "teal",
            lastCompletedAt: .now,
            notes: "Trim"
        )
        let onlyLog = try #require(item.sortedLogs.first)

        item.removeLog(onlyLog)
        item.syncLastCompletedAtFromLogs()
        item.notes = item.sortedLogs.first?.note ?? ""

        #expect(item.logCount == 0)
        #expect(item.latestNote.isEmpty)
        #expect(item.timelineSentence == "No memories logged yet.")
    }

    @MainActor
    @Test func challengeProgressCountsUniqueTrackedWeekdays() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let sunday = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 21, hour: 9)))
        let mondayMorning = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 22, hour: 9)))
        let mondayEvening = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 22, hour: 18)))
        let tuesday = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 23, hour: 9)))

        let item = Item(
            title: "Read",
            actionPhrase: "read",
            symbolName: "book.fill",
            tintName: "teal",
            lastCompletedAt: sunday,
            challengeEnabled: true,
            challengeTargetCount: 2,
            challengeWeekdaysRawValue: ChallengeWeekdaySet.weekdays.rawValue,
            logs: []
        )

        item.addLog(ActivityLog(completedAt: sunday))
        item.addLog(ActivityLog(completedAt: mondayMorning))
        item.addLog(ActivityLog(completedAt: mondayEvening))
        item.addLog(ActivityLog(completedAt: tuesday))

        let progress = try #require(item.challengeProgress(calendar: calendar))

        #expect(!item.isChallengeTrackingDay(sunday, calendar: calendar))
        #expect(item.isChallengeTrackingDay(mondayMorning, calendar: calendar))
        #expect(progress.completedDays == 2)
        #expect(progress.fraction == 1)
        #expect(progress.countLabel == "2 / 2 days")
        #expect(progress.isComplete)
    }

    @MainActor
    @Test func challengeWeekdaySetKeepsAtLeastOneTrackingDay() async throws {
        var weekdaySet = ChallengeWeekdaySet(rawValue: ChallengeWeekday.monday.bit)

        weekdaySet.set(.monday, isIncluded: false)

        #expect(weekdaySet.contains(.monday))
        #expect(weekdaySet.normalizedRawValue == ChallengeWeekday.monday.bit)
    }

    @MainActor
    @Test func challengeDraftStartsWithoutInitialMemoryAndUsesTitleDirectly() async throws {
        var draft = ActivityDraft.blank
        draft.title = "Read 10 pages"
        draft.notes = "Hidden for challenges"
        draft.challengeEnabled = true
        draft.challengeTargetCount = 50

        let item = draft.makeItem()

        #expect(item.title == "Read 10 pages")
        #expect(item.actionPhrase == "Read 10 pages")
        #expect(item.symbolName == "flag.fill")
        #expect(item.notes.isEmpty)
        #expect(item.logCount == 0)
        #expect(item.compactDaysBackLabel == "0/50")
        #expect(item.compactMetadata == "50-day challenge • Every day")
    }

}
