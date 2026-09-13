//
//  ActiveSheet.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import Foundation
import SwiftData

enum ActiveSheet: Identifiable {
    case add
    case edit(Item)
    case history(Item, focusedLogID: ActivityLog.ID?)
    case log(Item)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let item):
            return "edit-\(item.persistentModelID)"
        case .history(let item, let focusedLogID):
            if let focusedLogID {
                return "history-\(item.persistentModelID)-\(focusedLogID)"
            }

            return "history-\(item.persistentModelID)"
        case .log(let item):
            return "log-\(item.persistentModelID)"
        }
    }
}
