//
//  ActivityListComponents.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct ActivityCard: View {
    let item: Item
    let editAction: () -> Void
    let historyAction: () -> Void
    let logAction: () -> Void
    let deleteAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: item.symbolName)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(item.tint)
                    .frame(width: 48, height: 48)
                    .daysBackGlass(cornerRadius: 16, tint: item.tint.opacity(0.2))

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.title)
                        .font(.title3.weight(.bold))
                        .lineLimit(1)

                    Text(item.lastLoggedAtLabel)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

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
                .daysBackGlass(cornerRadius: 12, tint: .white.opacity(0.1), interactive: true)
            }

            Text(item.timelineSentence)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.numericText())

            VStack(alignment: .leading, spacing: 8) {
                Label(item.historySummary, systemImage: "sparkle.magnifyingglass")
                Label(item.reminderSummary, systemImage: item.reminderEnabled ? "bell.fill" : "bell.slash")
            }
            .font(.callout)
            .foregroundStyle(.secondary)

            if !item.latestNote.isEmpty {
                Text(item.latestNote)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            HStack(spacing: 10) {
                Button(action: historyAction) {
                    Label("History", systemImage: "clock")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button(action: logAction) {
                    Label("Log", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .daysBackProminentButton()
            }
        }
        .padding(18)
        .daysBackGlass(cornerRadius: 26, tint: item.tint.opacity(0.12))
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

                Text("Drop in one thing you do sometimes. Days Back will remember when it last happened.")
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
}
