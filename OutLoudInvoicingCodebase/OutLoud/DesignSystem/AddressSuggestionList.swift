import OutLoudServices
import SwiftUI

/// One suggestion under a field on its own rounded shape (EDIT-03, EDIT-05, PROF-02): pale blue
/// for one from the user's own documents, the surface's white with a hairline for one from Apple.
struct SuggestionBubble: ViewModifier {
    /// The page is paper, always drawn light; Company is a grouped form.
    enum Surface {
        case paper
        case form
    }

    let isOwn: Bool
    let surface: Surface

    func body(content: Content) -> some View {
        content
            .background(fill, in: .rect(cornerRadius: 12))
            // The fill sets an own bubble apart; only a white one needs the hairline.
            .overlay {
                if !isOwn {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(rule, lineWidth: surface == .paper ? 1 : 0.5)
                }
            }
            .contentShape(.rect(cornerRadius: 12))
    }

    private var fill: Color {
        if isOwn { return Palette.tint }
        return surface == .paper ? Palette.paper : Palette.card
    }

    private var rule: Color { surface == .paper ? Palette.paperRule : Palette.separator }
}

/// The address choices under an Address field, on the page and on Company (EDIT-05, PROF-02):
/// one bubble each, with no heading. What the list is, Recent or Suggested, is only spoken.
struct AddressSuggestionList: View {
    typealias Surface = SuggestionBubble.Surface

    /// Before typing, from the user's own documents: said by VoiceOver, never shown.
    let isRecent: Bool
    let suggestions: [AddressSuggestion]
    var surface = Surface.form
    let choose: (AddressSuggestion) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(suggestions) { suggestion in
                Button {
                    choose(suggestion)
                } label: {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            street(suggestion).font(.body).foregroundStyle(ink)
                            if !suggestion.subtitle.isEmpty {
                                Text(suggestion.subtitle).font(.subheadline).foregroundStyle(secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if suggestion.isOwn {
                            // Tells the user's own addresses from Apple's; said in words below.
                            Image(systemName: "clock")
                                .font(.subheadline)
                                .foregroundStyle(Palette.accent)
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(minHeight: 44)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .modifier(SuggestionBubble(isOwn: suggestion.isOwn, surface: surface))
                }
                .accessibilityLabel(spoken(suggestion))
                .accessibilityIdentifier("address-suggestion")
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(spokenSummary)
        .accessibilityIdentifier("address-suggestions")
        .onAppear { AccessibilityNotification.Announcement(spokenSummary).post() }
        .onChange(of: isRecent) { AccessibilityNotification.Announcement(spokenSummary).post() }
    }

    /// While typing, the part that matches what was typed is bold and the rest regular. Before
    /// typing there is nothing typed to show, so the whole street is semibold.
    private func street(_ suggestion: AddressSuggestion) -> Text {
        guard !isRecent else { return Text(suggestion.title).fontWeight(.semibold) }
        var text = AttributedString(suggestion.title)
        let units = suggestion.title.utf16
        for range in suggestion.titleHighlights {
            guard range.lowerBound >= 0, range.upperBound <= units.count, !range.isEmpty,
                let from = units.index(units.startIndex, offsetBy: range.lowerBound).samePosition(in: suggestion.title),
                let to = units.index(units.startIndex, offsetBy: range.upperBound).samePosition(in: suggestion.title),
                let lower = AttributedString.Index(from, within: text),
                let upper = AttributedString.Index(to, within: text)
            else { continue }
            text[lower..<upper].inlinePresentationIntent = .stronglyEmphasized
        }
        return Text(text)
    }

    private func spoken(_ suggestion: AddressSuggestion) -> String {
        let address = [suggestion.title, suggestion.subtitle].filter { !$0.isEmpty }.joined(separator: ", ")
        return suggestion.isOwn ? String(localized: "\(address), from your documents") : address
    }

    private var spokenSummary: String {
        let what = isRecent ? String(localized: "Recent addresses") : String(localized: "Suggested addresses")
        return String(localized: "\(what), \(suggestions.count) suggestions")
    }

    private var ink: Color { surface == .paper ? Palette.paperInk : Palette.ink }
    private var secondary: Color { surface == .paper ? Palette.paperSecondary : Palette.secondary }
}

/// Domain buttons over the keyboard while an email field has no @ (EDIT-16): neutral helpers in
/// the same scrolling row as the line sheet's quick amounts, so the bars can't drift apart.
struct EmailDomainBar: View {
    let domains: [String]
    let choose: (String) -> Void

    var body: some View {
        KeyboardHelperRow {
            ForEach(domains, id: \.self) { domain in
                KeyboardHelper(
                    title: "@\(domain)", spoken: String(localized: "Add at \(domain)"), identifier: "domain-\(domain)"
                ) { choose(domain) }
            }
        }
        .accessibilityIdentifier("email-domains")
    }
}
