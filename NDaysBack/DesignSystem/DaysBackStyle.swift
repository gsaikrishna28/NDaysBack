//
//  DaysBackStyle.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct DaysBackBackground: View {
    @Environment(\.colorScheme) private var colorScheme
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
        if colorScheme == .dark {
            return [
                Color(red: 0.03, green: 0.06, blue: 0.08),
                Color(red: 0.04, green: 0.11, blue: 0.10),
                Color(red: 0.12, green: 0.09, blue: 0.14)
            ]
        }

        return [
            Color(red: 0.96, green: 0.98, blue: 1.0),
            Color(red: 0.93, green: 0.96, blue: 0.91),
            Color(red: 1.0, green: 0.95, blue: 0.9)
        ]
    }

    private var alternateColors: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 0.05, green: 0.08, blue: 0.12),
                Color(red: 0.03, green: 0.13, blue: 0.13),
                Color(red: 0.14, green: 0.10, blue: 0.07)
            ]
        }

        return [
            Color(red: 0.95, green: 0.99, blue: 0.98),
            Color(red: 0.96, green: 0.96, blue: 1.0),
            Color(red: 1.0, green: 0.96, blue: 0.88)
        ]
    }
}

extension View {
    func daysBackGlass(cornerRadius: CGFloat, tint: Color, interactive: Bool = false) -> some View {
        modifier(DaysBackGlassModifier(cornerRadius: cornerRadius, tint: tint, interactive: interactive))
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

private struct DaysBackGlassModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let cornerRadius: CGFloat
    let tint: Color
    let interactive: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            if interactive {
                content.glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: cornerRadius))
            } else {
                content.glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
            }
        } else {
            content
                .background(material, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(borderColor, lineWidth: 1)
                }
        }
    }

    private var material: Material {
        colorScheme == .dark ? .thinMaterial : .ultraThinMaterial
    }

    private var borderColor: Color {
        colorScheme == .dark ? .white.opacity(0.14) : .white.opacity(0.22)
    }
}
