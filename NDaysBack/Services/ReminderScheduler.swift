//
//  ReminderScheduler.swift
//  NDaysBack
//
//  Created by Sai Krishna Gunda on 5/23/26.
//

import Foundation
import OSLog
import SwiftData
#if canImport(UserNotifications)
import UserNotifications
#endif

@MainActor
final class ReminderScheduler {
    enum RefreshResult {
        case notNeeded
        case scheduled
        case authorizationDenied
        case failed
    }

    static let shared = ReminderScheduler()

    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Sincey",
        category: "Reminders"
    )

    private init() {}

    func refreshReminder(for item: Item) async -> RefreshResult {
        await cancelReminder(for: item)

        guard item.reminderEnabled,
              let dueDate = item.nextReminderDate,
              dueDate > Date.now
        else { return .notNeeded }

        #if canImport(UserNotifications)
        let center = UNUserNotificationCenter.current()

        do {
            let settings = await center.notificationSettings()
            let isAuthorized: Bool

            switch settings.authorizationStatus {
            case .notDetermined:
                isAuthorized = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            case .authorized, .provisional, .ephemeral:
                isAuthorized = true
            case .denied:
                isAuthorized = false
            @unknown default:
                isAuthorized = false
            }

            guard isAuthorized else { return .authorizationDenied }

            let content = UNMutableNotificationContent()
            content.title = item.title
            let generatedPhrase = item.actionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
            content.body = generatedPhrase.isEmpty
                ? "It has been \(item.reminderIntervalDays) days since \(item.title)."
                : "It has been \(item.reminderIntervalDays) days since you \(generatedPhrase)."
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: dueDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: item.reminderIdentifier,
                content: content,
                trigger: trigger
            )

            try await center.add(request)
            return .scheduled
        } catch {
            logger.error("Could not schedule reminder: \(String(describing: error), privacy: .public)")
            return .failed
        }
        #else
        return .notNeeded
        #endif
    }

    func cancelReminder(for item: Item) async {
        #if canImport(UserNotifications)
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [item.reminderIdentifier]
        )
        #endif
    }
}

extension Item {
    var reminderIdentifier: String {
        "daysback.reminder.\(persistentModelID)"
    }

    var nextReminderDate: Date? {
        guard logCount > 0 else { return nil }

        return Calendar.current.date(
            byAdding: .day,
            value: reminderIntervalDays,
            to: lastCompletedAt
        )
    }
}
