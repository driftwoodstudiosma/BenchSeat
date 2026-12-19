import OutLoudServices
import SwiftUI

/// The one list of address choices under an Address field, on the page and on Company (EDIT-05,
/// PROF-02). Its own rounded card with a heading, so it reads as choices and not as more fields.
struct AddressSuggestionCard: View {
    enum Heading {
        /// Before typing, from the user's own documents.
        case recent
        case suggested
    }

    /// The page is paper; Company is a grouped form, where the card needs a fill to stand apart.
    enum Surface {
        case paper
        case form
    }

    let heading: Heading
    let suggestions: [AddressSuggestion]
    var surface = Surface.form
    let choose: (AddressSuggestion) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Not a Label: in a list it takes the list's icon column, far from its words.
            HStack(spacing: 6) {
                Image(systemName: heading == .recent ? "clock" : "mappin.and.ellipse")
                Text(headingTitle)
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(secondary)
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 2)
            .accessibilityHidden(true)
            ForEach(Array(suggestions.enumerated()), id: \.element.id) { index, suggestion in
                if index > 0 { Rectangle().fill(rule).frame(height: 0.5).padding(.leading, 14) }
                Button {
                    choose(suggestion)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(suggestion.title).font(.body.weight(.semibold)).foregroundStyle(ink)
                        if !suggestion.subtitle.isEmpty {
                            Text(suggestion.subtitle).font(.subheadline).foregroundStyle(secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .contentShape(.rect)
                }
                .accessibilityIdentifier("address-suggestion")
            }
        }
        .padding(.bottom, 4)
        .buttonStyle(.plain)
        .background(surface == .form ? Palette.tint : Color.clear, in: .rect(cornerRadius: 12))
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(rule, lineWidth: surface == .form ? 0.5 : 1) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(spokenSummary)
        .accessibilityIdentifier("address-suggestions")
        .onAppear { AccessibilityNotification.Announcement(spokenSummary).post() }
        .onChange(of: heading) { AccessibilityNotification.Announcement(spokenSummary).post() }
    }

    private var headingTitle: String {
        heading == .recent ? String(localized: "Recent") : String(localized: "Suggested addresses")
    }

    private var spokenSummary: String {
        let what = heading == .recent ? String(localized: "Recent addresses") : String(localized: "Suggested addresses")
        return String(localized: "\(what), \(suggestions.count) suggestions")
    }

    private var ink: Color { surface == .paper ? Palette.paperInk : Palette.ink }
    private var secondary: Color { surface == .paper ? Palette.paperSecondary : Palette.secondary }
    private var rule: Color { surface == .paper ? Palette.paperRule : Palette.separator }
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
