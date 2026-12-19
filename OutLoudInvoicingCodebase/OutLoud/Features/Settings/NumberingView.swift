import OutLoudDomain
import OutLoudPersistence
import SwiftUI

/// Numbering (NUM-03, screen 39): one row for each document type with its next number. The
/// screen holds no fields, so leaving it can lose nothing; a row opens the numbering sheet (NUM-07).
struct NumberingView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var next: [DocumentKind: DocumentNumber] = [:]

    var body: some View {
        Form {
            Section {
                row(.estimate, title: profile.documentTerm.pluralTitle)
                row(.invoice, title: String(localized: "Invoices"))
            } footer: {
                Text("Numbers are given when you finalize, never to drafts. A number is never used twice.")
            }
        }
        .settingsScreen(String(localized: "Numbering"))
        .task(id: NextNumbers.stamp(profile, app)) { next = await app.nextNumbers() }
    }

    private func row(_ kind: DocumentKind, title: String) -> some View {
        Button {
            app.router.sheet = .numbering(kind)
        } label: {
            LabeledContent {
                HStack(spacing: 8) {
                    Text(next[kind]?.display ?? "")
                        .monospacedDigit()
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
            } label: {
                Text(title).foregroundStyle(Palette.ink)
            }
        }
        .accessibilityIdentifier("numbering-row-\(kind.rawValue)")
    }
}
