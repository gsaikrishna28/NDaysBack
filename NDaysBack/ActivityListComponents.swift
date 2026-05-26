//
//  ActivityListComponents.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct SinceyTitleStatus: View {
    let state: ICloudSyncStatus.State
    let lastCheckedAt: Date?

    var body: some View {
        VStack(spacing: 1) {
            Text("Sincey")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            HStack(spacing: 4) {
                if state == .checking {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(state.subtitleTint)
                } else {
                    Image(systemName: state.subtitleSymbolName)
                        .font(.caption2.weight(.semibold))
                        .symbolEffect(.pulse, value: state == .available)
                }

                Text(state.subtitle(lastCheckedAt: lastCheckedAt))
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(state.subtitleTint)
            .contentTransition(.opacity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sincey, \(state.accessibilitySubtitle(lastCheckedAt: lastCheckedAt))")
        .animation(.snappy(duration: 0.24), value: state)
        .animation(.snappy(duration: 0.24), value: lastCheckedAt)
    }
}

enum ActivityCardLayout {
    case compact
    case expanded
}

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

    private var reminderCount: Int {
        items.filter(\.reminderEnabled).count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 18) {
                latestMemory

                Divider()
                    .frame(height: 96)

                metricGrid
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackGlass(cornerRadius: 28, tint: .white.opacity(0.13))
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
                        .daysBackGlass(cornerRadius: 16, tint: latestItem.tint.opacity(0.2))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(latestItem.title)
                            .font(.title3.weight(.bold))
                            .lineLimit(1)

                        Text(latestItem.timelineSentence)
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
                overviewMetric(title: "Nudges", value: "\(reminderCount)", symbolName: "bell")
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

struct ActivityCard: View {
    let item: Item
    let layout: ActivityCardLayout
    let editAction: () -> Void
    let historyAction: () -> Void
    let logAction: () -> Void
    let deleteAction: () -> Void

    @State private var hasAppeared = false

    @ViewBuilder
    var body: some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            GlassEffectContainer(spacing: 10) {
                cardContent
            }
        } else {
            cardContent
        }
    }

    @ViewBuilder
    private var cardContent: some View {
        switch layout {
        case .compact:
            compactCardContent
        case .expanded:
            expandedCardContent
        }
    }

    private var compactCardContent: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: historyAction) {
                HStack(alignment: .center, spacing: 12) {
                    icon
                    summaryText
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.timelineSentence)

            VStack(alignment: .trailing, spacing: 9) {
                HStack(spacing: 6) {
                    ageBadge
                    overflowMenu
                }

                Button(action: logAction) {
                    Image(systemName: "plus")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 42, height: 42)
                        .symbolEffect(.bounce, value: item.logCount)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Log \(item.title)")
                .daysBackGlass(cornerRadius: 21, tint: Color.accentColor.opacity(0.22), interactive: true)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackGlass(cornerRadius: 22, tint: item.tint.opacity(0.1), interactive: true)
        .opacity(hasAppeared ? 1 : 0)
        .scaleEffect(hasAppeared ? 1 : 0.96)
        .offset(y: hasAppeared ? 0 : 12)
        .blur(radius: hasAppeared ? 0 : 4)
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: hasAppeared)
        .animation(.snappy(duration: 0.28), value: item.logCount)
        .animation(.snappy(duration: 0.28), value: item.lastCompletedAt)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var expandedCardContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                icon

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(item.compactMetadata)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                ageBadge
                overflowMenu
            }

            Button(action: historyAction) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.activitySummary)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .contentTransition(.numericText())

                    if item.reminderEnabled {
                        Label(item.reminderSummary, systemImage: "bell.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    if !item.latestNote.isEmpty {
                        Text(item.latestNote)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.timelineSentence)

            Spacer(minLength: 0)

            HStack(spacing: 10) {
                Button(action: historyAction) {
                    Label("History", systemImage: "clock")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .daysBackGlass(cornerRadius: 16, tint: .white.opacity(0.12), interactive: true)

                Button(action: logAction) {
                    Label("Log", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                        .symbolEffect(.bounce, value: item.logCount)
                }
                .daysBackProminentButton()
            }
            .font(.callout.weight(.semibold))
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .leading)
        .daysBackGlass(cornerRadius: 26, tint: item.tint.opacity(0.11), interactive: true)
        .opacity(hasAppeared ? 1 : 0)
        .scaleEffect(hasAppeared ? 1 : 0.96)
        .offset(y: hasAppeared ? 0 : 12)
        .blur(radius: hasAppeared ? 0 : 4)
        .animation(.spring(response: 0.42, dampingFraction: 0.82), value: hasAppeared)
        .animation(.snappy(duration: 0.28), value: item.logCount)
        .animation(.snappy(duration: 0.28), value: item.lastCompletedAt)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var summaryText: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(item.title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text(item.activitySummary)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .contentTransition(.numericText())

            Text(item.compactMetadata)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if item.reminderEnabled {
                Label(item.reminderSummary, systemImage: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if !item.latestNote.isEmpty {
                Text(item.latestNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private var icon: some View {
        Image(systemName: item.symbolName)
            .font(.title3.weight(.semibold))
            .foregroundStyle(item.tint)
            .frame(width: 44, height: 44)
            .daysBackGlass(cornerRadius: 15, tint: item.tint.opacity(0.2))
    }

    private var ageBadge: some View {
        Text(item.compactDaysBackLabel)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(item.tint)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(item.tint.opacity(0.14), in: Capsule())
            .contentTransition(.numericText())
            .animation(.bouncy(duration: 0.35), value: item.compactDaysBackLabel)
            .accessibilityLabel(item.daysBackAccessibilityLabel)
    }

    private var overflowMenu: some View {
        Menu {
            Button("Log", systemImage: "plus.circle", action: logAction)
            Button("History", systemImage: "clock", action: historyAction)
            Button("Edit", systemImage: "pencil", action: editAction)
            Button("Delete", systemImage: "trash", role: .destructive, action: deleteAction)
        } label: {
            Image(systemName: "ellipsis")
                .font(.headline)
                .frame(width: 34, height: 34)
        }
        .buttonStyle(.plain)
        .daysBackGlass(cornerRadius: 12, tint: .white.opacity(0.12), interactive: true)
        .accessibilityLabel("More options for \(item.title)")
    }
}

struct ActivityHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    let item: Item
    let deleteMemoryAction: (ActivityLog) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(item.title, systemImage: item.symbolName)
                                .font(.title2.weight(.bold))
                                .foregroundStyle(item.tint)

                            Text(item.timelineSentence)
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(18)
                        .daysBackGlass(cornerRadius: 24, tint: item.tint.opacity(0.14))

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Memory trail")
                                .font(.headline)

                            if item.sortedLogs.isEmpty {
                                ContentUnavailableView(
                                    "No memories yet",
                                    systemImage: "tray",
                                    description: Text("Add a log when this happens again.")
                                )
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                            } else {
                                ForEach(item.sortedLogs) { log in
                                    ActivityHistoryRow(
                                        item: item,
                                        log: log,
                                        deleteAction: { deleteMemoryAction(log) }
                                    )
                                }
                            }
                        }
                        .padding(18)
                        .daysBackGlass(cornerRadius: 24, tint: .white.opacity(0.1))
                    }
                    .padding(20)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("History")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .accessibilityLabel("Done")
                    .daysBackProminentButton()
                }
            }
        }
    }
}

