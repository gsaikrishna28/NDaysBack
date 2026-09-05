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

    let accent: Color

    init(accent: Color = .blue) {
        self.accent = accent
    }

    var body: some View {
        GeometryReader { geometry in
            let glowSize = max(geometry.size.width, geometry.size.height)

            ZStack {
                canvasColor

                Ellipse()
                    .fill(accent.opacity(colorScheme == .dark ? 0.22 : 0.14))
                    .frame(width: glowSize * 0.76, height: glowSize * 0.58)
                    .blur(radius: glowSize * 0.11)
                    .position(
                        x: geometry.size.width * 0.06 + (isBreathing ? 10 : -6),
                        y: geometry.size.height * 0.04 + (isBreathing ? 6 : -4)
                    )

                Ellipse()
                    .fill(secondaryGlow.opacity(colorScheme == .dark ? 0.16 : 0.10))
                    .frame(width: glowSize * 0.68, height: glowSize * 0.54)
                    .blur(radius: glowSize * 0.13)
                    .position(
                        x: geometry.size.width * 0.97 + (isBreathing ? -8 : 6),
                        y: geometry.size.height * 0.72 + (isBreathing ? -8 : 7)
                    )

                Ellipse()
                    .fill(warmGlow.opacity(colorScheme == .dark ? 0.10 : 0.08))
                    .frame(width: glowSize * 0.58, height: glowSize * 0.42)
                    .blur(radius: glowSize * 0.14)
                    .position(
                        x: geometry.size.width * 0.08 + (isBreathing ? 6 : -5),
                        y: geometry.size.height * 0.94 + (isBreathing ? -5 : 5)
                    )
            }
        }
        .ignoresSafeArea()
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 10).repeatForever(autoreverses: true),
            value: isBreathing
        )
        .onAppear {
            isBreathing = !reduceMotion
        }
        .onChange(of: reduceMotion) { _, shouldReduceMotion in
            isBreathing = !shouldReduceMotion
        }
    }

    private var canvasColor: Color {
        colorScheme == .dark
            ? Color(red: 0.025, green: 0.03, blue: 0.045)
            : Color(red: 0.965, green: 0.972, blue: 0.98)
    }

    private var secondaryGlow: Color {
        colorScheme == .dark
            ? Color(red: 0.14, green: 0.48, blue: 0.58)
            : Color(red: 0.45, green: 0.76, blue: 0.82)
    }

    private var warmGlow: Color {
        colorScheme == .dark
            ? Color(red: 0.55, green: 0.27, blue: 0.18)
            : Color(red: 0.96, green: 0.72, blue: 0.48)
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
