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
                    VStack(spacing: 12) {
                        detailsPanel

                        VStack(spacing: 12) {
                            challengePanel
                            if !draft.challengeEnabled {
                                timingPanel
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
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
                    .daysBackPrimaryActionStyle()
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
                EditorTextField(
                    title: draft.challengeEnabled ? "Challenge" : "Activity",
                    placeholder: draft.challengeEnabled ? "Read 10 pages, Workout, No sugar" : "Movie, Restaurant, Read Book",
                    text: $draft.title
                )

                if !draft.challengeEnabled {
                    EditorTextField(title: "Note", placeholder: "Optional note", text: $draft.notes, axis: .vertical)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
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

    private var challengePanel: some View {
        EditorPanel(title: "Challenge", symbolName: draft.challengeEnabled ? "flag.fill" : "flag") {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(isOn: $draft.challengeEnabled) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Make this a challenge")
                            .font(.callout.weight(.semibold))
                        Text(draft.challengeSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .toggleStyle(.switch)

                if draft.challengeEnabled {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Goal")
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
                    .transition(.opacity.combined(with: .move(edge: .top)))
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

        if mode.isAdding, !savingDraft.challengeEnabled, !title.isEmpty, currentIntelligenceState == .available {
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
}
