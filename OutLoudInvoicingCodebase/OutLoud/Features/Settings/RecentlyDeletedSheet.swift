import OutLoudDomain
import SwiftUI

/// A deleted document, as Recently Deleted shows it on a tap.
struct DeletedItem: Identifiable {
    var snapshot: RowSnapshot
    var deletedAt: Date
    var id: UUID { snapshot.id }
}

/// A tapped row in Recently Deleted (LIFE-08): the page, what it is, when it goes, and the two
/// things that can be done with it. Restore is the main action; Delete Now asks first.
struct RecentlyDeletedSheet: View {
    @Environment(AppModel.self) private var app
    let item: DeletedItem
    let restore: () -> Void
    let deleteNow: () -> Void
    @State private var thumbnail: Image?
    @State private var asking: RowSnapshot?

    private var snapshot: RowSnapshot { item.snapshot }

    /// Drawn again with the settings, as the row's is.
    private var thumbnailKey: String {
        snapshot.isDraft ? "\(snapshot.thumbnailKey)|\(app.settingsStamp)" : snapshot.thumbnailKey
    }

    private var deletedLine: String {
        let date = item.deletedAt.formatted(
            Date.FormatStyle(locale: app.locale, calendar: app.calendar, timeZone: app.calendar.timeZone).month(
                .abbreviated
            ).day())
        return String(localized: "Deleted \(date) · \(snapshot.status.detail ?? "")")
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack(alignment: .top, spacing: 16) {
                DocumentThumbnailView(image: thumbnail, isDraft: snapshot.isDraft, scale: 1.5)
                    .task(id: thumbnailKey) {
                        thumbnail = await app.thumbnail(for: snapshot.id, key: thumbnailKey).map(Image.init(uiImage:))
                    }
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: "\(snapshot.typeLine) · \(snapshot.title)")
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("deleted-heading")
                    if !snapshot.jobLine.isEmpty {
                        Text(snapshot.jobLine).foregroundStyle(Palette.ink)
                    }
                    Text(snapshot.amount)
                        .font(.title3.bold())
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                    Text(deletedLine)
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                        .accessibilityIdentifier("deleted-when")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Spacer(minLength: 0)
            Button("Restore", action: restore)
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("deleted-restore")
            Button("Delete Now", role: .destructive) { asking = snapshot }
                .font(.headline)
                .foregroundStyle(Palette.danger)
                .frame(minHeight: 44)
                .accessibilityIdentifier("deleted-delete-now")
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Palette.background)
        .presentationDetents([.medium])
        .deleteNowQuestion($asking) { _ in deleteNow() }
    }
}

extension View {
    /// Delete Now always asks first, from the swipe, the menu and the sheet alike (LIFE-08).
    func deleteNowQuestion(_ asking: Binding<RowSnapshot?>, delete: @escaping (RowSnapshot) -> Void) -> some View {
        confirmationDialog(
            "Delete now?",
            isPresented: Binding(get: { asking.wrappedValue != nil }, set: { if !$0 { asking.wrappedValue = nil } }),
            titleVisibility: .visible, presenting: asking.wrappedValue
        ) { snapshot in
            Button("Delete Now", role: .destructive) { delete(snapshot) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("It is removed from all your devices. This can't be undone.")
        }
    }
}
