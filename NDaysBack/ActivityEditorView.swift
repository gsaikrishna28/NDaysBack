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

    fileprivate enum SaveFlowState: Equatable {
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
    @State private var showsSentenceWording = false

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

                DisclosureGroup("Sentence wording", isExpanded: $showsSentenceWording) {
                    VStack(alignment: .leading, spacing: 8) {
                        EditorTextField(
                            title: "After “You”",
                            placeholder: "logged this",
                            text: $draft.customActionPhrase
                        )

                        Text("Leave empty to use the smart sentence.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 6)
                }
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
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

struct EditorPanel<Content: View>: View {
    let title: String
    let symbolName: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbolName)
                .font(.headline)

            content
        }
        .padding(12)
        .daysBackGlass(cornerRadius: 20, tint: .white.opacity(0.12))
    }
}

private struct SaveFlowStatusView: View {
    let state: ActivityEditorView.SaveFlowState

    var body: some View {
        Label {
            Text(state.message)
                .font(.callout.weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        } icon: {
            Image(systemName: state.symbolName)
                .symbolEffect(.pulse, options: .repeating, value: state)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .daysBackGlass(cornerRadius: 18, tint: .white.opacity(0.22))
        .accessibilityElement(children: .combine)
    }
}

struct EditorTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            TextField(placeholder, text: $text, axis: axis)
                .textFieldStyle(.plain)
                .lineLimit(axis == .vertical ? 1...2 : 1...1)
                .frame(height: axis == .vertical ? 38 : 32, alignment: .topLeading)
                .padding(.horizontal, 12)
                .padding(.vertical, axis == .vertical ? 6 : 5)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.white.opacity(0.18), lineWidth: 1)
                }
        }
    }
}

struct ActivityDraft {
    var title: String
    var customActionPhrase: String
    var lastCompletedAt: Date
    var notes: String
    var reminderEnabled: Bool
    var reminderIntervalDays: Int
    var intelligentSuggestion: ActivitySuggestion?

    static let blank = ActivityDraft(
        title: "",
        customActionPhrase: "",
        lastCompletedAt: .now,
        notes: "",
        reminderEnabled: false,
        reminderIntervalDays: 30,
        intelligentSuggestion: nil
    )

    init(
        title: String,
        customActionPhrase: String,
        lastCompletedAt: Date,
        notes: String,
        reminderEnabled: Bool,
        reminderIntervalDays: Int,
        intelligentSuggestion: ActivitySuggestion? = nil
    ) {
        self.title = title
        self.customActionPhrase = customActionPhrase
        self.lastCompletedAt = lastCompletedAt
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderIntervalDays = reminderIntervalDays
        self.intelligentSuggestion = intelligentSuggestion
    }

    init(item: Item) {
        let suggestedPhrase = ActivitySuggestion.make(for: item.title).actionPhrase
        self.title = item.title
        self.customActionPhrase = item.actionPhrase == suggestedPhrase ? "" : item.actionPhrase
        self.lastCompletedAt = item.lastCompletedAt
        self.notes = item.notes
        self.reminderEnabled = item.reminderEnabled
        self.reminderIntervalDays = item.reminderIntervalDays
        self.intelligentSuggestion = nil
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var tint: Color {
        ItemTint.color(named: tintName)
    }

    var actionPhrase: String {
        let phrase = customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)
        return phrase.isEmpty ? suggestion.actionPhrase : phrase
    }

    var symbolName: String {
        suggestion.symbolName
    }

    var tintName: String {
        suggestion.tintName
    }

    var reminderSummary: String {
        reminderEnabled ? "A gentle reminder after \(reminderIntervalDays) days." : "No pings unless you ask."
    }

    func cleaned() -> ActivityDraft {
        ActivityDraft(
            title: ActivitySuggestion.displayTitle(for: title),
            customActionPhrase: customActionPhrase.trimmingCharacters(in: .whitespacesAndNewlines),
            lastCompletedAt: lastCompletedAt,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            reminderEnabled: reminderEnabled,
            reminderIntervalDays: reminderIntervalDays,
            intelligentSuggestion: intelligentSuggestion
        )
    }

    func makeItem() -> Item {
        let cleanedDraft = cleaned()

        return Item(
            title: cleanedDraft.title,
            actionPhrase: cleanedDraft.actionPhrase,
            symbolName: cleanedDraft.symbolName,
            tintName: cleanedDraft.tintName,
            lastCompletedAt: cleanedDraft.lastCompletedAt,
            notes: cleanedDraft.notes,
            reminderEnabled: cleanedDraft.reminderEnabled,
            reminderIntervalDays: cleanedDraft.reminderIntervalDays
        )
    }

    private var suggestion: ActivitySuggestion {
        intelligentSuggestion ?? ActivitySuggestion.make(for: title)
    }
}
