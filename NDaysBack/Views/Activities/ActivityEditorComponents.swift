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
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: symbolName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 34, height: 34)
                    .background(
                        Color.accentColor.opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                    )

                Text(title)
                    .font(.title3.weight(.bold))
            }

            content
        }
        .padding(16)
        .daysBackSurface(cornerRadius: 24)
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
        .daysBackSurface(cornerRadius: 18)
        .accessibilityElement(children: .combine)
    }
}

struct EditorTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var axis: Axis = .horizontal
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isFocused ? Color.accentColor : .secondary)

            TextField(placeholder, text: $text, axis: axis)
                .textFieldStyle(.plain)
                .font(.body)
                .lineLimit(axis == .vertical ? 1...3 : 1...1)
                .focused($isFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, axis == .vertical ? 12 : 14)
                .frame(minHeight: axis == .vertical ? 70 : 52, alignment: .topLeading)
                .background(
                    isFocused ? Color.accentColor.opacity(0.08) : Color.primary.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            isFocused ? Color.accentColor.opacity(0.55) : Color.primary.opacity(0.08),
                            lineWidth: isFocused ? 1.5 : 1
                        )
                }
        }
        .animation(.easeOut(duration: 0.18), value: isFocused)
    }
}

struct EditorOptionIcon: View {
    let symbolName: String
    let tint: Color

    var body: some View {
        Image(systemName: symbolName)
            .font(.callout.weight(.semibold))
            .foregroundStyle(tint)
            .frame(width: 36, height: 36)
            .background(
                tint.opacity(0.14),
                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
            )
            .accessibilityHidden(true)
    }
}
