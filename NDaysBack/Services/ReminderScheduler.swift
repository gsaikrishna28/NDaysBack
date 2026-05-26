//
//  ReminderScheduler.swift
//  NDaysBack
//
//  Created by Sai Krishna Gunda on 5/23/26.
//

import Foundation
import SwiftData
#if canImport(UserNotifications)
import UserNotifications
#endif

@MainActor
final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private init() {}

    func refreshReminder(for item: Item) async {
        await cancelReminder(for: item)

        guard item.reminderEnabled,
              let dueDate = item.nextReminderDate,
              dueDate > Date.now
        else { return }

        #if canImport(UserNotifications)
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = "It has been \(item.reminderIntervalDays) days since you \(item.actionPhrase)."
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
        } catch {
            assertionFailure("Could not schedule reminder: \(error)")
        }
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
