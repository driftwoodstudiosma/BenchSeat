import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// A finished document (screens 27 to 34b): what it is, the amount in the largest type on the
/// screen, where it stands, its one main action, and the page exactly as it was finalized.
struct IssuedDocumentView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    @State private var pdf: Data?
    @AccessibilityFocusState private var cardFocused: Bool
    let id: UUID

    init(id: UUID) {
        self.id = id
        _found = Query(DocumentQueries.byID(id))
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        ScrollView {
            if let document = found.first, document.state.isFinalized {
                let snapshot = RowSnapshot(
                    document, term: term, today: app.now, calendar: app.calendar, locale: app.locale)
                let showsCard = app.router.shareCard == id
                VStack(alignment: .leading, spacing: 0) {
                    if showsCard { shareCard(document, snapshot) }
                    summary(document, snapshot)
                    actions(snapshot, outlined: showsCard)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 4)
                    if let pdf {
                        InlinePDFPage(data: pdf).accessibilityIdentifier("document-page")
                    }
                }
                .toolbar { toolbar(snapshot) }
            }
        }
        .background(Palette.background)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        // The page is drawn again when the status changes: PAID and VOID follow the state (PDF-11).
        .task(id: found.first.map { "\($0.modifiedAt)|\($0.stateRaw)" }) {
            pdf = await app.pagePDF(for: id)
        }
    }

    // MARK: Summary

    private func summary(_ document: Document, _ snapshot: RowSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(headline(document, snapshot))
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .padding(.bottom, 10)
            Text(amountLabel(snapshot))
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
            Text(snapshot.amount)
                .font(.largeTitle.bold())
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .accessibilityIdentifier("issued-amount")
            statusLine(document, snapshot)
            if snapshot.state == .replaced {
                Text("This is an earlier version. It can be shared or duplicated but not changed.")
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondary)
                    .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    /// EST-0019 · José Ortega · Bathroom tile
    private func headline(_ document: Document, _ snapshot: RowSnapshot) -> String {
        let customer = document.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return [snapshot.number ?? "", customer, snapshot.jobLine].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Amount due only while the invoice is owed (Requirements 9.2).
    private func amountLabel(_ snapshot: RowSnapshot) -> String {
        if snapshot.kind == .estimate { return snapshot.term.totalLabel }
        return snapshot.state == .unpaid ? String(localized: "Amount due") : String(localized: "Invoice total")
    }

    @ViewBuilder private func statusLine(_ document: Document, _ snapshot: RowSnapshot) -> some View {
        let status = IssuedStatus(
            document, status: snapshot.displayStatus, today: app.now, calendar: app.calendar, locale: app.locale)
        if let replacedBy = status.replacedBy {
            // The version label leads back to the current version (LIFE-09).
            Button {
                app.router.pushed = nil
            } label: {
                Text(
                    "\(Text(status.word).fontWeight(.semibold)) · by \(Text(replacedBy.label).fontWeight(.semibold).foregroundStyle(Palette.accent)) on \(replacedBy.date)"
                )
                .font(.body)
                .foregroundStyle(Palette.secondary)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens the current version")
            .accessibilityIdentifier("issued-status")
        } else {
            Text("\(Text(status.word).fontWeight(.semibold).foregroundStyle(status.color))\(status.detail)")
                .font(.body)
                .foregroundStyle(Palette.secondary)
                .accessibilityIdentifier("issued-status")
        }
    }

    // MARK: Actions (SEND-04, SEND-09)

    private func shareCard(_ document: Document, _ snapshot: RowSnapshot) -> some View {
        let customer = document.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.paid)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Finalized as \(snapshot.number ?? "")").font(.headline).foregroundStyle(Palette.ink)
                    Text(LifecycleWords.readyToSend(customer: customer))
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityFocused($cardFocused)
            Button {
                share()
            } label: {
                Label(LifecycleWords.share(snapshot.kind, snapshot.term), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("card-share")
        }
        .padding(16)
        .background(Palette.card, in: .rect(cornerRadius: 16))
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .onAppear { cardFocused = true }
    }

    /// One filled button. While the share card shows, the card holds it, so the screen's own
    /// main button is outlined and the Share beside it is hidden.
    @ViewBuilder private func actions(_ snapshot: RowSnapshot, outlined: Bool) -> some View {
        let number = snapshot.number ?? ""
        switch (snapshot.kind, snapshot.state) {
        case (_, .replaced), (_, .draft), (_, .deleted):
            EmptyView()
        case (.estimate, _):
            pair(outlined: outlined, "Start invoice", "doc.text", id: "start-invoice") {
                Task { await app.requestInvoice(from: id) }
            }
        case (.invoice, .paid):
            if !outlined { main("Share", "square.and.arrow.up", id: "share-button", action: share) }
        case (.invoice, .void):
            main("Duplicate as new invoice", "square.on.square", outlined: outlined, id: "duplicate-button") {
                Task { await app.duplicate(id, message: String(localized: "Copied from \(number)")) }
            }
        case (.invoice, _):
            pair(outlined: outlined, "Mark paid", "checkmark", id: "mark-paid") {
                Task { await app.apply(.markPaid, to: id, message: String(localized: "\(number) marked paid")) }
            }
        }
    }

    private func pair(
        outlined: Bool, _ title: LocalizedStringKey, _ symbol: String, id: String, action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 10) {
            main(title, symbol, outlined: outlined, id: id, action: action)
            if !outlined {
                Button(action: share) {
                    Label("Share", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                }
                .buttonStyle(OutlinedButtonStyle())
                .accessibilityIdentifier("share-button")
            }
        }
    }

    @ViewBuilder private func main(
        _ title: LocalizedStringKey, _ symbol: String, outlined: Bool = false, id: String,
        action: @escaping () -> Void
    ) -> some View {
        let button = Button(action: action) {
            Label(title, systemImage: symbol).frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier(id)
        if outlined {
            button.buttonStyle(OutlinedButtonStyle())
        } else {
            button.buttonStyle(PrimaryButtonStyle())
        }
    }

    @ToolbarContentBuilder private func toolbar(_ snapshot: RowSnapshot) -> some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Share", systemImage: "square.and.arrow.up", action: share)
                .accessibilityIdentifier("toolbar-share")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                DocumentMenu(snapshot: snapshot, place: .screen)
            } label: {
                Label("More", systemImage: "ellipsis")
            }
            .accessibilityIdentifier("more-menu")
        }
    }

    private func share() {
        Task { await app.share(id) }
    }
}

