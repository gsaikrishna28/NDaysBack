//
//  ActivityCard.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import Foundation
import SwiftUI
import SwiftData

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
    let memoryAction: (ActivityLog) -> Void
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
        VStack(alignment: .leading, spacing: 10) {
            compactHeader

            if let challengeProgress = item.challengeProgress {
                ChallengeProgressSummary(progress: challengeProgress, tint: item.tint, style: .compact)
            }

            compactFooter
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .activityCardSurface(cornerRadius: 18)
        .activityCardEntrance(hasAppeared: hasAppeared, item: item)
        .onAppear {
            hasAppeared = true
        }
        .accessibilityElement(children: .contain)
    }

    private var compactHeader: some View {
        HStack(alignment: .center, spacing: 8) {
            Button(action: historyAction) {
                HStack(alignment: .center, spacing: 12) {
                    icon

                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.cardTitle)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(usesAccessibilityLayout ? 2 : 1)
                            .fixedSize(horizontal: false, vertical: usesAccessibilityLayout)

                        compactHeaderDetails
                            .font(.caption)
                            .monospacedDigit()
                            .lineLimit(usesAccessibilityLayout ? 3 : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(compactHeaderAccessibilityLabel)

            overflowMenu
        }
    }

    private var compactHeaderSubtitle: String {
        if item.challengeProgress != nil {
            return item.compactMetadata
        }

        guard item.logCount > 0 else { return "No memories yet" }
        return "\(item.compactDaysBackLabel) • \(item.compactHistorySummary)"
    }

    private var compactHeaderDetails: Text {
        let summary = Text(compactHeaderSubtitle)
            .foregroundColor(.secondary)

        guard let reminderStatusLabel = item.reminderStatusLabel else {
            return summary
        }

        return summary
            + Text(" • ")
                .foregroundColor(.secondary.opacity(0.65))
            + Text(Image(systemName: compactReminderSymbolName))
                .foregroundColor(compactReminderTint)
            + Text(" \(reminderStatusLabel)")
                .foregroundColor(compactReminderTint)
    }

    private var compactHeaderAccessibilityLabel: String {
        let summary = "\(item.cardTitle), \(item.timelineSentence), \(item.historySummary)"
        guard let reminderStatusAccessibilityLabel = item.reminderStatusAccessibilityLabel else {
            return summary
        }

        return "\(summary), \(reminderStatusAccessibilityLabel)"
    }

    private var compactReminderTint: Color {
        switch item.reminderDueStatus {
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

    private var compactReminderSymbolName: String {
        switch item.reminderDueStatus {
        case .overdue:
            return "exclamationmark.circle.fill"
        case .dueToday:
            return "sun.max.fill"
        case .upcoming:
            return "clock"
        case .none:
            return "bell"
        }
    }

    private var memoryTrailEntries: [MemoryTrailEntry] {
        let newestLogID = item.sortedLogs.first?.id

        return item.sortedLogs.compactMap { log in
            let storedNote = log.note.trimmingCharacters(in: .whitespacesAndNewlines)
            let note = storedNote.isEmpty && log.id == newestLogID
                ? item.latestNote
                : storedNote

            guard !note.isEmpty else { return nil }
            return MemoryTrailEntry(log: log, title: note)
        }
    }

    @ViewBuilder
    private var compactFooter: some View {
        if usesAccessibilityLayout {
            VStack(alignment: .leading, spacing: 10) {
                if !memoryTrailEntries.isEmpty {
                    memoryTrail
                }

                compactLogButton(expands: true)
            }
        } else {
            HStack(alignment: .center, spacing: 10) {
                if !memoryTrailEntries.isEmpty {
                    memoryTrail
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Spacer(minLength: 0)
                }

                compactLogButton(expands: false)
            }
        }
    }

    private var memoryTrail: some View {
        MemoryTrail(
            entries: memoryTrailEntries,
            tint: item.tint,
            selectAction: memoryAction
        )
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

    @ViewBuilder
    private var reminderStatusBadge: some View {
        if let reminderStatusLabel = item.reminderStatusLabel,
           let reminderStatusAccessibilityLabel = item.reminderStatusAccessibilityLabel {
            ReminderStatusBadge(
                status: item.reminderDueStatus,
                label: reminderStatusLabel,
                accessibilityLabel: reminderStatusAccessibilityLabel
            )
        }
    }

    private var expandedCardContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                icon

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.cardTitle)
                        .font(.title3.weight(.semibold))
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

            if item.challengeProgress != nil || !item.latestNote.isEmpty || item.reminderStatusLabel != nil {
                Button(action: historyAction) {
                    VStack(alignment: .leading, spacing: 8) {
                        if !item.challengeEnabled, item.reminderStatusLabel != nil {
                            HStack {
                                Spacer(minLength: 0)
                                reminderStatusBadge
                            }
                        }

                        if let challengeProgress = item.challengeProgress {
                            HStack(alignment: .top, spacing: 10) {
                                ChallengeProgressSummary(progress: challengeProgress, tint: item.tint, style: .expanded)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                reminderStatusBadge
                            }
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
            }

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
        .frame(maxWidth: .infinity, alignment: .leading)
        .activityCardSurface(cornerRadius: 22)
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
            .background(item.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private var ageBadge: some View {
        Text(item.compactDaysBackLabel)
            .font(.system(.caption, design: .rounded, weight: .semibold))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: true)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.055), in: Capsule())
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
                .frame(width: 44, height: 28)
                .background(Color.primary.opacity(0.055), in: Capsule())
                .frame(width: 44, height: 44)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("More options for \(item.title)")
    }

    private var usesAccessibilityLayout: Bool {
        dynamicTypeSize.isAccessibilitySize
    }
}

private struct MemoryTrailEntry: Identifiable {
    let log: ActivityLog
    let title: String

    var id: ActivityLog.ID { log.id }
}

private struct MemoryTrail: View {
    let entries: [MemoryTrailEntry]
    let tint: Color
    let selectAction: (ActivityLog) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(
                alignment: .center,
                spacing: -MemoryRibbonSegmentShape.jointDepth
            ) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    trailStop(entry, index: index)
                        .zIndex(Double(entries.count - index))
                }
            }
            .frame(height: 44, alignment: .center)
            .scrollTargetLayout()
            .compositingGroup()
            .shadow(color: tint.opacity(0.08), radius: 3, y: 1)
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 2, for: .scrollContent)
        .frame(height: 44)
    }

    private func trailStop(_ entry: MemoryTrailEntry, index: Int) -> some View {
        let isLatest = index == 0
        let position = MemoryRibbonSegmentPosition(
            index: index,
            count: entries.count
        )
        let shape = MemoryRibbonSegmentShape(
            position: position,
            segmentIndex: index
        )

        return Button {
            selectAction(entry.log)
        } label: {
            Text(entry.title)
                .font(.subheadline.weight(isLatest ? .semibold : .medium))
                .foregroundStyle(isLatest ? Color.primary : Color.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: 150, alignment: .leading)
                .padding(.leading, position.hasLeadingNotch ? 17 : 12)
                .padding(.trailing, 19)
                .offset(y: MemoryRibbonSegmentShape.labelOffset(forSegmentAt: index))
                .frame(height: MemoryRibbonSegmentShape.ribbonHeight)
                .background {
                    shape
                        .fill(
                            LinearGradient(
                                colors: [
                                    tint.opacity(isLatest ? 0.24 : 0.13),
                                    tint.opacity(isLatest ? 0.13 : 0.06)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay {
                            shape.stroke(
                                tint.opacity(isLatest ? 0.42 : 0.24),
                                lineWidth: 0.75
                            )
                        }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "\(entry.title), \(entry.log.completedAt.formatted(date: .abbreviated, time: .omitted))"
        )
        .accessibilityValue(isLatest ? "Latest memory" : "Memory \(index + 1) of \(entries.count)")
        .accessibilityHint("Opens this memory in history")
    }
}

private enum MemoryRibbonSegmentPosition: Equatable {
    case only
    case leading
    case middle
    case trailing

    init(index: Int, count: Int) {
        if count == 1 {
            self = .only
        } else if index == 0 {
            self = .leading
        } else if index == count - 1 {
            self = .trailing
        } else {
            self = .middle
        }
    }

    var hasLeadingNotch: Bool {
        self == .middle || self == .trailing
    }
}

private struct MemoryRibbonSegmentShape: Shape {
    static let jointDepth: CGFloat = 8
    static let ribbonHeight: CGFloat = 44

    private static let bandHalfHeight: CGFloat = 15
    private static let waveAmplitude: CGFloat = 3

    let position: MemoryRibbonSegmentPosition
    let segmentIndex: Int

    static func labelOffset(forSegmentAt index: Int) -> CGFloat {
        curveOffset(forSegmentAt: index) * 0.8
    }

    func path(in rect: CGRect) -> Path {
        let depth = Self.jointDepth
        let cornerRadius: CGFloat = 8
        let hasRoundedLeadingEdge = position == .only || position == .leading
        let hasPointedTrailingEdge = position == .leading || position == .middle
        let startX = rect.minX + (hasRoundedLeadingEdge ? cornerRadius : 0)
        let endX = rect.maxX - (hasPointedTrailingEdge ? depth : 0)
        let horizontalSpan = endX - startX
        let quarterX = startX + horizontalSpan / 4
        let middleX = startX + horizontalSpan / 2
        let threeQuarterX = startX + horizontalSpan * 3 / 4
        let startCenterY = rect.midY
        let middleCenterY = rect.midY + Self.curveOffset(forSegmentAt: segmentIndex)
        let endCenterY = rect.midY
        let topStartY = startCenterY - Self.bandHalfHeight
        let topMiddleY = middleCenterY - Self.bandHalfHeight
        let topEndY = endCenterY - Self.bandHalfHeight
        let bottomStartY = startCenterY + Self.bandHalfHeight
        let bottomMiddleY = middleCenterY + Self.bandHalfHeight
        let bottomEndY = endCenterY + Self.bandHalfHeight

        var path = Path()
        path.move(to: CGPoint(x: startX, y: topStartY))
        path.addCurve(
            to: CGPoint(x: middleX, y: topMiddleY),
            control1: CGPoint(x: quarterX, y: topStartY),
            control2: CGPoint(x: quarterX, y: topMiddleY)
        )
        path.addCurve(
            to: CGPoint(x: endX, y: topEndY),
            control1: CGPoint(x: threeQuarterX, y: topMiddleY),
            control2: CGPoint(x: threeQuarterX, y: topEndY)
        )

        if hasPointedTrailingEdge {
            path.addLine(to: CGPoint(x: rect.maxX, y: endCenterY))
            path.addLine(to: CGPoint(x: endX, y: bottomEndY))
        } else {
            path.addLine(to: CGPoint(x: rect.maxX - depth, y: endCenterY))
            path.addLine(to: CGPoint(x: rect.maxX, y: bottomEndY))
        }

        path.addCurve(
            to: CGPoint(x: middleX, y: bottomMiddleY),
            control1: CGPoint(x: threeQuarterX, y: bottomEndY),
            control2: CGPoint(x: threeQuarterX, y: bottomMiddleY)
        )
        path.addCurve(
            to: CGPoint(x: startX, y: bottomStartY),
            control1: CGPoint(x: quarterX, y: bottomMiddleY),
            control2: CGPoint(x: quarterX, y: bottomStartY)
        )

        if hasRoundedLeadingEdge {
            path.addQuadCurve(
                to: CGPoint(x: rect.minX, y: bottomStartY - cornerRadius),
                control: CGPoint(x: rect.minX, y: bottomStartY)
            )
            path.addLine(to: CGPoint(x: rect.minX, y: topStartY + cornerRadius))
            path.addQuadCurve(
                to: CGPoint(x: startX, y: topStartY),
                control: CGPoint(x: rect.minX, y: topStartY)
            )
        } else {
            path.addLine(to: CGPoint(x: rect.minX + depth, y: startCenterY))
        }

        path.closeSubpath()
        return path
    }

    private static func curveOffset(forSegmentAt index: Int) -> CGFloat {
        index.isMultiple(of: 2) ? waveAmplitude : -waveAmplitude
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
    let accessibilityLabel: String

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
            return "clock"
        case .none:
            return "bell"
        }
    }

    var body: some View {
        Label(label, systemImage: symbolName)
            .font(.subheadline.weight(status.isActionable ? .semibold : .regular))
            .foregroundStyle(tint)
            .monospacedDigit()
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
            .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.85)
            .fixedSize(horizontal: false, vertical: dynamicTypeSize.isAccessibilitySize)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
    }
}

private struct ActivityCardSurfaceModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .background {
                shape
                    .fill(.regularMaterial)
                    .overlay {
                        shape.fill(
                            Color.primary.opacity(colorScheme == .dark ? 0.065 : 0.035)
                        )
                    }
                    .shadow(
                        color: .black.opacity(colorScheme == .dark ? 0.24 : 0.09),
                        radius: 10,
                        y: 4
                    )
            }
            .overlay {
                shape.strokeBorder(
                    Color.primary.opacity(colorScheme == .dark ? 0.16 : 0.12),
                    lineWidth: 1
                )
            }
    }
}

private extension View {
    func activityCardSurface(cornerRadius: CGFloat) -> some View {
        modifier(ActivityCardSurfaceModifier(cornerRadius: cornerRadius))
    }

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
