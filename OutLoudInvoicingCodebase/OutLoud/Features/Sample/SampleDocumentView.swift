import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftData
import SwiftUI

/// View sample estimate or invoice (SAMPLE-01, screen 04): the sample job, read-only, with
/// one way forward.
struct SampleDocumentView: View {
    let kind: DocumentKind
    var canStart = true

    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]
    @Query(SampleDocumentView.anyDocument) private var documents: [Document]

    private static var anyDocument: FetchDescriptor<Document> {
        var descriptor = DocumentQueries.list(filter: .all)
        descriptor.fetchLimit = 1
        return descriptor
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    private func pdf(_ sample: SampleJob) -> Data {
        let profile = profiles.first
        return DocumentRenderer().pdf(
            sample.renderSource(
                templateID: profile?.templateID ?? "classic", paper: profile?.paperSize ?? .letter, locale: app.locale,
                calendar: app.calendar))
    }

    private var startTitle: String {
        if kind == .invoice {
            return documents.isEmpty ? String(localized: "Start Your First Invoice") : String(localized: "New Invoice")
        }
        return documents.isEmpty ? term.startFirst : term.newTitle
    }

    var body: some View {
        let sample = SampleJob(
            kind: kind, term: term, currency: profiles.first?.currency ?? .usd, calendar: app.calendar)
        let total = sample.totals.total.amount.formatted(.currency(code: sample.currency.identifier).locale(app.locale))
        NavigationStack {
            // One scrolling column, as on a finished document (screens 27, 28): the note and the
            // amount scroll away with the page instead of holding it under a fixed header.
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        Label {
                            Text("This is an example. It isn't saved to your documents and never gets a number.")
                                .foregroundStyle(Palette.ink)
                        } icon: {
                            Image(systemName: "doc.text").foregroundStyle(Palette.accent)
                        }
                        .font(.subheadline)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Palette.tint, in: .rect(cornerRadius: 12))

                        Text(verbatim: "\(sample.number.display) · \(sample.customer) · \(sample.job)")
                            .font(.subheadline)
                            .foregroundStyle(Palette.secondary)
                            .padding(.top, 16)
                        // An unpaid invoice reads Amount due, as its page does.
                        Text(kind == .invoice ? String(localized: "Amount due") : term.totalLabel)
                            .font(.subheadline)
                            .foregroundStyle(Palette.secondary)
                            .padding(.top, 10)
                        Text(total)
                            .font(.largeTitle.bold())
                            .monospacedDigit()
                            .foregroundStyle(Palette.ink)
                            .accessibilityIdentifier("sample-total")
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 4)

                    // The real page, in the user's template and paper size (SAMPLE-01, SEND-12).
                    InlinePDFPage(data: pdf(sample))
                        .accessibilityIdentifier("sample-page")
                }
            }
            .background(Palette.background)
            .safeAreaInset(edge: .bottom) {
                if canStart {
                    Button(startTitle) { app.router.startNew(kind) }
                        .buttonStyle(PrimaryButtonStyle())
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Palette.background)
                }
            }
            .navigationTitle(kind == .invoice ? String(localized: "Sample Invoice") : term.sampleTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
