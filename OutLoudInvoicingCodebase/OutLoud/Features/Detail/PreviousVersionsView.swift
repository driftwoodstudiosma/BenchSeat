import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Previous versions (LIFE-09, screen 34): every finalized version, newest first. Each keeps
/// the exact PDF that was finalized.
struct PreviousVersionsView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    let id: UUID

    init(id: UUID) {
        self.id = id
        _found = Query(DocumentQueries.byID(id))
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    private var versions: [Document] {
        (found.first?.versionChain ?? []).filter(\.state.isFinalized).reversed()
    }

    var body: some View {
        @Bindable var router = app.router
        let versions = versions
        List {
            Text(
                "Each version keeps the exact PDF that was finalized. Only the current version counts toward what you're owed."
            )
            .font(.subheadline)
            .foregroundStyle(Palette.secondary)
            .padding(.vertical, 12)
            .plainListRow()
            ForEach(versions) { version in
                let snapshot = snapshot(version, isCurrent: version.id == versions.first?.id)
                Button {
                    // The current version is the screen underneath.
                    if version.state == .replaced { router.earlierVersion = version.id } else { router.pushed = nil }
                } label: {
                    DocumentRowView(snapshot: snapshot, trailing: .share { Task { await app.share(version.id) } })
                }
                .buttonStyle(.plain)
                .documentCardRow()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .navigationTitle("Previous Versions")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $router.earlierVersion) { IssuedDocumentView(id: $0) }
    }

    /// A row as the list draws it, with the version's place in the chain where the job would be.
    private func snapshot(_ version: Document, isCurrent: Bool) -> RowSnapshot {
        var snapshot = RowSnapshot(version, term: term, today: app.now, calendar: app.calendar, locale: app.locale)
        if isCurrent {
            snapshot.jobLine = String(localized: "Current version")
        } else {
            snapshot.jobLine = version.version == 1 ? String(localized: "Original") : "v\(version.version)"
            let date = version.issueDate.map {
                DateWords.short($0, today: app.now, calendar: app.calendar, locale: app.locale)
            }
            let word = String(localized: "Replaced")
            snapshot.status = StatusText(word: word, detail: date, spoken: [word, date ?? ""].joined(separator: " "))
        }
        return snapshot
    }
}
