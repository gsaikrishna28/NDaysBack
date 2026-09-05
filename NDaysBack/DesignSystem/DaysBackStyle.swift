//
//  DaysBackStyle.swift
//  NDaysBack
//
//  Created by Codex on 5/25/26.
//

import SwiftUI

struct DaysBackBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isBreathing = false

    var body: some View {
        LinearGradient(
            colors: isBreathing ? alternateColors : baseColors,
            startPoint: isBreathing ? .topTrailing : .topLeading,
            endPoint: isBreathing ? .bottomLeading : .bottomTrailing
        )
        .ignoresSafeArea()
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 8).repeatForever(autoreverses: true),
            value: isBreathing
        )
        .onAppear {
            isBreathing = !reduceMotion
        }
        .onChange(of: reduceMotion) { _, shouldReduceMotion in
            isBreathing = !shouldReduceMotion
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
    func daysBackSurface(cornerRadius: CGFloat, tint: Color? = nil) -> some View {
        modifier(DaysBackSurfaceModifier(cornerRadius: cornerRadius, tint: tint))
    }

    @ViewBuilder
    func daysBackPrimaryActionStyle() -> some View {
#if os(visionOS)
        buttonStyle(.borderedProminent)
#else
        buttonStyle(.glassProminent)
#endif
    }

    @ViewBuilder
    func daysBackSecondaryActionStyle() -> some View {
#if os(visionOS)
        buttonStyle(.bordered)
#else
        buttonStyle(.glass)
#endif
    }

    @ViewBuilder
    func daysBackFloatingSurface(cornerRadius: CGFloat) -> some View {
#if os(visionOS)
        background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
#else
        glassEffect(.regular.interactive(), in: .rect(cornerRadius: cornerRadius))
#endif
    }
}

private struct DaysBackSurfaceModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let cornerRadius: CGFloat
    let tint: Color?

    func body(content: Content) -> some View {
#if os(iOS)
        if let tint {
            content
                .glassEffect(
                    .regular.tint(tint),
                    in: .rect(cornerRadius: cornerRadius)
                )
        } else {
            content
                .glassEffect(
                    .regular,
                    in: .rect(cornerRadius: cornerRadius)
                )
        }
#else
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.regularMaterial)
                    .overlay {
                        if let tint {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .fill(tint)
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.5)
                    }
                    .shadow(
                        color: .black.opacity(colorScheme == .dark ? 0.18 : 0.06),
                        radius: 8,
                        y: 3
                    )
            }
#endif
    }
}
