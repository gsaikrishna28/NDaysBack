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
    let deleteMemoryAction: (ActivityLog) -> Void

    private var sortedLogs: [ActivityLog] {
        item.sortedLogs
    }

    private var selectedLogs: [ActivityLog] {
        sortedLogs.filter { selectedLogIDs.contains($0.id) }
    }

    private var sectionTitle: String {
        item.challengeEnabled ? "Challenge progress" : "Memory trail"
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
                        .daysBackSurface(cornerRadius: 24, tint: item.tint.opacity(0.1))

                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 10) {
                                Text(sectionTitle)
                                    .font(.headline)

                                Spacer(minLength: 0)

                                if !sortedLogs.isEmpty {
                                    historyActions
                                }
                            }

                            if sortedLogs.isEmpty {
                                ContentUnavailableView(
                                    emptyTitle,
                                    systemImage: "tray",
                                    description: Text(emptyDescription)
                                )
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                            } else {
                                ForEach(Array(sortedLogs.enumerated()), id: \.element.id) { index, log in
                                    ActivityHistoryRow(
                                        item: item,
                                        isFirst: index == 0,
                                        isLast: index == sortedLogs.count - 1,
                                        isLatest: index == 0,
                                        log: log,
                                        isSelecting: isSelecting,
                                        isSelected: selectedLogIDs.contains(log.id),
                                        toggleSelection: { toggleSelection(for: log) },
                                        deleteAction: { deleteMemoryAction(log) },
                                        deleteLabel: item.challengeEnabled ? "Delete Check-In" : "Delete Memory",
                                        selectLabel: item.challengeEnabled ? "Select Check-In" : "Select Memory"
                                    )
                                }
                            }
                        }
                        .padding(18)
                        .daysBackSurface(cornerRadius: 24)
                    }
                    .padding(20)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(navigationTitle)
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
                    .daysBackPrimaryActionStyle()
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

    @ViewBuilder
    private var historyActions: some View {
        if isSelecting {
            Button {
                endSelection()
            } label: {
                Text("Cancel")
                    .frame(height: 36)
                    .padding(.horizontal, 12)
            }
            .font(.callout.weight(.semibold))
            .daysBackSecondaryActionStyle()

            Button(role: .destructive) {
                deleteSelectedLogs()
            } label: {
                Label("Delete", systemImage: "trash")
                    .labelStyle(.iconOnly)
                    .frame(width: 36, height: 36)
            }
            .daysBackSecondaryActionStyle()
            .disabled(selectedLogIDs.isEmpty)
            .accessibilityLabel(deleteSelectedAccessibilityLabel)
        } else {
            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    isSelecting = true
                }
            } label: {
                Label("Select", systemImage: "checklist")
                    .font(.callout.weight(.semibold))
                    .frame(height: 36)
                    .padding(.horizontal, 12)
            }
            .daysBackSecondaryActionStyle()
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
    let toggleSelection: () -> Void
    let deleteAction: () -> Void
    let deleteLabel: String
    let selectLabel: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if isSelecting {
                Button(action: toggleSelection) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isSelected ? item.tint : .secondary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSelected ? selectLabel.replacingOccurrences(of: "Select", with: "Deselect") : selectLabel)
            }

            timelineMarker

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(log.completedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.body.weight(.semibold))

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
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer()
        }
        .padding(14)
        .background(alignment: .topLeading) {
            timelineConnector
        }
        .contentShape(.rect)
        .onTapGesture(perform: toggleSelection)
        .contextMenu {
            Button(deleteLabel, systemImage: "trash", role: .destructive, action: deleteAction)
        }
        .accessibilityAction(named: Text(deleteLabel), deleteAction)
        .daysBackSurface(
            cornerRadius: 18,
            tint: isSelected ? item.tint.opacity(0.14) : nil
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(item.tint.opacity(isSelected ? 0.42 : 0), lineWidth: 1.5)
        }
    }

    private var timelineConnector: some View {
        GeometryReader { proxy in
            let topY = isFirst ? markerCenterY : -connectorRowOverlap
            let bottomY = isLast ? markerCenterY : proxy.size.height + connectorRowOverlap
            let height = max(0, bottomY - topY)

            Capsule()
                .fill(item.tint.opacity(0.24))
                .frame(width: 2, height: height)
                .position(x: markerCenterX, y: topY + height / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var timelineMarker: some View {
        ZStack {
            Circle()
                .fill(isLatest ? item.tint.opacity(0.18) : Color.secondary.opacity(0.12))
                .frame(width: 30, height: 30)

            if isLatest {
                Image(systemName: item.symbolName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(item.tint)
                    .frame(width: 18, height: 18)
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
        let selectionOffset: CGFloat = isSelecting ? 40 : 0
        return 14 + selectionOffset + 15
    }

    private var markerCenterY: CGFloat {
        14 + 1 + 15
    }

    private var connectorRowOverlap: CGFloat {
        6
    }

    private var displayNote: String {
        let logNote = log.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !logNote.isEmpty { return logNote }

        guard log.completedAt == item.lastCompletedAt else { return "" }
        return item.notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
