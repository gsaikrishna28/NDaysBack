//
//  SinceyTitleStatus.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

struct SinceyTitleStatus: View {
    let state: ICloudSyncStatus.State
    let lastCheckedAt: Date?

    var body: some View {
        VStack(spacing: 1) {
            Text("Sincey")
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            HStack(spacing: 4) {
                if state == .checking {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(state.subtitleTint)
                } else {
                    Image(systemName: state.subtitleSymbolName)
                        .font(.caption2.weight(.semibold))
                        .symbolEffect(.pulse, value: state == .available)
                }

                Text(state.subtitle(lastCheckedAt: lastCheckedAt))
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(state.subtitleTint)
            .contentTransition(.opacity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sincey, \(state.accessibilitySubtitle(lastCheckedAt: lastCheckedAt))")
        .animation(.snappy(duration: 0.24), value: state)
        .animation(.snappy(duration: 0.24), value: lastCheckedAt)
    }
}

