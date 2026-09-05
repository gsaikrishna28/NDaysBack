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
            Image(systemName: "sparkles")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.teal)
                .frame(width: 68, height: 68)
                .background(.teal.opacity(0.14), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("Start tracking something")
                    .font(.title2.weight(.bold))

                Text("Remember when something last happened, or set up a challenge and check in as you make progress.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: addAction) {
                Label("Add activity or challenge", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .daysBackPrimaryActionStyle()
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .daysBackSurface(cornerRadius: 28)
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
                .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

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
        .daysBackSurface(cornerRadius: 28)
    }
}