/// The status line of a finished document's own screen: more detail than a list row, and the
/// year on every date (Requirements 9.2).
struct IssuedStatus {
    var word: String
    /// Everything after the word, with its leading separator; empty when there is nothing to add.
    var detail = ""
    var color = Palette.secondary
    /// Set on an earlier version: the label of the version that replaced it, and when.
    var replacedBy: (label: String, date: String)?

    init(_ document: Document, status: DisplayStatus, today: Date, calendar: Calendar, locale: Locale) {
        func full(_ date: Date?) -> String? { date.map { DateWords.full($0, calendar: calendar, locale: locale) } }
        func short(_ date: Date?) -> String? {
            date.map { DateWords.short($0, today: today, calendar: calendar, locale: locale) }
        }
        var parts: [String] = []
        word = LifecycleWords.state(document.state)
        switch status {
        case .open:
            if let date = full(document.endDate) { parts.append(String(localized: "Valid until \(date)")) }
        case .expired:
            word = String(localized: "Expired")
            color = Palette.due
            if let date = full(document.endDate) { parts.append(date) }
        case .accepted(let date):
            color = Palette.paid
            if let date = full(date) { parts.append(date) }
        case .declined(let date):
            if let date = full(date) { parts.append(date) }
        case .unpaid:
            color = Palette.due
            parts.append(
                full(document.endDate).map { String(localized: "Due \($0)") } ?? String(localized: "Due on receipt"))
        case .overdue(let days):
            word = String(localized: "Overdue")
            color = Palette.overdue
            parts.append(String(localized: "\(days) days"))
            if let date = short(document.endDate) { parts.append(String(localized: "Was due \(date)")) }
        case .paid(let date):
            color = Palette.paid
            if let date = full(date) { parts.append(date) }
            if let date = short(document.endDate) { parts.append(String(localized: "Was due \(date)")) }
        case .void:
            if let date = full(document.voidedAt) { parts.append(date) }
            parts.append(String(localized: "Not counted as owed"))
        case .replaced:
            let next = (document.versions ?? []).first { $0.state.isFinalized }
            if let next, let date = short(next.issueDate) {
                replacedBy = ("v\(next.version)", date)
            }
        case .draft, .deleted: break
        }
        detail = parts.map { " · \($0)" }.joined()
    }
}
