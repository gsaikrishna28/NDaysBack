//
//  ActivityCard.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

enum ActivityCardLayout {
    case compact
    case expanded
}

struct ActivityCard: View {
    let item: Item
    let layout: ActivityCardLayout
    let editAction: () -> Void
    let historyAction: () -> Void
    let logAction: () -> Void
    let deleteAction: () -> Void

    @State private var hasAppeared = false

    @ViewBuilder
    var body: some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            GlassEffectContainer(spacing: 10) {
                cardContent
            }
        } else {
            cardContent
        }
    }

    @ViewBuilder
    private var cardContent: some View {
        switch layout {
        case .compact:
            compactCardContent
        case .expanded:
            expandedCardContent
        }
    }

    private var compactCardContent: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: historyAction) {
                HStack(alignment: .center, spacing: 12) {
                    icon
                    summaryText
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.timelineSentence)

            VStack(alignment: .trailing, spacing: 9) {
                HStack(spacing: 6) {
                    ageBadge
                    overflowMenu
                }

                Button(action: logAction) {
                    Image(systemName: "plus")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 42, height: 42)
                        .symbolEffect(.bounce, value: item.logCount)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Log \(item.title)")
                .daysBackGlass(cornerRadius: 21, tint: Color.accentColor.opacity(0.22), interactive: true)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackGlass(cornerRadius: 22, tint: .clear, interactive: true)
        .activityCardEntrance(hasAppeared: hasAppeared, item: item)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var expandedCardContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                icon

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(item.compactMetadata)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                ageBadge
                overflowMenu
            }

            Button(action: historyAction) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.activitySummary)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .contentTransition(.numericText())

                    if let reminderStatusLabel = item.reminderStatusLabel {
                        ReminderStatusBadge(
                            status: item.reminderDueStatus,
                            label: reminderStatusLabel
                        )
                    }

                    if !item.latestNote.isEmpty {
                        Text(item.latestNote)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.timelineSentence)

            Spacer(minLength: 0)

            HStack(spacing: 10) {
                Button(action: historyAction) {
                    Label("History", systemImage: "clock")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .daysBackGlass(cornerRadius: 16, tint: .white.opacity(0.12), interactive: true)

                Button(action: logAction) {
                    Label("Log", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                        .symbolEffect(.bounce, value: item.logCount)
                }
                .daysBackProminentButton()
            }
            .font(.callout.weight(.semibold))
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .leading)
        .daysBackGlass(cornerRadius: 26, tint: .clear, interactive: true)
        .activityCardEntrance(hasAppeared: hasAppeared, item: item)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var summaryText: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(item.title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text(item.activitySummary)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .contentTransition(.numericText())

            Text(item.compactMetadata)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if let reminderStatusLabel = item.reminderStatusLabel {
                ReminderStatusBadge(
                    status: item.reminderDueStatus,
                    label: reminderStatusLabel
                )
            }

            if !item.latestNote.isEmpty {
                Text(item.latestNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private var icon: some View {
        Image(systemName: item.symbolName)
            .font(.title3.weight(.semibold))
            .foregroundStyle(item.tint)
            .frame(width: 44, height: 44)
            .daysBackGlass(cornerRadius: 15, tint: item.tint.opacity(0.2))
    }

    private var ageBadge: some View {
        Text(item.compactDaysBackLabel)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(item.tint)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(item.tint.opacity(0.14), in: Capsule())
            .contentTransition(.numericText())
            .animation(.bouncy(duration: 0.35), value: item.compactDaysBackLabel)
            .accessibilityLabel(item.daysBackAccessibilityLabel)
    }

    private var overflowMenu: some View {
        Menu {
            Button("Log", systemImage: "plus.circle", action: logAction)
            Button("History", systemImage: "clock", action: historyAction)
            Button("Edit", systemImage: "pencil", action: editAction)
            Button("Delete", systemImage: "trash", role: .destructive, action: deleteAction)
        } label: {
            Image(systemName: "ellipsis")
                .font(.headline)
                .frame(width: 34, height: 34)
        }
        .buttonStyle(.plain)
        .daysBackGlass(cornerRadius: 12, tint: .clear, interactive: true)
        .accessibilityLabel("More options for \(item.title)")
    }
}

private struct ReminderStatusBadge: View {
    let status: ReminderDueStatus
    let label: String

    private var tint: Color {
        switch status {
        case .overdue:
            return .red
        case .dueToday:
            return .orange
        case .upcoming:
            return .teal
        case .none:
            return .secondary
        }
    }

    private var symbolName: String {
        switch status {
        case .overdue:
            return "exclamationmark.circle.fill"
        case .dueToday:
            return "sun.max.fill"
        case .upcoming:
            return "calendar"
        case .none:
            return "bell"
        }
    }

    var body: some View {
        Label(label, systemImage: symbolName)
            .font(.caption.weight(status.isActionable ? .semibold : .regular))
            .foregroundStyle(tint)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
    }
}

private extension View {
    func activityCardEntrance(hasAppeared: Bool, item: Item) -> some View {
        self
            .opacity(hasAppeared ? 1 : 0)
            .scaleEffect(hasAppeared ? 1 : 0.96)
            .offset(y: hasAppeared ? 0 : 12)
            .blur(radius: hasAppeared ? 0 : 4)
            .animation(.spring(response: 0.42, dampingFraction: 0.82), value: hasAppeared)
            .animation(.snappy(duration: 0.28), value: item.logCount)
            .animation(.snappy(duration: 0.28), value: item.lastCompletedAt)
    }
}
