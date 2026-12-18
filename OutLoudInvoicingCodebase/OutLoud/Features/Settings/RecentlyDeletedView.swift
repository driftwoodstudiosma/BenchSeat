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
    /// The row tapped, shown in its sheet (LIFE-08).
    @State private var opened: DeletedItem?

    private struct Refused: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        let heads = DocumentQueries.recentlyDeletedHeads(deleted)
        // A tap selects the row, and selecting it opens its sheet; nothing stays selected.
        let selection = Binding<UUID?>(
            get: { nil },
            set: { id in opened = heads.first { $0.id == id }.map(item) })
        List(selection: selection) {
            Text(term.recentlyDeletedIntro)
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .padding(.vertical, 12)
                .plainListRow()
            ForEach(heads) { document in
                let snapshot = snapshot(document)
                // Restore on the leading edge, where the safe action goes; Delete Now alone on the
                // trailing edge, never by a full swipe (LIFE-08).
                DocumentRowView(snapshot: snapshot, trailing: .none)
                    .tag(snapshot.id)
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button("Restore", systemImage: "arrow.uturn.backward") { restore(snapshot) }
                            .tint(Palette.accent)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("Delete Now", systemImage: "trash") { deleting = snapshot }.tint(Palette.danger)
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
            Text("Finished invoices can't be deleted, only voided.")
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
                .padding(.vertical, 12)
                .plainListRow()
                .accessibilityIdentifier("recently-deleted-footer")
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .navigationTitle("Recently Deleted")
        .navigationBarTitleDisplayMode(.inline)
        // Nothing past 30 days is listed, however long the app has been open (LIFE-08).
        .task { await app.purgeExpired() }
        .deleteNowQuestion($deleting) { snapshot in Task { await app.deleteNow(snapshot.id) } }
        .sheet(item: $opened) { item in
            RecentlyDeletedSheet(
                item: item,
                restore: {
                    opened = nil
                    restore(item.snapshot)
                },
                deleteNow: {
                    opened = nil
                    Task { await app.deleteNow(item.snapshot.id) }
                })
        }
        .alert(refused?.title ?? "", isPresented: Binding(get: { refused != nil }, set: { if !$0 { refused = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(refused?.message ?? "")
        }
    }

    /// The one way back, from the sheet, the swipe and the menu alike.
    private func restore(_ snapshot: RowSnapshot) {
        Task {
            guard let refusal = await app.restore(snapshot.id, number: snapshot.number) else { return }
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

    private func item(_ document: Document) -> DeletedItem {
        DeletedItem(snapshot: snapshot(document), deletedAt: document.deletedAt ?? app.now)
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
