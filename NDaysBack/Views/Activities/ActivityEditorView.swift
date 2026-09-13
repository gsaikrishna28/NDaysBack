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
                return "Saving..."
            }
        }

        var accessibilityLabel: String {
            switch self {
            case .idle:
                return "Done"
            case .classifying:
                return "Using on-device intelligence"
            case .saving:
                return "Saving"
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
                    VStack(alignment: .leading, spacing: 24) {
                        editorIntroduction
                        detailsPanel

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tracking")
                                .font(.title3.weight(.bold))
                                .padding(.horizontal, 2)

                            trackingPanel
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 22)
                    .frame(maxWidth: 640)
                    .frame(maxWidth: .infinity)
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
                    .daysBackPrimaryActionStyle()
                }
            }
            .animation(.spring(response: 0.28, dampingFraction: 0.86), value: saveFlowState)
        }
    }

    private var canSave: Bool {
        draft.isValid && !saveFlowState.isActive
    }

    private var editorIntroduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(mode.isAdding ? "What would you like to track?" : "Update your activity")
                .font(.title2.weight(.bold))

            Text("Add the essentials first, then choose how Sincey should keep track of it.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 2)
    }

    private var detailsPanel: some View {
        EditorPanel(
            title: draft.challengeEnabled ? "Challenge details" : "Activity details",
            symbolName: draft.challengeEnabled ? "flag.fill" : "sparkles"
        ) {
            VStack(spacing: 16) {
                EditorTextField(
                    title: draft.challengeEnabled ? "Challenge" : "Activity",
                    placeholder: draft.challengeEnabled ? "e.g. Read 10 pages" : "e.g. Read a book",
                    text: $draft.title
                )

                if !draft.challengeEnabled {
                    EditorTextField(title: "Note", placeholder: "Optional note", text: $draft.notes, axis: .vertical)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private var trackingPanel: some View {
        VStack(spacing: 0) {
            challengePanel

            if !draft.challengeEnabled {
                optionDivider

                timingPanel
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            optionDivider
            reminderPanel
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .daysBackSurface(cornerRadius: 24)
        .animation(.snappy(duration: 0.26), value: draft.challengeEnabled)
        .animation(.snappy(duration: 0.26), value: draft.reminderEnabled)
    }

    private var optionDivider: some View {
        Divider()
            .padding(.leading, 48)
    }

    private var timingPanel: some View {
        HStack(spacing: 12) {
            EditorOptionIcon(symbolName: "calendar", tint: .blue)

            VStack(alignment: .leading, spacing: 3) {
                Text("Last completed")
                    .font(.callout.weight(.semibold))
                Text("When it last happened")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            DatePicker(
                "Last completed",
                selection: $draft.lastCompletedAt,
                in: ...Date.now,
                displayedComponents: .date
            )
            .labelsHidden()
        }
        .padding(.vertical, 14)
    }

    private var reminderPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: $draft.reminderEnabled) {
                HStack(spacing: 12) {
                    EditorOptionIcon(
                        symbolName: draft.reminderEnabled ? "bell.fill" : "bell",
                        tint: .indigo
                    )

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Reminder")
                            .font(.callout.weight(.semibold))
                        Text(draft.reminderSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .toggleStyle(.switch)
            .tint(.accentColor)
            .padding(.vertical, 14)

            if draft.reminderEnabled {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Remind me")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Stepper(value: $draft.reminderIntervalDays, in: 1...365) {
                        Text("After \(draft.reminderIntervalDays) days")
                            .font(.callout.weight(.medium))
                            .monospacedDigit()
                    }
                    .padding(12)
                    .background(
                        Color.primary.opacity(0.05),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
                }
                .padding(.leading, 48)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var challengePanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: $draft.challengeEnabled) {
                HStack(spacing: 12) {
                    EditorOptionIcon(
                        symbolName: draft.challengeEnabled ? "flag.fill" : "flag",
                        tint: .orange
                    )

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Challenge")
                            .font(.callout.weight(.semibold))
                        Text(draft.challengeSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .toggleStyle(.switch)
            .tint(.accentColor)
            .padding(.vertical, 14)

            if draft.challengeEnabled {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Goal length")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        ChallengeLengthPresetButton(
                            title: "50",
                            isSelected: draft.challengeTargetCount == 50
                        ) {
                            draft.challengeTargetCount = 50
                        }

                        ChallengeLengthPresetButton(
                            title: "100",
                            isSelected: draft.challengeTargetCount == 100
                        ) {
                            draft.challengeTargetCount = 100
                        }

                        Stepper(value: $draft.challengeTargetCount, in: 1...999) {
                            HStack(spacing: 6) {
                                TextField("Days", value: $draft.challengeTargetCount, format: .number)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 54)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                                Text("days")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Text("Track on")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    ChallengeWeekdaySelector(rawValue: $draft.challengeWeekdaysRawValue)
                }
                .padding(.leading, 48)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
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
        let shouldGeneratePhrase = mode.shouldGeneratePhrase(
            for: title,
            challengeEnabled: savingDraft.challengeEnabled
        )

        if shouldGeneratePhrase {
            savingDraft.customActionPhrase = ""
            savingDraft.intelligentSuggestion = nil

            if currentIntelligenceState == .available {
                saveFlowState = .classifying
                let suggestion = await ActivityIntelligence.shared.suggestion(for: title)
                savingDraft.intelligentSuggestion = suggestion

                if savingDraft.reminderIntervalDays == ActivityDraft.blank.reminderIntervalDays,
                   let reminderIntervalDays = suggestion?.reminderIntervalDays {
                    savingDraft.reminderIntervalDays = reminderIntervalDays
                }
            }
        }

        saveFlowState = .saving
        onSave(savingDraft.cleaned())
        dismiss()
    }
}

private struct ChallengeLengthPresetButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.callout.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(isSelected ? .white : Color.accentColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.accentColor.gradient : Color.accentColor.opacity(0.14).gradient,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title) day challenge")
    }
}

private struct ChallengeWeekdaySelector: View {
    @Binding var rawValue: Int

    private var weekdaySet: ChallengeWeekdaySet {
        let set = ChallengeWeekdaySet(rawValue: rawValue)
        return set.isEmpty ? .all : set
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ChallengeSchedulePresetButton(
                    title: "Every day",
                    isSelected: weekdaySet.normalizedRawValue == ChallengeWeekdaySet.all.rawValue
                ) {
                    rawValue = ChallengeWeekdaySet.all.rawValue
                }

                ChallengeSchedulePresetButton(
                    title: "Weekdays",
                    isSelected: weekdaySet.normalizedRawValue == ChallengeWeekdaySet.weekdays.rawValue
                ) {
                    rawValue = ChallengeWeekdaySet.weekdays.rawValue
                }
            }

            HStack(spacing: 7) {
                ForEach(ChallengeWeekday.displayOrder) { weekday in
                    Button {
                        toggle(weekday)
                    } label: {
                        Text(weekday.shortLabel)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(weekdaySet.contains(weekday) ? .white : Color.accentColor)
                            .frame(width: 32, height: 32)
                            .background(
                                weekdaySet.contains(weekday)
                                    ? Color.accentColor.gradient
                                    : Color.accentColor.opacity(0.14).gradient,
                                in: Circle()
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(weekday.fullName)
                    .accessibilityAddTraits(weekdaySet.contains(weekday) ? .isSelected : [])
                }
            }
        }
    }

    private func toggle(_ weekday: ChallengeWeekday) {
        var set = weekdaySet
        set.set(weekday, isIncluded: !set.contains(weekday))
        rawValue = set.normalizedRawValue
    }
}

private struct ChallengeSchedulePresetButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? .white : Color.accentColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    isSelected ? Color.accentColor.gradient : Color.accentColor.opacity(0.14).gradient,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}

extension ActivityEditorView.Mode {
    var isAdding: Bool {
        if case .add = self { return true }
        return false
    }

    func shouldGeneratePhrase(for title: String, challengeEnabled: Bool) -> Bool {
        guard !challengeEnabled, !title.isEmpty else { return false }

        switch self {
        case .add:
            return true
        case .edit(let item):
            let savedTitle = ActivitySuggestion.displayTitle(for: item.title)
            let editedTitle = ActivitySuggestion.displayTitle(for: title)
            let savedPhrase = item.actionPhrase.trimmingCharacters(in: .whitespacesAndNewlines)

            return item.challengeEnabled || savedPhrase.isEmpty || savedTitle != editedTitle
        }
    }
}