private struct ActivityHistoryRow: View {
    let item: Item
    let log: ActivityLog
    let deleteAction: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(item.tint)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 5) {
                Text(log.completedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.body.weight(.semibold))

                Text(DaysBackValue(date: log.completedAt).sentenceLabel.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if !displayNote.isEmpty {
                    Text(displayNote)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer()

            Button(role: .destructive, action: deleteAction) {
                Image(systemName: "trash")
                    .font(.callout.weight(.semibold))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Delete Memory")
        }
        .padding(14)
        .daysBackGlass(cornerRadius: 18, tint: .white.opacity(0.1))
    }

    private var displayNote: String {
        let logNote = log.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !logNote.isEmpty { return logNote }

        guard log.completedAt == item.lastCompletedAt else { return "" }
        return item.notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct EmptyActivitiesView: View {
    let addAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "archivebox.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.teal)
                .frame(width: 68, height: 68)
                .daysBackGlass(cornerRadius: 22, tint: .teal.opacity(0.18))

            VStack(alignment: .leading, spacing: 8) {
                Text("Your memory jar is empty")
                    .font(.title2.weight(.bold))

                Text("Drop in one thing you do sometimes. Sincey will remember when it last happened.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: addAction) {
                Label("Start with one", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .daysBackProminentButton()
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackGlass(cornerRadius: 28, tint: .white.opacity(0.12))
    }
}

struct SearchEmptyActivitiesView: View {
    let searchText: String
    let clearAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 64, height: 64)
                .daysBackGlass(cornerRadius: 22, tint: .white.opacity(0.14))

            VStack(alignment: .leading, spacing: 8) {
                Text("No matches")
                    .font(.title2.weight(.bold))

                Text("Nothing matched \"\(searchText)\".")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: clearAction) {
                Label("Clear search", systemImage: "xmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackGlass(cornerRadius: 28, tint: .white.opacity(0.12))
    }
}

private extension Item {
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

private extension ICloudSyncStatus.State {
    var subtitleSymbolName: String {
        switch self {
        case .available:
            return "icloud.fill"
        case .checking:
            return "icloud.and.arrow.up"
        case .noAccount, .temporarilyUnavailable:
            return "icloud.slash"
        case .restricted:
            return "lock.icloud.fill"
        case .couldNotDetermine:
            return "questionmark.icloud"
        case .error:
            return "exclamationmark.icloud"
        }
    }

    var subtitleTint: Color {
        switch self {
        case .available:
            return .secondary
        case .checking, .couldNotDetermine:
            return .teal
        case .noAccount, .restricted, .temporarilyUnavailable, .error:
            return .orange
        }
    }

    func subtitle(lastCheckedAt: Date?) -> String {
        switch self {
        case .checking:
            return "Syncing..."
        case .available:
            return syncedLabel(lastCheckedAt: lastCheckedAt)
        case .noAccount:
            return "Sign in to iCloud"
        case .restricted:
            return "iCloud paused"
        case .temporarilyUnavailable:
            return "Waiting for iCloud"
        case .couldNotDetermine:
            return "Checking iCloud"
        case .error:
            return "Sync needs attention"
        }
    }

    func accessibilitySubtitle(lastCheckedAt: Date?) -> String {
        switch self {
        case .error(let message) where !message.isEmpty:
            return "Sync needs attention. \(message)"
        default:
            return subtitle(lastCheckedAt: lastCheckedAt)
        }
    }

    private func syncedLabel(lastCheckedAt: Date?) -> String {
        guard let lastCheckedAt else { return "Synced" }

        let elapsedSeconds = max(0, Date.now.timeIntervalSince(lastCheckedAt))
        switch elapsedSeconds {
        case 0..<60:
            return "Synced just now"
        case 60..<3_600:
            return "Synced \(Int(elapsedSeconds / 60))m ago"
        default:
            return "Synced \(lastCheckedAt.formatted(date: .omitted, time: .shortened))"
        }
    }
}
