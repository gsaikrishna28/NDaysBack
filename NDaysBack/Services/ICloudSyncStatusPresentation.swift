//
//  ICloudSyncStatusPresentation.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

extension ICloudSyncStatus.State {
    var subtitleSymbolName: String {
        switch self {
        case .available:
            return "icloud.fill"
        case .checking:
            return "icloud.and.arrow.up"
        case .noAccount, .temporarilyUnavailable:
            return "icloud.slash"
        case .restricted:
            return "lock.icloud.fill"
        case .couldNotDetermine:
            return "questionmark.icloud"
        case .error:
            return "exclamationmark.icloud"
        }
    }

    var subtitleTint: Color {
        switch self {
        case .available:
            return .secondary
        case .checking, .couldNotDetermine:
            return .teal
        case .noAccount, .restricted, .temporarilyUnavailable, .error:
            return .orange
        }
    }

    func subtitle(lastCheckedAt: Date?) -> String {
        switch self {
        case .checking:
            return "Checking iCloud"
        case .available:
            return readyLabel(lastCheckedAt: lastCheckedAt)
        case .noAccount:
            return "Sign in to iCloud"
        case .restricted:
            return "iCloud paused"
        case .temporarilyUnavailable:
            return "Waiting for iCloud"
        case .couldNotDetermine:
            return "Checking iCloud"
        case .error:
            return "Sync needs attention"
        }
    }

    func accessibilitySubtitle(lastCheckedAt: Date?) -> String {
        switch self {
        case .error(let message) where !message.isEmpty:
            return "Sync needs attention. \(message)"
        default:
            return subtitle(lastCheckedAt: lastCheckedAt)
        }
    }

    private func readyLabel(lastCheckedAt: Date?) -> String {
        guard let lastCheckedAt else { return "iCloud ready" }

        let elapsedSeconds = max(0, Date.now.timeIntervalSince(lastCheckedAt))
        switch elapsedSeconds {
        case 0..<60:
            return "iCloud ready"
        case 60..<3_600:
            return "iCloud checked \(Int(elapsedSeconds / 60))m ago"
        default:
            return "iCloud checked \(lastCheckedAt.formatted(date: .omitted, time: .shortened))"
        }
    }
}
