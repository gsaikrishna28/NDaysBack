//
//  ActivityHistoryView.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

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

