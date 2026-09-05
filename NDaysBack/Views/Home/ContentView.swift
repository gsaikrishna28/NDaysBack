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
    @State private var selectedReminderFilter: ReminderFilter = .all
    @State private var iCloudSyncStatus = ICloudSyncStatus()
    @State private var reminderAlert: ReminderAlert?

    private var sortedItems: [Item] {
        items.sorted(by: shouldSortByRecentActivity)
    }

    private var searchedItems: [Item] {
        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearchText.isEmpty else { return sortedItems }
        return sortedItems.filter { $0.matchesSearch(trimmedSearchText) }
    }

    private var filteredItems: [Item] {
        let matchingItems = searchedItems.filter(selectedReminderFilter.includes)
        guard selectedReminderFilter != .all else { return matchingItems }
        return matchingItems.sorted(by: shouldSortByReminderDueDate)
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
                        } else {
                            if !searchedItems.isEmpty {
                                ReminderFilterBar(
                                    items: searchedItems,
                                    selection: $selectedReminderFilter
                                )
                                .transition(.move(edge: .top).combined(with: .opacity))
                            }

                            if searchedItems.isEmpty {
                                SearchEmptyActivitiesView(
                                    searchText: searchText,
                                    clearAction: clearSearch
                                )
                                .transition(.scale(scale: 0.96).combined(with: .opacity))
                            } else if filteredItems.isEmpty {
                                ReminderFilterEmptyActivitiesView(
                                    filter: selectedReminderFilter,
                                    clearAction: clearReminderFilter
                                )
                                .transition(.scale(scale: 0.96).combined(with: .opacity))
                            } else {
                                activityGrid
                            }
                        }
                    }
                    .padding(.horizontal, isIPadLayout ? 28 : 20)
                    .padding(.vertical, isIPadLayout ? 28 : 24)
                    .frame(maxWidth: contentMaxWidth)
                    .frame(maxWidth: .infinity)
                    .animation(.snappy(duration: 0.28), value: filteredItems.count)
                    .animation(.snappy(duration: 0.28), value: searchText)
                    .animation(.snappy(duration: 0.28), value: selectedReminderFilter)
                    .animation(.spring(response: 0.34, dampingFraction: 0.86), value: iCloudSyncStatus.state)
                }
            }
            .navigationTitle("Sincey")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .iPadSearchable(
                text: $searchText,
                isEnabled: isIPadLayout,
                prompt: "Search activities"
            )
            .toolbar {
                ToolbarItem(placement: .principal) {
                    SinceyTitleStatus(
                        state: iCloudSyncStatus.state,
                        lastCheckedAt: iCloudSyncStatus.lastCheckedAt
                    )
                }

                if isIPadLayout {
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: showAddSheet) {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Add Activity")
                        .daysBackPrimaryActionStyle()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !isIPadLayout {
                    HomeSearchAddBar(
                        searchText: $searchText,
                        addAction: showAddSheet
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                }
            }
            .sheet(item: $activeSheet, content: sheetView)
            .alert(item: $reminderAlert) { alert in
                Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    dismissButton: .default(Text("OK"))
                )
            }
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
    private var activityGrid: some View {
        if isIPadLayout &&
            searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            selectedReminderFilter == .all {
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

    private func shouldSortByRecentActivity(_ lhs: Item, _ rhs: Item) -> Bool {
        if lhs.logCount == 0 || rhs.logCount == 0 {
            return lhs.logCount > rhs.logCount
        }

        if lhs.lastCompletedAt != rhs.lastCompletedAt {
            return lhs.lastCompletedAt > rhs.lastCompletedAt
        }

        return lhs.createdAt > rhs.createdAt
    }

    private func shouldSortByReminderDueDate(_ lhs: Item, _ rhs: Item) -> Bool {
        if let lhsReminderDate = lhs.nextReminderDate,
           let rhsReminderDate = rhs.nextReminderDate,
           lhsReminderDate != rhsReminderDate {
            return lhsReminderDate < rhsReminderDate
        }

        return shouldSortByRecentActivity(lhs, rhs)
    }

    private func clearReminderFilter() {
        selectedReminderFilter = .all
    }

    @ViewBuilder
    private func sheetView(_ sheet: ActiveSheet) -> some View {
        switch sheet {
        case .add:
            ActivityEditorView(mode: .add) { draft in
                let item = draft.makeItem()
                modelContext.insert(item)
                saveContext()
                refreshReminder(for: item)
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
            item.challengeEnabled = cleanedDraft.challengeEnabled
            item.challengeTargetCount = cleanedDraft.challengeTargetCount
            item.challengeWeekdaysRawValue = cleanedDraft.challengeWeekdaysRawValue

            if !cleanedDraft.challengeEnabled {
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
        }

        saveContext()
        refreshReminder(for: item)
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
        refreshReminder(for: item)
    }

    private func delete(_ log: ActivityLog, from item: Item) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            item.removeLog(log)
            modelContext.delete(log)
            item.syncLastCompletedAtFromLogs()
            item.notes = item.sortedLogs.first?.note.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }

        saveContext()
        refreshReminder(for: item)
    }

    private func delete(_ item: Item) {
        Task { await ReminderScheduler.shared.cancelReminder(for: item) }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            modelContext.delete(item)
        }

        saveContext()
    }

    private func refreshReminder(for item: Item) {
        Task {
            switch await ReminderScheduler.shared.refreshReminder(for: item) {
            case .notNeeded, .scheduled:
                break
            case .authorizationDenied:
                reminderAlert = ReminderAlert(
                    title: "Notifications Are Off",
                    message: "Enable notifications for Sincey in Settings, then save the activity again."
                )
            case .failed:
                reminderAlert = ReminderAlert(
                    title: "Reminder Not Scheduled",
                    message: "Sincey couldn't schedule this reminder. Please try again."
                )
            }
        }
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Failed to save Sincey data: \(error)")
        }
    }
}

