//
//  ICloudSyncStatus.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import CloudKit
import Foundation
import Observation

@MainActor
@Observable
final class ICloudSyncStatus {
    nonisolated static let containerIdentifier = "iCloud.com.sai.gunda.NDaysBack"

    enum State: Equatable {
        case checking
        case available
        case noAccount
        case restricted
        case temporarilyUnavailable
        case couldNotDetermine
        case error(String)
    }

    var state: State = .checking
    var lastCheckedAt: Date?

    private let container: CKContainer

    init(container: CKContainer = CKContainer(identifier: ICloudSyncStatus.containerIdentifier)) {
        self.container = container
    }

    func refresh() async {
        state = .checking

        do {
            state = try await State(accountStatus: container.accountStatus())
        } catch {
            state = .error(error.localizedDescription)
        }

        lastCheckedAt = .now
    }
}

private extension ICloudSyncStatus.State {
    init(accountStatus: CKAccountStatus) {
        switch accountStatus {
        case .available:
            self = .available
        case .noAccount:
            self = .noAccount
        case .restricted:
            self = .restricted
        case .temporarilyUnavailable:
            self = .temporarilyUnavailable
        case .couldNotDetermine:
            self = .couldNotDetermine
        @unknown default:
            self = .couldNotDetermine
        }
    }
}
