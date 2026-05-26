//
//  ActivityEditorComponents.swift
//  NDaysBack
//
//  Created by Codex on 5/26/26.
//

import SwiftUI

struct EditorPanel<Content: View>: View {
    let title: String
    let symbolName: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbolName)
                .font(.headline)

            content
        }
        .padding(12)
        .daysBackGlass(cornerRadius: 20, tint: .white.opacity(0.12))
    }
}

struct SaveFlowStatusView: View {
    let state: ActivityEditorView.SaveFlowState

    var body: some View {
        Label {
            Text(state.message)
                .font(.callout.weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        } icon: {
            Image(systemName: state.symbolName)
                .symbolEffect(.pulse, options: .repeating, value: state)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .daysBackGlass(cornerRadius: 18, tint: .white.opacity(0.22))
        .accessibilityElement(children: .combine)
    }
}

struct EditorTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            TextField(placeholder, text: $text, axis: axis)
                .textFieldStyle(.plain)
                .lineLimit(axis == .vertical ? 1...2 : 1...1)
                .frame(height: axis == .vertical ? 38 : 32, alignment: .topLeading)
                .padding(.horizontal, 12)
                .padding(.vertical, axis == .vertical ? 6 : 5)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.white.opacity(0.18), lineWidth: 1)
                }
        }
    }
}

