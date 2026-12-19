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

/// A bar button's symbol and title. Not a Label: a toolbar draws a Label as its symbol alone,
/// whatever its label style, and these buttons are read by their words.
struct BarLabel: View {
    let title: LocalizedStringKey
    let systemImage: String

    init(_ title: LocalizedStringKey, systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage).accessibilityHidden(true)
            Text(title)
        }
        .fontWeight(.semibold)
        .padding(.horizontal, 6)
    }
}

extension View {
    /// The one tinted action in a system bar: iOS's prominent glass, sized and placed by iOS
    /// (VIS-04, Styling Guidelines section 11).
    func barMainAction() -> some View {
        foregroundStyle(Palette.card)
            .buttonStyle(.glassProminent)
            .tint(Palette.accent)
    }

    /// Any other labelled button in a bar: glass, with the label in the action blue
    /// (Styling Guidelines 5.1).
    func barLabelledAction() -> some View {
        foregroundStyle(Palette.accent)
            .buttonStyle(.glass)
    }

    /// The label of a button in a bar the app pins itself (`safeAreaBar`): the editor's and
    /// Preview's main actions keep the 52 pt height and, when filling, the bar's width, because
    /// iOS's own toolbar items were too small for them (owner, December 18).
    func pinnedBarLabel(fills: Bool = false) -> some View {
        font(.headline)
            .frame(maxWidth: fills ? .infinity : nil, minHeight: 40)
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
