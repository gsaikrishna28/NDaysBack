//
//  ActivityHistoryView.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI
import SwiftData

struct ActivityHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isSelecting = false
    @State private var selectedLogIDs = Set<ActivityLog.ID>()

    let item: Item
    let focusedLogID: ActivityLog.ID?
    let deleteMemoryAction: (ActivityLog) -> Void

    private var sortedLogs: [ActivityLog] {
        item.sortedLogs
    }

    private var selectedLogs: [ActivityLog] {
        sortedLogs.filter { selectedLogIDs.contains($0.id) }
    }

    private var sectionTitle: String {
        item.challengeEnabled ? "Check-ins" : "Timeline"
    }

    private var emptyTitle: String {
        item.challengeEnabled ? "No check-ins yet" : "No memories yet"
    }

    private var emptyDescription: String {
        item.challengeEnabled ? "Log a check-in when you complete a tracked day." : "Add a log when this happens again."
    }

    private var navigationTitle: String {
        item.challengeEnabled ? "Progress" : "History"
    }

    private var deleteLogLabel: String {
        item.challengeEnabled ? "Delete Check-In" : "Delete Memory"
    }

    private var selectLogLabel: String {
        item.challengeEnabled ? "Select Check-In" : "Select Memory"
    }

    private var logCountLabel: String {
        let noun: String

        if item.challengeEnabled {
            noun = sortedLogs.count == 1 ? "check-in" : "check-ins"
        } else {
            noun = sortedLogs.count == 1 ? "memory" : "memories"
        }

        return "\(sortedLogs.count) \(noun)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()
                historyScrollView
            }
            .navigationTitle(navigationTitle)
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        dismiss()
                    }
                }
            }
            .onChange(of: sortedLogs.map(\.id)) { _, logIDs in
                selectedLogIDs.formIntersection(Set(logIDs))

                if logIDs.isEmpty {
                    isSelecting = false
                }
            }
        }
    }

    private var historyScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    activitySummary
                    historySection
                }
                .padding(20)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .task(id: focusedLogID) {
                guard let focusedLogID else { return }
                await Task.yield()

                withAnimation(.snappy(duration: 0.3)) {
                    proxy.scrollTo(focusedLogID, anchor: .center)
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            historySectionHeader
            historySectionContent
        }
    }

    private var historySectionHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(sectionTitle)
                    .font(.title3.weight(.bold))

                if !sortedLogs.isEmpty {
                    Text(logCountLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            if !sortedLogs.isEmpty {
                historyActions
            }
        }
    }

    @ViewBuilder
    private var historySectionContent: some View {
        if sortedLogs.isEmpty {
            ContentUnavailableView(
                emptyTitle,
                systemImage: "tray",
                description: Text(emptyDescription)
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        } else {
            historyTimeline
        }
    }

    private var historyTimeline: some View {
        let logs = sortedLogs

        return VStack(spacing: 0) {
            ForEach(Array(logs.enumerated()), id: \.element.id) { index, log in
                makeHistoryRow(log: log, index: index, logCount: logs.count)
                    .id(log.id)

                if index < logs.count - 1 {
                    Divider()
                        .padding(.leading, 60)
                }
            }
        }
        .padding(.horizontal, 10)
        .daysBackSurface(cornerRadius: 24)
    }

    private func makeHistoryRow(log: ActivityLog, index: Int, logCount: Int) -> ActivityHistoryRow {
        ActivityHistoryRow(
            item: item,
            isFirst: index == 0,
            isLast: index == logCount - 1,
            isLatest: index == 0,
            log: log,
            isSelecting: isSelecting,
            isSelected: selectedLogIDs.contains(log.id),
            isFocused: focusedLogID == log.id,
            toggleSelection: { toggleSelection(for: log) },
            deleteAction: { deleteMemoryAction(log) },
            deleteLabel: deleteLogLabel,
            selectLabel: selectLogLabel
        )
    }

    private var activitySummary: some View {
        HStack(spacing: 14) {
            Image(systemName: item.symbolName)
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(
                    item.tint.gradient,
                    in: RoundedRectangle(cornerRadius: 17, style: .continuous)
                )
                .shadow(color: item.tint.opacity(0.22), radius: 10, y: 5)

            VStack(alignment: .leading, spacing: 5) {
                Text(item.cardTitle)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(item.timelineSentence)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackSurface(cornerRadius: 24, tint: item.tint.opacity(0.08))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var historyActions: some View {
        if isSelecting {
            Button {
                endSelection()
            } label: {
                Text("Cancel")
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .buttonStyle(.plain)

            Button(role: .destructive) {
                deleteSelectedLogs()
            } label: {
                Label("Delete", systemImage: "trash")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.12), in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(selectedLogIDs.isEmpty)
            .accessibilityLabel(deleteSelectedAccessibilityLabel)
        } else {
            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    isSelecting = true
                }
            } label: {
                Label("Select", systemImage: "checkmark.circle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(item.tint)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .background(item.tint.opacity(0.12), in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var deleteSelectedAccessibilityLabel: String {
        if item.challengeEnabled {
            return selectedLogIDs.count == 1 ? "Delete selected check-in" : "Delete selected check-ins"
        }

        return selectedLogIDs.count == 1 ? "Delete selected memory" : "Delete selected memories"
    }

    private func toggleSelection(for log: ActivityLog) {
        guard isSelecting else { return }

        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            if selectedLogIDs.contains(log.id) {
                selectedLogIDs.remove(log.id)
            } else {
                selectedLogIDs.insert(log.id)
            }
        }
    }

    private func endSelection() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            isSelecting = false
            selectedLogIDs.removeAll()
        }
    }

    private func deleteSelectedLogs() {
        let logsToDelete = selectedLogs
        guard !logsToDelete.isEmpty else { return }

        logsToDelete.forEach(deleteMemoryAction)
        endSelection()
    }
}

private struct ActivityHistoryRow: View {
    let item: Item
    let isFirst: Bool
    let isLast: Bool
    let isLatest: Bool
    let log: ActivityLog
    let isSelecting: Bool
    let isSelected: Bool
    let isFocused: Bool
    let toggleSelection: () -> Void
    let deleteAction: () -> Void
    let deleteLabel: String
    let selectLabel: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            marker

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(log.completedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.headline)

                    if isLatest {
                        Text("Latest")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(item.tint)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(item.tint.opacity(0.14), in: Capsule())
                    }
                }

                Text(DaysBackValue(date: log.completedAt).sentenceLabel.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if !displayNote.isEmpty {
                    Text(displayNote)
                        .font(.callout)
                        .foregroundStyle(Color.primary.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 8)

            if !isSelecting {
                Menu {
                    Button(deleteLabel, systemImage: "trash", role: .destructive, action: deleteAction)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 36, height: 36)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("More options for \(log.completedAt.formatted(date: .abbreviated, time: .omitted))")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .background(alignment: .topLeading) {
            timelineConnector
        }
        .background {
            if isSelected || isFocused {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(item.tint.opacity(isSelected ? 0.12 : 0.08))
            }
        }
        .contentShape(.rect)
        .onTapGesture(perform: toggleSelection)
        .contextMenu {
            Button(deleteLabel, systemImage: "trash", role: .destructive, action: deleteAction)
        }
        .accessibilityAction(named: Text(deleteLabel), deleteAction)
        .accessibilityAction(
            named: Text(isSelected ? selectLabel.replacingOccurrences(of: "Select", with: "Deselect") : selectLabel),
            toggleSelection
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var timelineConnector: some View {
        GeometryReader { proxy in
            let topY = isFirst ? markerCenterY : 0
            let bottomY = isLast ? markerCenterY : proxy.size.height
            let height = max(0, bottomY - topY)

            Capsule()
                .fill(item.tint.opacity(0.24))
                .frame(width: 2, height: height)
                .position(x: markerCenterX, y: topY + height / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var marker: some View {
        if isSelecting {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title2.weight(.semibold))
                .foregroundStyle(isSelected ? item.tint : .secondary)
                .frame(width: 34, height: 34)
                .accessibilityHidden(true)
        } else {
            timelineMarker
        }
    }

    private var timelineMarker: some View {
        ZStack {
            Circle()
                .fill(isLatest ? item.tint.opacity(0.18) : Color.secondary.opacity(0.12))
                .frame(width: 34, height: 34)

            if isLatest {
                Image(systemName: item.symbolName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(item.tint)
                    .frame(width: 20, height: 20)
            } else {
                Circle()
                    .fill(item.tint.opacity(0.72))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.top, 1)
        .accessibilityHidden(true)
    }

    private var markerCenterX: CGFloat {
        12 + 17
    }

    private var markerCenterY: CGFloat {
        16 + 17
    }

    private var displayNote: String {
        let logNote = log.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !logNote.isEmpty { return logNote }

        guard log.completedAt == item.lastCompletedAt else { return "" }
        return item.notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
