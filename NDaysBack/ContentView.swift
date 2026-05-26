//
//  ContentView.swift
//  NDaysBack
//
//  Created by Sai Krishna Gunda on 5/23/26.
//

import SwiftData
import SwiftUI
#if os(iOS)
import UIKit
#endif

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Item.lastCompletedAt, order: .reverse) private var items: [Item]

    @State private var activeSheet: ActiveSheet?
    @State private var searchText = ""
    @State private var iCloudSyncStatus = ICloudSyncStatus()

    private var sortedItems: [Item] {
        items.sorted { lhs, rhs in
            if lhs.logCount == 0 || rhs.logCount == 0 {
                return lhs.logCount > rhs.logCount
            }

            if lhs.lastCompletedAt != rhs.lastCompletedAt {
                return lhs.lastCompletedAt > rhs.lastCompletedAt
            }

            return lhs.createdAt > rhs.createdAt
        }
    }

    private var filteredItems: [Item] {
        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearchText.isEmpty else { return sortedItems }
        return sortedItems.filter { $0.matchesSearch(trimmedSearchText) }
    }

    private var isIPadLayout: Bool {
#if os(iOS)
        UIDevice.current.userInterfaceIdiom == .pad
#else
        false
#endif
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: isIPadLayout ? 330 : 280), spacing: isIPadLayout ? 18 : 16)]
    }

    private var contentMaxWidth: CGFloat {
        isIPadLayout ? 1240 : 1120
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if items.isEmpty {
                            EmptyActivitiesView(addAction: showAddSheet)
                                .transition(.scale(scale: 0.96).combined(with: .opacity))
                        } else if filteredItems.isEmpty {
                            SearchEmptyActivitiesView(
                                searchText: searchText,
                                clearAction: clearSearch
                            )
                            .transition(.scale(scale: 0.96).combined(with: .opacity))
                        } else {
                            if isIPadLayout && searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                IPadActivityOverview(items: sortedItems)
                                    .transition(.move(edge: .top).combined(with: .opacity))
                            }

                            LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                                ForEach(filteredItems) { item in
                                    ActivityCard(
                                        item: item,
                                        layout: isIPadLayout ? .expanded : .compact,
                                        editAction: { activeSheet = .edit(item) },
                                        historyAction: { activeSheet = .history(item) },
                                        logAction: { activeSheet = .log(item) },
                                        deleteAction: { delete(item) }
                                    )
                                    .transition(
                                        .asymmetric(
                                            insertion: .scale(scale: 0.94).combined(with: .opacity),
                                            removal: .scale(scale: 0.98).combined(with: .opacity)
                                        )
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, isIPadLayout ? 28 : 20)
                    .padding(.vertical, isIPadLayout ? 28 : 24)
                    .frame(maxWidth: contentMaxWidth)
                    .frame(maxWidth: .infinity)
                    .animation(.snappy(duration: 0.28), value: filteredItems.count)
                    .animation(.snappy(duration: 0.28), value: searchText)
                    .animation(.spring(response: 0.34, dampingFraction: 0.86), value: iCloudSyncStatus.state)
                }
            }
            .navigationTitle("Sincey")
            .searchable(text: $searchText, prompt: "Search activities")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .principal) {
                    SinceyTitleStatus(
                        state: iCloudSyncStatus.state,
                        lastCheckedAt: iCloudSyncStatus.lastCheckedAt
                    )
                }

                ToolbarItem(placement: .primaryAction) {
                    Button(action: showAddSheet) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add Activity")
                    .daysBackProminentButton()
                }
            }
            .sheet(item: $activeSheet, content: sheetView)
            .task {
                await iCloudSyncStatus.refresh()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return }
                refreshICloudStatus()
            }
        }
    }

    @ViewBuilder
    private func sheetView(_ sheet: ActiveSheet) -> some View {
        switch sheet {
        case .add:
            ActivityEditorView(mode: .add) { draft in
                let item = draft.makeItem()
                modelContext.insert(item)
                saveContext()
                Task { await ReminderScheduler.shared.refreshReminder(for: item) }
            }
        case .edit(let item):
            ActivityEditorView(mode: .edit(item)) { draft in
                update(item, with: draft)
            }
        case .history(let item):
            ActivityHistoryView(item: item) { log in
                delete(log, from: item)
            }
        case .log(let item):
            ActivityLogEditorView(item: item) { draft in
                log(item, with: draft)
            }
        }
    }

    private func showAddSheet() {
        activeSheet = .add
    }

    private func clearSearch() {
        searchText = ""
    }

    private func refreshICloudStatus() {
        Task { await iCloudSyncStatus.refresh() }
    }

    private func update(_ item: Item, with draft: ActivityDraft) {
        let cleanedDraft = draft.cleaned()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            item.title = cleanedDraft.title
            item.actionPhrase = cleanedDraft.actionPhrase
            item.symbolName = cleanedDraft.symbolName
            item.tintName = cleanedDraft.tintName
            item.notes = cleanedDraft.notes
            item.reminderEnabled = cleanedDraft.reminderEnabled
            item.reminderIntervalDays = cleanedDraft.reminderIntervalDays

            if let latestLog = item.sortedLogs.first {
                latestLog.completedAt = cleanedDraft.lastCompletedAt
                latestLog.note = cleanedDraft.notes
            } else {
                let log = ActivityLog(completedAt: cleanedDraft.lastCompletedAt, note: cleanedDraft.notes)
                modelContext.insert(log)
                item.addLog(log)
            }

            item.syncLastCompletedAtFromLogs()
        }

        saveContext()
        Task { await ReminderScheduler.shared.refreshReminder(for: item) }
    }

    private func log(_ item: Item, with draft: ActivityLogDraft) {
        let cleanedDraft = draft.cleaned()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            let log = ActivityLog(completedAt: cleanedDraft.completedAt, note: cleanedDraft.note)
            modelContext.insert(log)
            item.addLog(log)
            item.reminderEnabled = cleanedDraft.reminderEnabled
            item.reminderIntervalDays = cleanedDraft.reminderIntervalDays
            item.syncLastCompletedAtFromLogs()
            item.notes = item.sortedLogs.first?.note.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }

        saveContext()
        Task { await ReminderScheduler.shared.refreshReminder(for: item) }
    }

    private func delete(_ log: ActivityLog, from item: Item) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            item.removeLog(log)
            modelContext.delete(log)
            item.syncLastCompletedAtFromLogs()
            item.notes = item.sortedLogs.first?.note.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }

        saveContext()
        Task { await ReminderScheduler.shared.refreshReminder(for: item) }
    }

    private func delete(_ item: Item) {
        Task { await ReminderScheduler.shared.cancelReminder(for: item) }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            modelContext.delete(item)
        }

        saveContext()
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Failed to save Sincey data: \(error)")
        }
    }
}

private enum ActiveSheet: Identifiable {
    case add
    case edit(Item)
    case history(Item)
    case log(Item)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let item):
            return "edit-\(item.persistentModelID)"
        case .history(let item):
            return "history-\(item.persistentModelID)"
        case .log(let item):
            return "log-\(item.persistentModelID)"
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self, ActivityLog.self], inMemory: true)
}
