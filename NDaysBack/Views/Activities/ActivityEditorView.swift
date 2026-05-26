//
//  ActivityEditorView.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct ActivityEditorView: View {
    enum Mode {
        case add
        case edit(Item)

        var title: String {
            switch self {
            case .add:
                return "New Activity"
            case .edit:
                return "Edit Activity"
            }
        }
    }

    enum SaveFlowState: Equatable {
        case idle
        case classifying
        case saving

        var isActive: Bool {
            self != .idle
        }

        var symbolName: String {
            switch self {
            case .idle:
                return "checkmark"
            case .classifying:
                return "sparkles"
            case .saving:
                return "checkmark.circle.fill"
            }
        }

        var message: String {
            switch self {
            case .idle:
                return ""
            case .classifying:
                return "Choosing the right wording and icon..."
            case .saving:
                return "Saving memory..."
            }
        }

        var accessibilityLabel: String {
            switch self {
            case .idle:
                return "Done"
            case .classifying:
                return "Using on-device intelligence"
            case .saving:
                return "Saving memory"
            }
        }
    }

    @Environment(\.dismiss) private var dismiss

    let mode: Mode
    let onSave: (ActivityDraft) -> Void

    @State private var draft: ActivityDraft
    @State private var saveFlowState: SaveFlowState = .idle

    init(mode: Mode, onSave: @escaping (ActivityDraft) -> Void) {
        self.mode = mode
        self.onSave = onSave

        switch mode {
        case .add:
            _draft = State(initialValue: .blank)
        case .edit(let item):
            _draft = State(initialValue: ActivityDraft(item: item))
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()
                ScrollView {
                    VStack(spacing: 12) {
                        detailsPanel

                        VStack(spacing: 12) {
                            timingPanel
                            reminderPanel
                        }
                    }
                    .padding(16)
                }
                .scrollIndicators(.hidden)

                if saveFlowState.isActive {
                    VStack {
                        Spacer()
                        SaveFlowStatusView(state: saveFlowState)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 20)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle(mode.title)
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: close) {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                    .disabled(saveFlowState.isActive)
                    .keyboardShortcut(.cancelAction)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(action: save) {
                        if saveFlowState.isActive {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Image(systemName: "checkmark")
                        }
                    }
                    .accessibilityLabel(saveFlowState.accessibilityLabel)
                    .disabled(!canSave)
                    .keyboardShortcut(.defaultAction)
                    .daysBackProminentButton()
                }
            }
            .animation(.spring(response: 0.28, dampingFraction: 0.86), value: saveFlowState)
        }
    }

    private var canSave: Bool {
        draft.isValid && !saveFlowState.isActive
    }

    private var detailsPanel: some View {
        EditorPanel(title: "Details", symbolName: "text.badge.plus") {
            VStack(spacing: 8) {
                EditorTextField(title: "Activity", placeholder: "Movie, Restaurant, Read Book", text: $draft.title)
                EditorTextField(title: "Note", placeholder: "Optional note", text: $draft.notes, axis: .vertical)
            }
        }
    }

    private var timingPanel: some View {
        EditorPanel(title: "Timing", symbolName: "calendar") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Last time")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                DatePicker(
                    "Last time",
                    selection: $draft.lastCompletedAt,
                    in: ...Date.now,
                    displayedComponents: .date
                )
                .labelsHidden()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var reminderPanel: some View {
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

    private func close() {
        dismiss()
    }

    private func save() {
        Task { await saveActivity() }
    }

    private func saveActivity() async {
        guard canSave else { return }

        var savingDraft = draft
        let title = savingDraft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentIntelligenceState = ActivityIntelligence.shared.state

        if mode.isAdding, !title.isEmpty, currentIntelligenceState == .available {
            saveFlowState = .classifying
            let suggestion = await ActivityIntelligence.shared.suggestion(for: title)
            savingDraft.intelligentSuggestion = suggestion

            if savingDraft.reminderIntervalDays == ActivityDraft.blank.reminderIntervalDays,
               let reminderIntervalDays = suggestion?.reminderIntervalDays {
                savingDraft.reminderIntervalDays = reminderIntervalDays
            }
        }

        saveFlowState = .saving
        onSave(savingDraft.cleaned())
        dismiss()
    }
}

extension ActivityEditorView.Mode {
    var isAdding: Bool {
        if case .add = self { return true }
        return false
    }
}

