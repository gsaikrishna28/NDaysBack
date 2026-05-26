//
//  DaysBackStyle.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct DaysBackBackground: View {
    @State private var isBreathing = false

    var body: some View {
        LinearGradient(
            colors: isBreathing ? alternateColors : baseColors,
            startPoint: isBreathing ? .topTrailing : .topLeading,
            endPoint: isBreathing ? .bottomLeading : .bottomTrailing
        )
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: isBreathing)
        .onAppear {
            isBreathing = true
        }
    }

    private var baseColors: [Color] {
        [
            Color(red: 0.96, green: 0.98, blue: 1.0),
            Color(red: 0.93, green: 0.96, blue: 0.91),
            Color(red: 1.0, green: 0.95, blue: 0.9)
        ]
    }

    private var alternateColors: [Color] {
        [
            Color(red: 0.95, green: 0.99, blue: 0.98),
            Color(red: 0.96, green: 0.96, blue: 1.0),
            Color(red: 1.0, green: 0.96, blue: 0.88)
        ]
    }
}

extension View {
    @ViewBuilder
    func daysBackGlass(cornerRadius: CGFloat, tint: Color, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            if interactive {
                self.glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: cornerRadius))
            } else {
                self.glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
            }
        } else {
            self
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(.white.opacity(0.22), lineWidth: 1)
                }
        }
    }

    @ViewBuilder
    func daysBackProminentButton() -> some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            self.buttonStyle(.glassProminent)
        } else {
            self.buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    func daysBackCircularButton() -> some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.bordered)
        }
    }
}
