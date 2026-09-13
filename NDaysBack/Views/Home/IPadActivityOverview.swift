//
//  IPadActivityOverview.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

struct IPadActivityOverview: View {
    let items: [Item]

    private var loggedItems: [Item] {
        items.filter { $0.logCount > 0 }
    }

    private var latestItem: Item? {
        loggedItems.first
    }

    private var longestGapItem: Item? {
        loggedItems.max { $0.daysBack.days < $1.daysBack.days }
    }

    private var totalMemories: Int {
        items.reduce(0) { $0 + $1.logCount }
    }

    private var overdueCount: Int {
        items.filter {
            if case .overdue = $0.reminderDueStatus { return true }
            return false
        }.count
    }

    private var dueTodayCount: Int {
        items.filter { $0.reminderDueStatus == .dueToday }.count
    }

    private var upcomingCount: Int {
        items.filter {
            if case .upcoming = $0.reminderDueStatus { return true }
            return false
        }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 18) {
                latestMemory

                Divider()
                    .frame(height: 132)

                metricGrid
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackSurface(cornerRadius: 28)
        .accessibilityElement(children: .contain)
    }

    private var latestMemory: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Latest memory", systemImage: "sparkles")
                .font(.headline.weight(.bold))

            if let latestItem {
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: latestItem.symbolName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(latestItem.tint)
                        .frame(width: 46, height: 46)
                        .background(
                            latestItem.tint.opacity(0.14),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        Text(latestItem.cardTitle)
                            .font(.title3.weight(.bold))
                            .lineLimit(1)

                        Text(latestItem.compactMetadata)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            } else {
                Text("No memories logged yet")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metricGrid: some View {
        Grid(horizontalSpacing: 22, verticalSpacing: 14) {
            GridRow {
                overviewMetric(title: "Activities", value: "\(items.count)", symbolName: "square.grid.2x2")
                overviewMetric(title: "Memories", value: "\(totalMemories)", symbolName: "clock.badge.checkmark")
            }

            GridRow {
                overviewMetric(title: "Overdue", value: "\(overdueCount)", symbolName: "exclamationmark.circle")
                overviewMetric(title: "Today", value: "\(dueTodayCount)", symbolName: "sun.max")
            }

            GridRow {
                overviewMetric(title: "Upcoming", value: "\(upcomingCount)", symbolName: "calendar.badge.clock")
                overviewMetric(title: "Longest gap", value: longestGapLabel, symbolName: "calendar")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var longestGapLabel: String {
        guard let longestGapItem else { return "None" }
        return longestGapItem.daysBack.shortLabel
    }

    private func overviewMetric(title: String, value: String, symbolName: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: symbolName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(minWidth: 120, maxWidth: .infinity, alignment: .leading)
    }
}
