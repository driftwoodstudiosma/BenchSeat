import SwiftUI

/// The filled main action of a screen: at least 52 pt tall, for gloved hands (Styling Guidelines 2.5).
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Palette.card)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 20)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.8 : 1), in: .capsule)
    }
}

/// A second action beside or under the main one. Never the only main action on a screen.
struct OutlinedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Palette.accent)
            .frame(minHeight: 52)
            .padding(.horizontal, 20)
            .background(Palette.tint.opacity(configuration.isPressed ? 1 : 0), in: .capsule)
            .overlay(Capsule().strokeBorder(Palette.accent, lineWidth: 1))
            .contentShape(.capsule)
    }
}
