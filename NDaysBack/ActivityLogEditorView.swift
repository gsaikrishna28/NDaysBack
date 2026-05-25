//
//  ActivityLogEditorView.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct ActivityLogEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let item: Item
    let onSave: (ActivityLogDraft) -> Void

    @State private var draft: ActivityLogDraft

    init(item: Item, onSave: @escaping (ActivityLogDraft) -> Void) {
        self.item = item
        self.onSave = onSave
        _draft = State(initialValue: ActivityLogDraft(item: item))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        EditorPanel(title: "Memory", symbolName: item.symbolName) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(item.title)
                                    .font(.title3.weight(.bold))

                                Text("Save when it happened and anything worth remembering.")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)

                                DatePicker(
                                    "Date",
                                    selection: $draft.completedAt,
                                    in: ...Date.now,
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.compact)

                                EditorTextField(
                                    title: "Note",
                                    placeholder: "Optional note",
                                    text: $draft.note,
                                    axis: .vertical
                                )
                            }
                        }

                        EditorPanel(title: "Reminder", symbolName: draft.reminderEnabled ? "bell.fill" : "bell") {
                            VStack(alignment: .leading, spacing: 10) {
                                Toggle(isOn: $draft.reminderEnabled) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Nudge me if I forget")
                                            .font(.callout.weight(.semibold))
                                        Text(draft.reminderSummary)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                                .toggleStyle(.switch)

                                if draft.reminderEnabled {
                                    Stepper(value: $draft.reminderIntervalDays, in: 1...365) {
                                        Text("After \(draft.reminderIntervalDays) days")
                                            .font(.callout)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(16)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Log")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                    .keyboardShortcut(.cancelAction)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        onSave(draft)
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .accessibilityLabel("Done")
                    .keyboardShortcut(.defaultAction)
                    .daysBackProminentButton()
                }
            }
        }
    }
}

struct ActivityLogDraft {
    var completedAt: Date
    var note: String
    var reminderEnabled: Bool
    var reminderIntervalDays: Int

    init(
        completedAt: Date = .now,
        note: String = "",
        reminderEnabled: Bool,
        reminderIntervalDays: Int
    ) {
        self.completedAt = completedAt
        self.note = note
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalDays = reminderIntervalDays
    }

    init(item: Item) {
        self.completedAt = .now
        self.note = ""
        self.reminderEnabled = item.reminderEnabled
        self.reminderIntervalDays = item.reminderIntervalDays
    }

    var reminderSummary: String {
        reminderEnabled ? "A gentle reminder after \(reminderIntervalDays) days." : "No pings unless you ask."
    }

    func cleaned() -> ActivityLogDraft {
        ActivityLogDraft(
            completedAt: completedAt,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            reminderEnabled: reminderEnabled,
            reminderIntervalDays: reminderIntervalDays
        )
    }
}
