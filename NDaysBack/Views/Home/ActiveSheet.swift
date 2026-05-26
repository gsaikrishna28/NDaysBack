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
