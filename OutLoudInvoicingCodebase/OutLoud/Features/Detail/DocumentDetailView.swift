import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Where a document opens: a draft in the editor, a finished document on its page. The
/// finished-document screen (M6) replaces the plain page shown here.
struct DocumentDetailView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    @State private var pdf: Data?
    let route: DetailRoute

    init(route: DetailRoute) {
        self.route = route
        _found = Query(DocumentQueries.byID(route.documentID))
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    /// A new document is in the editor before it is in the store (NEW-03).
    private var opensEditor: Bool {
        if case .newDocument = route { return true }
        return found.first?.state == .draft
    }

    var body: some View {
        if opensEditor {
            EditorScreen(route: route, profile: profiles.first)
        } else {
            finished
        }
    }

    private var finished: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let document = found.first {
                let snapshot = RowSnapshot(
                    document, term: term, today: app.now, calendar: app.calendar, locale: app.locale)
                VStack(alignment: .leading, spacing: 8) {
                    Text(snapshot.title).font(.title2.bold()).foregroundStyle(Palette.ink)
                    if !snapshot.jobLine.isEmpty {
                        Text(snapshot.jobLine).font(.subheadline).foregroundStyle(Palette.secondary)
                    }
                    Text(snapshot.amount).font(.title2.bold()).monospacedDigit().foregroundStyle(Palette.ink)
                    StatusLine(status: snapshot.status)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .navigationTitle(snapshot.typeLine)

                if let pdf {
                    PDFPageView(data: pdf).accessibilityIdentifier("document-page")
                }
                Spacer(minLength: 0)
            } else {
                Spacer()
            }
        }
        // The page is drawn again when the document or its status changes: PAID and VOID
        // follow the state (PDF-11).
        .task(id: found.first.map { "\($0.modifiedAt)|\($0.stateRaw)" }) {
            pdf = await app.pagePDF(for: route.documentID)
        }
        .background(Palette.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The draft as it would be finalized now. Finalize, the provisional-number note and the
/// More menu join this screen with the lifecycle work (M6).
struct DraftPreviewView: View {
    @Environment(AppModel.self) private var app
    let id: UUID
    @State private var pdf: Data?

    var body: some View {
        Group {
            if let pdf {
                PDFPageView(data: pdf).accessibilityIdentifier("preview-page")
            } else {
                Palette.background
            }
        }
        .background(Palette.background)
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .task { pdf = await app.pagePDF(for: id) }
    }
}
