import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Where a document opens. For now it shows only what the list row shows: the editor (M5) and
/// the finished-document screen (M6) replace this view.
struct DocumentDetailView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    let route: DetailRoute

    init(route: DetailRoute) {
        self.route = route
        if case .document(let id) = route {
            _found = Query(DocumentQueries.byID(id))
        } else {
            _found = Query(DocumentQueries.byID(UUID()))
        }
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        ScrollView {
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
                .padding(20)
                .navigationTitle(snapshot.typeLine)
            }
        }
        .background(Palette.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var title: String {
        if case .newDocument(let kind) = route { return kind.newTitle(term) }
        return ""
    }
}
