//
//  HomeEmptyStates.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

struct EmptyActivitiesView: View {
    let addAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "archivebox.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.teal)
                .frame(width: 68, height: 68)
                .daysBackGlass(cornerRadius: 22, tint: .teal.opacity(0.18))

            VStack(alignment: .leading, spacing: 8) {
                Text("Your memory jar is empty")
                    .font(.title2.weight(.bold))

                Text("Drop in one thing you do sometimes. Sincey will remember when it last happened.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: addAction) {
                Label("Start with one", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .daysBackProminentButton()
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackGlass(cornerRadius: 28, tint: .white.opacity(0.12))
    }
}

struct SearchEmptyActivitiesView: View {
    let searchText: String
    let clearAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 64, height: 64)
                .daysBackGlass(cornerRadius: 22, tint: .white.opacity(0.14))

            VStack(alignment: .leading, spacing: 8) {
                Text("No matches")
                    .font(.title2.weight(.bold))

                Text("Nothing matched \"\(searchText)\".")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: clearAction) {
                Label("Clear search", systemImage: "xmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackGlass(cornerRadius: 28, tint: .white.opacity(0.12))
    }
}

