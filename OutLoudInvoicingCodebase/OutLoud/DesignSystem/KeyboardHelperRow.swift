import SwiftUI

/// The helpers on a bar over the keyboard: quick amounts, Next and email domains (Styling
/// Guidelines, Keyboard bar). Neutral capsules, so the one filled action on the bar stays the only
/// blue shape; plain words didn't read as buttons.
struct KeyboardHelperStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .frame(minWidth: 44, minHeight: 44)
            .background(configuration.isPressed ? Palette.background : Palette.card, in: .capsule)
            .overlay { Capsule().strokeBorder(Palette.separator, lineWidth: 0.5) }
            .contentShape(.capsule)
    }
}

/// One helper: the field changes at once, with a light tap felt and nothing animated.
struct KeyboardHelper: View {
    let title: String
    var systemImage: String?
    let spoken: String
    var hint: String?
    let identifier: String
    let action: () -> Void
    @State private var taps = 0

    var body: some View {
        Button {
            taps += 1
            action()
        } label: {
            HStack(spacing: 4) {
                if let systemImage { Image(systemName: systemImage).accessibilityHidden(true) }
                Text(verbatim: title)
            }
        }
        .buttonStyle(KeyboardHelperStyle())
        .fixedSize()
        .sensoryFeedback(.impact(weight: .light), trigger: taps)
        .accessibilityLabel(spoken)
        .accessibilityHint(hint ?? "")
        .accessibilityIdentifier(identifier)
    }
}

/// Helpers in a fixed order from the leading edge. When they don't fit they scroll sideways, and
/// the cut-off end fades, so it is clear there is more; no scroll bar and no page dots.
struct KeyboardHelperRow<Content: View>: View {
    @ViewBuilder let content: Content
    @State private var moreAfter = false

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) { content }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.x + geometry.containerSize.width < geometry.contentSize.width - 1
        } action: { _, more in
            moreAfter = more
        }
        .mask {
            HStack(spacing: 0) {
                Rectangle()
                if moreAfter {
                    LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .leading, endPoint: .trailing)
                        .frame(width: 32)
                }
            }
        }
    }
}
