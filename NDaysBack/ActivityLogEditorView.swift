//
//  ActivityLogEditorView.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct ActivityLogEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let item: Item
    let onSave: (String) -> Void

    @State private var note = ""

    var body: some View {
        NavigationStack {
            ZStack {
                DaysBackBackground()

                VStack(alignment: .leading, spacing: 12) {
                    EditorPanel(title: "Today", symbolName: item.symbolName) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(item.title)
                                .font(.title3.weight(.bold))

                            Text("Add a note if this memory needs one.")
                                .font(.callout)
                                .foregroundStyle(.secondary)

                            EditorTextField(
                                title: "Note",
                                placeholder: "Optional note",
                                text: $note,
                                axis: .vertical
                            )
                        }
                    }

                    Spacer(minLength: 0)
                }
                .padding(16)
            }
            .navigationTitle("Log Today")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                    .keyboardShortcut(.cancelAction)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        onSave(note)
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .accessibilityLabel("Done")
                    .keyboardShortcut(.defaultAction)
                    .daysBackProminentButton()
                }
            }
        }
    }
}
