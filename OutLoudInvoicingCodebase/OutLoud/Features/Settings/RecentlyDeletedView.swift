import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Recently deleted (LIFE-08, screen 42): deleted drafts and estimates, kept for 30 days.
struct RecentlyDeletedView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query(DocumentQueries.deleted()) private var deleted: [Document]
    @State private var deleting: RowSnapshot?
    @State private var refused: Refused?

    private struct Refused: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        let heads = DocumentQueries.recentlyDeletedHeads(deleted)
        List {
            Text(term.recentlyDeletedIntro)
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .padding(.vertical, 12)
                .plainListRow()
            ForEach(heads) { document in
                let snapshot = snapshot(document)
                DocumentRowView(snapshot: snapshot, trailing: .none)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("Delete Now") { deleting = snapshot }.tint(Palette.danger)
                        Button("Restore") { restore(snapshot) }.tint(Palette.accent)
                    }
                    .contextMenu {
                        Button("Restore", systemImage: "arrow.uturn.backward") { restore(snapshot) }
                        Button("Delete Now", systemImage: "trash", role: .destructive) { deleting = snapshot }
                    }
                    .documentCardRow()
            }
            if heads.isEmpty {
                Text("Nothing deleted")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 48)
                    .plainListRow()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .navigationTitle("Recently Deleted")
        .navigationBarTitleDisplayMode(.inline)
        // Nothing past 30 days is listed, however long the app has been open (LIFE-08).
        .task { await app.purgeExpired() }
        .confirmationDialog(
            "Delete now?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
            titleVisibility: .visible, presenting: deleting
        ) { snapshot in
            Button("Delete Now", role: .destructive) { Task { await app.deleteNow(snapshot.id) } }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("It is removed from all your devices. This can't be undone.")
        }
        .alert(refused?.title ?? "", isPresented: Binding(get: { refused != nil }, set: { if !$0 { refused = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(refused?.message ?? "")
        }
    }

    private func restore(_ snapshot: RowSnapshot) {
        Task {
            guard let refusal = await app.restore(snapshot.id) else { return }
            refused = Refused(
                title: String(localized: "\(snapshot.typeLine) can't be restored"),
                message: Self.message(refusal))
        }
    }

    /// Says why, and what would let it come back (LIFE-08).
    static func message(_ refusal: RestoreRefusal) -> String {
        switch refusal {
        case .originalHasNewVersion(let number):
            String(
                localized:
                    "\(number) already has a new version in progress. Keep working on that one, or delete this one.")
        case .originalVoided(let number):
            String(localized: "\(number) was voided, so it can't have a new version.")
        case .originalReplaced(let number):
            String(localized: "\(number) was replaced by a newer version, so this one can't be finished.")
        case .originalDeleted(let number):
            String(localized: "\(number) is in Recently Deleted too. Restore \(number) first.")
        case .originalUnavailable(let number):
            String(localized: "\(number) can't have a new version any more.")
        }
    }

    /// The row as it looked in the list, with the days it has left in place of its date.
    private func snapshot(_ document: Document) -> RowSnapshot {
        var snapshot = RowSnapshot(document, term: term, today: app.now, calendar: app.calendar, locale: app.locale)
        let before = document.stateBeforeDeletion ?? .draft
        snapshot.state = before
        if before == .draft {
            snapshot.typeLine = document.number?.display ?? document.kind.draftLabel(term)
            let customer = document.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
            snapshot.title = customer.isEmpty ? String(localized: "No customer yet") : customer
        }
        let passed = StatusCalculator.days(from: document.deletedAt ?? app.now, to: app.now, calendar: app.calendar)
        let left = max(0, PurgeJob.retentionDays - passed)
        let detail =
            left == 0
            ? String(localized: "Deletes today")
            : left == 1 ? String(localized: "Deletes in 1 day") : String(localized: "Deletes in \(left) days")
        let word = LifecycleWords.state(before)
        snapshot.status = StatusText(word: word, detail: detail, spoken: "\(word), \(detail)")
        return snapshot
    }
}
