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
    /// The page was asked for and the stored PDF is not here. It is never drawn again from the
    /// fields: the stored bytes are the record (LIFE-02).
    @State private var pdfMissing = false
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
                VStack(alignment: .leading, spacing: 0) {
                    if app.router.finalizedCard == id { finalizedCard(document, snapshot) }
                    summary(document, snapshot)
                    actions(snapshot)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 4)
                    if let pdf {
                        InlinePDFPage(data: pdf).accessibilityIdentifier("document-page")
                    } else if pdfMissing {
                        Text("This document's PDF isn't on this \(DeviceWords.name) yet.")
                            .font(.subheadline)
                            .foregroundStyle(Palette.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(20)
                            .accessibilityIdentifier("pdf-missing")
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
            pdfMissing = pdf == nil && found.first?.state.isFinalized == true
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
                Text("This is an earlier version. It can be shared, printed or duplicated, but not changed.")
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

    /// What just happened, in place of a sheet or a toast. It has no button: the screen's own
    /// buttons are the same before and after it goes.
    private func finalizedCard(_ document: Document, _ snapshot: RowSnapshot) -> some View {
        let customer = document.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let heading = String(localized: "Finalized as \(snapshot.number ?? "")")
        let line = LifecycleWords.readyToSend(customer: customer)
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark")
                .fontWeight(.semibold)
                .foregroundStyle(Palette.paid)
            VStack(alignment: .leading, spacing: 2) {
                Text(heading).font(.headline).foregroundStyle(Palette.ink)
                Text(line).font(.subheadline).foregroundStyle(Palette.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Palette.card, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(heading). \(line)"))
        .accessibilityFocused($cardFocused)
        .accessibilityIdentifier("finalized-card")
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .task {
            // Preview is still sliding away; VoiceOver moves its focus again when that ends.
            try? await Task.sleep(for: .milliseconds(600))
            cardFocused = true
        }
    }

    /// One filled button, the same whether or not the finalized card shows.
    @ViewBuilder private func actions(_ snapshot: RowSnapshot) -> some View {
        let number = snapshot.number ?? ""
        switch (snapshot.kind, snapshot.state) {
        case (_, .replaced), (_, .draft), (_, .deleted):
            EmptyView()
        case (.estimate, _):
            pair("Start Invoice", "doc.text", id: "start-invoice") {
                Task { await app.requestInvoice(from: id) }
            }
        case (.invoice, .paid):
            main("Share", "square.and.arrow.up", id: "share-button", action: share).disabled(pdfMissing)
        case (.invoice, .void):
            DuplicateChoices(snapshot: snapshot, style: .primary)
                .accessibilityIdentifier("duplicate-button")
        case (.invoice, _):
            pair("Mark Paid", "checkmark", id: "mark-paid") {
                Task { await app.apply(.markPaid, to: id, message: String(localized: "\(number) marked paid")) }
            }
        }
    }

    private func pair(
        _ title: LocalizedStringKey, _ symbol: String, id: String, action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 10) {
            main(title, symbol, id: id, action: action)
            Button(action: share) {
                Label("Share", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
            }
            .buttonStyle(OutlinedButtonStyle())
            .disabled(pdfMissing)
            .accessibilityIdentifier("share-button")
        }
    }

    private func main(
        _ title: LocalizedStringKey, _ symbol: String, id: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        .accessibilityIdentifier(id)
    }

    @ToolbarContentBuilder private func toolbar(_ snapshot: RowSnapshot) -> some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Share", systemImage: "square.and.arrow.up", action: share)
                .disabled(pdfMissing)
                .accessibilityIdentifier("toolbar-share")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                DocumentMenu(snapshot: snapshot, place: .screen, pdfMissing: pdfMissing)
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
        func full(_ day: CalendarDay?) -> String? { day.map { DateWords.full($0, locale: locale) } }
        func short(_ day: CalendarDay?) -> String? {
            day.map { DateWords.short($0, today: today, calendar: calendar, locale: locale) }
        }
        var parts: [String] = []
        word = LifecycleWords.state(document.state)
        switch status {
        case .open:
            if let date = full(document.endDay) { parts.append(String(localized: "Valid until \(date)")) }
        case .expired:
            word = String(localized: "Expired")
            color = Palette.due
            if let date = full(document.endDay) { parts.append(date) }
        case .accepted(let date):
            color = Palette.paid
            if let date = full(date) { parts.append(date) }
        case .declined(let date):
            if let date = full(date) { parts.append(date) }
        case .unpaid:
            color = Palette.due
            parts.append(
                full(document.endDay).map { String(localized: "Due \($0)") } ?? String(localized: "Due on receipt"))
        case .overdue(let days):
            word = String(localized: "Overdue")
            color = Palette.overdue
            parts.append(String(localized: "\(days) days"))
            if let date = short(document.endDay) { parts.append(String(localized: "Was due \(date)")) }
        case .paid(let date):
            color = Palette.paid
            if let date = full(date) { parts.append(date) }
            if let date = short(document.endDay) { parts.append(String(localized: "Was due \(date)")) }
        case .void:
            if let voided = document.voidedAt {
                parts.append(DateWords.full(voided, calendar: calendar, locale: locale))
            }
            parts.append(String(localized: "Not counted as owed"))
        case .replaced:
            let next = (document.versions ?? []).first { $0.state.isFinalized }
            if let next, let date = short(next.issueDay) {
                replacedBy = ("v\(next.version)", date)
            }
        case .draft, .deleted: break
        }
        detail = parts.map { " · \($0)" }.joined()
    }
}
