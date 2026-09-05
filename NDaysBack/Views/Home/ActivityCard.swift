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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let item: Item
    let layout: ActivityCardLayout
    let editAction: () -> Void
    let historyAction: () -> Void
    let logAction: () -> Void
    let deleteAction: () -> Void

    @State private var hasAppeared = false

    var body: some View {
        cardContent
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
        VStack(alignment: .leading, spacing: 14) {
            compactHeader

            Button(action: historyAction) {
                compactPrimarySummary
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.timelineSentence)

            compactFooter
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .daysBackSurface(cornerRadius: 24)
        .activityCardEntrance(hasAppeared: hasAppeared, item: item)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var compactHeader: some View {
        if usesAccessibilityLayout {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    compactTitleButton(showsAgeBadge: false)
                    overflowMenu
                }

                ageBadge
            }
        } else {
            HStack(alignment: .center, spacing: 8) {
                compactTitleButton(showsAgeBadge: true)
                overflowMenu
            }
        }
    }

    private func compactTitleButton(showsAgeBadge: Bool) -> some View {
        Button(action: historyAction) {
            HStack(alignment: .center, spacing: 12) {
                icon

                Text(item.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(usesAccessibilityLayout ? 2 : 1)
                    .minimumScaleFactor(usesAccessibilityLayout ? 1 : 0.85)
                    .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)

                Spacer(minLength: 0)

                if showsAgeBadge {
                    ageBadge
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityLabel(item.timelineSentence)
    }

    @ViewBuilder
    private var compactFooter: some View {
        if usesAccessibilityLayout {
            VStack(alignment: .leading, spacing: 12) {
                if !item.latestNote.isEmpty {
                    compactNote
                }

                compactLogButton(expands: true)
            }
        } else {
            HStack(alignment: .center, spacing: 12) {
                if !item.latestNote.isEmpty {
                    compactNote
                }

                Spacer(minLength: 0)
                compactLogButton(expands: false)
            }
        }
    }

    private func compactLogButton(expands: Bool) -> some View {
        Button(action: logAction) {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .symbolEffect(.bounce, value: item.logCount)

                Text(item.challengeEnabled ? "Check In" : "Log")
                    .lineLimit(1)
            }
            .font(.callout.weight(.semibold))
            .frame(maxWidth: expands ? .infinity : nil)
            .fixedSize(horizontal: !expands, vertical: true)
        }
        .daysBackSecondaryActionStyle()
        .buttonBorderShape(.capsule)
        .fixedSize(horizontal: !expands, vertical: true)
        .layoutPriority(1)
        .accessibilityLabel("Log \(item.title)")
    }

    private var compactPrimarySummary: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !item.challengeEnabled {
                Text(item.activitySummary)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(usesAccessibilityLayout ? 3 : 2)
                    .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)
                    .contentTransition(.numericText())
            }

            if let challengeProgress = item.challengeProgress {
                Text("\(challengeProgress.targetDays)-day challenge")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(usesAccessibilityLayout ? 2 : 1)
                    .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)
            } else {
                Text(item.compactMetadata)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(usesAccessibilityLayout ? 3 : 1)
                    .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)
            }

            if let reminderStatusLabel = item.reminderStatusLabel {
                ReminderStatusBadge(
                    status: item.reminderDueStatus,
                    label: reminderStatusLabel
                )
            }

            if let challengeProgress = item.challengeProgress {
                ChallengeProgressSummary(progress: challengeProgress, tint: item.tint, style: .compact)
            }
        }
    }

    private var compactNote: some View {
        Label {
            Text(item.latestNote)
                .font(.callout.weight(.medium))
                .foregroundStyle(Color.primary.opacity(0.82))
                .lineLimit(usesAccessibilityLayout ? 3 : 1)
                .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)
        } icon: {
            Image(systemName: "note.text")
                .font(.callout.weight(.semibold))
                .foregroundStyle(item.tint)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.primary.opacity(0.05),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Note: \(item.latestNote)")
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
                    if !item.challengeEnabled {
                        Text(item.activitySummary)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .contentTransition(.numericText())
                    }

                    if let reminderStatusLabel = item.reminderStatusLabel {
                        ReminderStatusBadge(
                            status: item.reminderDueStatus,
                            label: reminderStatusLabel
                        )
                    }

                    if let challengeProgress = item.challengeProgress {
                        ChallengeProgressSummary(progress: challengeProgress, tint: item.tint, style: .expanded)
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
                .daysBackSecondaryActionStyle()

                Button(action: logAction) {
                    Label("Log", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                        .symbolEffect(.bounce, value: item.logCount)
                }
                .daysBackPrimaryActionStyle()
            }
            .font(.callout.weight(.semibold))
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .leading)
        .daysBackSurface(cornerRadius: 26)
        .activityCardEntrance(hasAppeared: hasAppeared, item: item)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var icon: some View {
        Image(systemName: item.symbolName)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(item.tint)
            .frame(width: 44, height: 44)
            .background(item.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
    }

    private var ageBadge: some View {
        Text(item.compactDaysBackLabel)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(item.tint)
            .monospacedDigit()
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: true)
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
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 44, height: 44)
                .background(Color.primary.opacity(0.05), in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("More options for \(item.title)")
    }

    private var usesAccessibilityLayout: Bool {
        dynamicTypeSize.isAccessibilitySize
    }
}

private struct ChallengeProgressSummary: View {
    enum Style {
        case compact
        case expanded
    }

    let progress: ChallengeProgress
    let tint: Color
    var style: Style = .expanded

    var body: some View {
        VStack(alignment: .leading, spacing: style == .compact ? 4 : 5) {
            if style == .expanded {
                HStack(spacing: 7) {
                    Label(progress.countLabel, systemImage: progress.isComplete ? "checkmark.seal.fill" : "flag.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(tint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text(progress.statusLabel)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Spacer(minLength: 0)
                }
            } else {
                Text(progress.statusLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                    .lineLimit(1)
            }

            ProgressView(value: progress.fraction)
                .tint(tint)
                .controlSize(.mini)

            Text(progress.scheduleSummary)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(progress.accessibilityLabel)
    }
}

private struct ReminderStatusBadge: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
            .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.85)
            .fixedSize(horizontal: false, vertical: dynamicTypeSize.isAccessibilitySize)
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
