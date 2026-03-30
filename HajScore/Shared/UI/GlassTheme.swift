//
//  GlassTheme.swift
//  HajScore
//

import SwiftUI

enum GlassTheme {
    static let accentPurple = Color(red: 0.66, green: 0.33, blue: 0.97)
    static let accentMagenta = Color(red: 0.93, green: 0.28, blue: 0.60)
    static let accentCyan = Color(red: 0.35, green: 0.78, blue: 0.98)
    static let secondaryLabel = Color.white.opacity(0.55)
}

struct HajScoreGlassBackground: View {
    var body: some View {
        GeometryReader { geo in
            let s = max(geo.size.width, geo.size.height)
            ZStack {
                Color(red: 0.04, green: 0.05, blue: 0.11)
                RadialGradient(
                    colors: [Color.purple.opacity(0.42), .clear],
                    center: .topLeading,
                    startRadius: s * 0.05,
                    endRadius: s * 0.55
                )
                RadialGradient(
                    colors: [GlassTheme.accentMagenta.opacity(0.32), .clear],
                    center: .bottomTrailing,
                    startRadius: s * 0.06,
                    endRadius: s * 0.58
                )
                RadialGradient(
                    colors: [Color.blue.opacity(0.22), .clear],
                    center: .topTrailing,
                    startRadius: s * 0.03,
                    endRadius: s * 0.46
                )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }
}

private struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 28
    var innerPadding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(innerPadding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.38), .white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.28), radius: 22, y: 12)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 28, innerPadding: CGFloat = 20) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, innerPadding: innerPadding))
    }
}

struct GlassPrimaryButtonStyle: ButtonStyle {
    var verticalPadding: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, verticalPadding)
            .background(
                LinearGradient(
                    colors: [GlassTheme.accentPurple, GlassTheme.accentMagenta],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .opacity(configuration.isPressed ? 0.88 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: GlassTheme.accentPurple.opacity(0.38), radius: 14, y: 7)
    }
}
