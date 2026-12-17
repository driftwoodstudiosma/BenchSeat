import SwiftUI

/// One document as its own card (LIST-02, Styling Guidelines 4.2). Draws from a snapshot only.
struct DocumentRowView: View {
    @Environment(AppModel.self) private var app
    @State private var thumbnail: Image?
    /// What sits at the right of the row (LIST-10).
    enum Trailing {
        case share(() -> Void)
        /// The Share button's room, left empty, so a draft's amount lines up with the finished
        /// rows around it in the Documents list. A draft has nothing to send.
        case reserved
        /// Lists that never offer Share, such as Choose an Estimate, close up.
        case none
    }

    let snapshot: RowSnapshot
    var trailing: Trailing

    /// A draft's page is drawn from the settings too, so it is drawn again when they change.
    private var thumbnailKey: String {
        snapshot.isDraft ? "\(snapshot.thumbnailKey)|\(app.settingsStamp)" : snapshot.thumbnailKey
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            DocumentThumbnailView(image: thumbnail, isDraft: snapshot.isDraft)
                // Loaded after the row is drawn, never while drawing it (LIST-03, PERF-02).
                .task(id: thumbnailKey) {
                    let image = await app.thumbnail(for: snapshot.id, key: thumbnailKey)
                    thumbnail = image.map(Image.init(uiImage:))
                }
            text
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(snapshot.spoken)
                .accessibilityIdentifier(snapshot.accessibilityIdentifier)
            switch trailing {
            case .share(let share):
                Button("Share", systemImage: "square.and.arrow.up", action: share)
                    .labelStyle(.iconOnly)
                    // The symbol stops growing where it would leave its 44 pt target.
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .buttonStyle(.borderless)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 44, height: 44)
                    .padding(.top, 16)
                    .padding(.trailing, -8)
                    .accessibilityIdentifier("\(snapshot.accessibilityIdentifier)-share")
            case .reserved:
                Color.clear
                    .frame(width: 44, height: 44)
                    .padding(.top, 16)
                    .padding(.trailing, -8)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            case .none:
                EmptyView()
            }
        }
        .padding(.vertical, 8)
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(snapshot.typeLine)
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
            // The amount sits alone at the right of the name. When the two cannot share a line,
            // the amount moves under the name, so the name is never cut short for it (screen 05c).
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    title.lineLimit(1).fixedSize()
                    Spacer(minLength: 10)
                    amount
                }
                VStack(alignment: .leading, spacing: 2) {
                    title.lineLimit(2)
                    amount
                }
            }
            if !snapshot.jobLine.isEmpty {
                Text(snapshot.jobLine)
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondary)
                    .lineLimit(2)
            }
            StatusLine(status: snapshot.status)
                .lineLimit(2)
        }
    }

    private var title: some View {
        Text(snapshot.title)
            .font(.headline)
            .foregroundStyle(Palette.ink)
    }

    private var amount: some View {
        Text(snapshot.amount)
            .font(.headline)
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .fixedSize()
    }
}

extension View {
    /// The separate white card behind a document row, with the 6 pt gap between cards.
    func documentCardRow() -> some View {
        listRowInsets(EdgeInsets(top: 3, leading: 28, bottom: 3, trailing: 28))
            .listRowSeparator(.hidden)
            .listRowBackground(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Palette.card)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 16)
            )
    }

    /// A row that is part of the screen, not a document: no card, no divider.
    func plainListRow() -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .selectionDisabled()
    }
}
