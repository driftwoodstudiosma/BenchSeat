import OutLoudServices
import SwiftUI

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
