import OutLoudServices
import SwiftUI

/// The privacy summary (PRIV-01, PRIV-05), in plain words.
struct PrivacyView: View {
    var body: some View {
        Form {
            Section {
                Text(
                    "Your documents stay on this \(DeviceWords.name). Out Loud Invoicing has no accounts, no advertising and no tracking, and it collects nothing about you or your customers."
                )
                Text("A document leaves the app only when you share it.")
                Text(
                    "Share diagnostics makes a short text file with version numbers and counts. It has no names, amounts or line items, and it goes only where you send it."
                )
            }
            Section {
                Text(
                    "To keep others out of Out Loud Invoicing, touch and hold its icon on the Home Screen and choose Require Face ID."
                )
            }
        }
        .foregroundStyle(Palette.ink)
        .settingsScreen(String(localized: "Privacy"))
    }
}

/// Acknowledgements (SET-04): the one bundled file that is not ours or Apple's.
struct AcknowledgementsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Documents are set in Arimo, used under the SIL Open Font License.")
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                Text(verbatim: DocumentFonts.licenceText)
                    .font(.footnote)
                    .foregroundStyle(Palette.secondary)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(Palette.background)
        .navigationTitle("Acknowledgements")
        .navigationBarTitleDisplayMode(.inline)
    }
}
