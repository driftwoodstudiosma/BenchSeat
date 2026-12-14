import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Settings, reached from the document list (Requirements section 14). It holds what the
/// lifecycle needs, Recently deleted; the rest of its groups arrive with M8.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Data") {
                    NavigationLink("Recently deleted") { RecentlyDeletedView() }
                        .accessibilityIdentifier("recently-deleted")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// Recently deleted (LIFE-08, screen 42): deleted drafts and estimates, kept for 30 days.
struct RecentlyDeletedView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query(DocumentQueries.deleted()) private var deleted: [Document]
    @State private var deleting: RowSnapshot?

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        let heads = DocumentQueries.recentlyDeletedHeads(deleted)
        List {
            Text(
                "Deleted drafts and estimates stay here for 30 days, then they're removed from all your devices. Finished invoices can't be deleted, only voided."
            )
            .font(.subheadline)
            .foregroundStyle(Palette.secondary)
            .padding(.vertical, 12)
            .plainListRow()
            ForEach(heads) { document in
                let snapshot = snapshot(document)
                DocumentRowView(snapshot: snapshot, share: nil)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("Delete now") { deleting = snapshot }.tint(Palette.danger)
                        Button("Restore") { restore(snapshot) }.tint(Palette.accent)
                    }
                    .contextMenu {
                        Button("Restore", systemImage: "arrow.uturn.backward") { restore(snapshot) }
                        Button("Delete now", systemImage: "trash", role: .destructive) { deleting = snapshot }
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
        .navigationTitle("Recently deleted")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete now?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
            titleVisibility: .visible, presenting: deleting
        ) { snapshot in
            Button("Delete now", role: .destructive) { Task { await app.deleteNow(snapshot.id) } }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("It is removed from all your devices. This can't be undone.")
        }
    }

    private func restore(_ snapshot: RowSnapshot) {
        Task { await app.restore(snapshot.id) }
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