private struct ReminderAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

private extension View {
    @ViewBuilder
    func iPadSearchable(text: Binding<String>, isEnabled: Bool, prompt: String) -> some View {
        if isEnabled {
            searchable(text: text, prompt: prompt)
        } else {
            self
        }
    }
}

private struct HomeSearchAddBar: View {
    @Binding var searchText: String
    let addAction: () -> Void

    @ViewBuilder
    var body: some View {
#if os(visionOS)
        controls
#else
        GlassEffectContainer(spacing: 10) {
            controls
        }
#endif
    }

    private var controls: some View {
        HStack(spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: "magnifyingglass")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)

                TextField("Search activities", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .submitLabel(.search)

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .frame(maxWidth: .infinity)
            .daysBackFloatingSurface(cornerRadius: 18)

            Button(action: addAction) {
                Image(systemName: "plus")
                    .font(.headline.weight(.bold))
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Add Activity")
            .buttonBorderShape(.circle)
            .daysBackPrimaryActionStyle()
        }
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
    }
}

private enum ReminderFilter: String, CaseIterable, Identifiable {
    case all
    case upcoming
    case overdue
    case today

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .overdue:
            return "Overdue"
        case .today:
            return "Today"
        case .upcoming:
            return "Upcoming"
        }
    }

    var emptyTitle: String {
        switch self {
        case .all:
            return "No activities"
        case .overdue:
            return "Nothing overdue"
        case .today:
            return "Nothing due today"
        case .upcoming:
            return "Nothing upcoming"
        }
    }

    var emptyMessage: String {
        switch self {
        case .all:
            return "There are no activities to show."
        case .overdue:
            return "You are caught up on overdue nudges."
        case .today:
            return "No reminders need attention today."
        case .upcoming:
            return "No future reminders are scheduled for this search."
        }
    }

    var symbolName: String {
        switch self {
        case .all:
            return "square.grid.2x2"
        case .overdue:
            return "exclamationmark.circle.fill"
        case .today:
            return "sun.max.fill"
        case .upcoming:
            return "calendar"
        }
    }

    var tint: Color {
        switch self {
        case .all:
            return .accentColor
        case .overdue:
            return .red
        case .today:
            return .orange
        case .upcoming:
            return .teal
        }
    }

    func includes(_ item: Item) -> Bool {
        switch self {
        case .all:
            return true
        case .overdue:
            if case .overdue = item.reminderDueStatus { return true }
            return false
        case .today:
            return item.reminderDueStatus == .dueToday
        case .upcoming:
            if case .upcoming = item.reminderDueStatus { return true }
            return false
        }
    }

    func count(in items: [Item]) -> Int {
        items.filter(includes).count
    }
}

private struct ReminderFilterBar: View {
    let items: [Item]
    @Binding var selection: ReminderFilter

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                ForEach(ReminderFilter.allCases) { filter in
                    filterButton(filter, fillsWidth: false)
                }
            }
            .fixedSize(horizontal: true, vertical: false)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10)
                ],
                spacing: 10
            ) {
                ForEach(ReminderFilter.allCases) { filter in
                    filterButton(filter, fillsWidth: true)
                }
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .contain)
    }

    private func filterButton(_ filter: ReminderFilter, fillsWidth: Bool) -> some View {
        Button {
            selection = filter
        } label: {
            ReminderFilterChip(
                filter: filter,
                count: filter.count(in: items),
                isSelected: selection == filter
            )
            .frame(maxWidth: fillsWidth ? .infinity : nil)
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: !fillsWidth, vertical: false)
        .accessibilityLabel("\(filter.title), \(filter.count(in: items)) activities")
    }
}

private struct ReminderFilterChip: View {
    let filter: ReminderFilter
    let count: Int
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: filter.symbolName)
                .font(.caption.weight(.bold))

            Text(filter.title)
                .font(.callout.weight(.semibold))

            Text("\(count)")
                .font(.caption.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(isSelected ? .white : filter.tint)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    isSelected ? .white.opacity(0.22) : filter.tint.opacity(0.14),
                    in: Capsule()
                )
        }
        .lineLimit(1)
        .foregroundStyle(isSelected ? .white : filter.tint)
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background(
            isSelected ? filter.tint.gradient : Color.primary.opacity(0.06).gradient,
            in: Capsule()
        )
        .overlay {
            Capsule()
                .stroke(filter.tint.opacity(isSelected ? 0 : 0.24), lineWidth: 1)
        }
    }
}

private struct ReminderFilterEmptyActivitiesView: View {
    let filter: ReminderFilter
    let clearAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: filter.symbolName)
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(filter.tint)
                .frame(width: 64, height: 64)
                .background(
                    filter.tint.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 8) {
                Text(filter.emptyTitle)
                    .font(.title2.weight(.bold))

                Text(filter.emptyMessage)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: clearAction) {
                Label("Show all", systemImage: "square.grid.2x2")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackSurface(cornerRadius: 28)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self, ActivityLog.self], inMemory: true)
}
