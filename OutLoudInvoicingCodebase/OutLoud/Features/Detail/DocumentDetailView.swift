import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Where a document opens: a draft in the editor, a finished document on its own screen.
struct DocumentDetailView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    let route: DetailRoute

    init(route: DetailRoute) {
        self.route = route
        _found = Query(DocumentQueries.byID(route.documentID))
    }

    /// A new document is in the editor before it is in the store (NEW-03). Once a document is
    /// finalized its editor is gone for good, whichever way it was opened (SEND-11).
    private var opensEditor: Bool {
        if let document = found.first { return document.state == .draft }
        if case .newDocument = route { return true }
        return false
    }

    var body: some View {
        Group {
            if opensEditor {
                EditorScreen(route: route, profile: profiles.first)
            } else {
                IssuedDocumentView(id: route.documentID)
            }
        }
        .onAppear {
            let router = app.router
            guard router.takesPreviewOnOpen(route.documentID) else { return }
            // On the next turn of the run loop, once the column's destination exists; pushed in
            // the same update as the selection, Preview is lost while one column shows (SEND-01).
            let id = route.documentID
            Task { router.pushed = .preview(id) }
        }
    }
}
