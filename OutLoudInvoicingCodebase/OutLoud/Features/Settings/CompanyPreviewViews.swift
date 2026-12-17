import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

/// The top of Company (PROF-07, screen 36): the header as it prints, on a strip of paper, and the
/// way to the full page. It reads only the saved profile, so typing redraws it after the save and
/// never on a keystroke: equal while the profile is the same object, so a redraw of the form around
/// it does not read the logo again.
struct CompanyLetterhead: View, Equatable {
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.profileID == rhs.profileID }

    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    private let profileID: ObjectIdentifier
    let open: () -> Void
    @State private var letterhead: Letterhead?

    init(profile: CompanyProfile, open: @escaping () -> Void) {
        self.profile = profile
        profileID = ObjectIdentifier(profile)
        self.open = open
    }

    var body: some View {
        let details = CompanyDetails(profile)
        Button(action: open) {
            page
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
                .padding(16)
                .background {
                    Palette.paper.shadow(color: Palette.paperInk.opacity(0.16), radius: 4, y: 1)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(spoken)
        .accessibilityHint("Opens the full page")
        .accessibilityIdentifier("company-letterhead")
        .task(id: details) { letterhead = await app.letterhead(details) }
    }

    @ViewBuilder private var page: some View {
        if let letterhead {
            Image(uiImage: letterhead.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: letterhead.size.width)
        } else {
            Color.clear
        }
    }

    /// The header's own text. An empty header has none, so it reads as what it opens.
    private var spoken: String {
        guard let letterhead else { return String(localized: "Preview") }
        let parts = (letterhead.hasLogo ? [String(localized: "Your logo")] : []) + letterhead.lines
        return parts.isEmpty ? String(localized: "Preview") : parts.joined(separator: ", ")
    }
}

/// The full page from Company (PROF-07, screen 36b): nothing to do here but look and go back.
struct CompanyPreviewView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var pdf: Data?
    @State private var note = ""

    var body: some View {
        let details = CompanyDetails(profile)
        ScrollView {
            VStack(spacing: 4) {
                if let pdf {
                    InlinePDFPage(data: pdf).accessibilityIdentifier("company-page")
                    Text(note)
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .accessibilityIdentifier("company-page-note")
                }
            }
            .frame(maxWidth: .infinity)
        }
        .background(Palette.background)
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: details) {
            let preview = await app.companyPreview(details, term: profile.documentTerm, currency: profile.currency)
            let source = preview.source
            pdf = await Task.detached { DocumentRenderer().pdf(source) }.value
            note = SettingsWords.companyPreviewNote(preview)
        }
    }
}
