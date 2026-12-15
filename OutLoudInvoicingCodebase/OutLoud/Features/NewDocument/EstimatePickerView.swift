import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Choose an estimate (NEW-04, screens 11 and 11b): every estimate that is not deleted, most
/// recent first, with its own search.
struct EstimatePickerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let term: DocumentTerm
    @State private var query = ""

    var body: some View {
        List {
            Text(term.pickerNote)
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
                .padding(.vertical, 8)
                .plainListRow()
            PickerRows(query: query, term: term)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: term.searchPrompt)
        .navigationTitle(term.chooseTitle)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
    }
}

private struct PickerRows: View {
    @Environment(AppModel.self) private var app
    @Query private var estimates: [Document]
    let query: String
    let term: DocumentTerm

    /// The estimate the user is being asked about, and why.
    @State private var question: Question?

    struct Question: Identifiable {
        enum Reason {
            case hasInvoice(id: UUID, number: String?)
            case declined
            /// A draft is finalized and accepted on the way (screen 11c).
            case draft(customer: String)
        }
        let id = UUID()
        var estimateID: UUID
        var estimateNumber: String
        var reason: Reason
    }

    init(query: String, term: DocumentTerm) {
        self.query = query
        self.term = term
        _estimates = Query(DocumentQueries.estimatePicker(query: query))
    }

    var body: some View {
        ForEach(DocumentQueries.primaryMatchesFirst(estimates, query: query)) { estimate in
            let invoice = estimate.existingInvoice
            let snapshot = RowSnapshot(
                estimate, term: term, today: app.now, calendar: app.calendar, locale: app.locale, query: query,
                reference: invoice.map { $0.number?.display ?? String(localized: "Invoice draft") })
            Button {
                choose(snapshot, invoice: invoice)
            } label: {
                DocumentRowView(snapshot: snapshot, share: nil)
            }
            .buttonStyle(.plain)
            // On the row, so iOS can point the question at the estimate it is about.
            .confirmationDialog(
                question.map(message) ?? "", isPresented: questionBinding(for: snapshot.id), titleVisibility: .visible,
                presenting: question
            ) { question in
                switch question.reason {
                case .hasInvoice(let invoiceID, let number):
                    Button(number.map { String(localized: "Open \($0)") } ?? String(localized: "Open Draft")) {
                        app.router.open(invoiceID)
                    }
                    Button("Start Another Invoice") { start(question.estimateID) }
                case .declined:
                    Button("Start Invoice") { start(question.estimateID) }
                case .draft:
                    Button("Finalize, Accept and Start Invoice") {
                        Task { await app.startInvoice(finalizingDraft: question.estimateID) }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: { question in
                if let detail = detail(question) { Text(detail) }
            }
            .documentCardRow()
        }
    }

    private func questionBinding(for estimateID: UUID) -> Binding<Bool> {
        Binding(get: { question?.estimateID == estimateID }, set: { if !$0 { question = nil } })
    }

    private func choose(_ snapshot: RowSnapshot, invoice: Document?) {
        if snapshot.state == .draft {
            let customer = snapshot.title
            Task {
                // A draft that cannot be finalized yet opens in the editor, which shows what to fix.
                guard let number = await app.provisionalNumber(for: snapshot.id) else {
                    app.router.open(snapshot.id)
                    return
                }
                question = Question(
                    estimateID: snapshot.id, estimateNumber: number,
                    reason: .draft(customer: snapshot.hasCustomer ? customer : ""))
            }
            return
        }
        guard let number = snapshot.number else { return }
        if let invoice {
            // When the estimate is also declined, only this question shows.
            question = Question(
                estimateID: snapshot.id, estimateNumber: number,
                reason: .hasInvoice(id: invoice.id, number: invoice.number?.display))
        } else if snapshot.state == .declined {
            question = Question(estimateID: snapshot.id, estimateNumber: number, reason: .declined)
        } else {
            start(snapshot.id)
        }
    }

    private func start(_ estimateID: UUID) {
        Task { await app.startInvoice(from: estimateID) }
    }

    private func message(_ question: Question) -> String {
        switch question.reason {
        case .hasInvoice(_, let number?):
            String(localized: "\(question.estimateNumber) already has \(number). Start another invoice from it?")
        case .hasInvoice(_, nil):
            String(localized: "\(question.estimateNumber) already has an invoice draft. Start another invoice from it?")
        case .declined:
            String(localized: "\(question.estimateNumber) was declined. Start an invoice anyway?")
        case .draft:
            term == .quote
                ? String(localized: "Finalize and accept this quote?")
                : String(localized: "Finalize and accept this estimate?")
        }
    }

    private func detail(_ question: Question) -> String? {
        guard case .draft(let customer) = question.reason else { return nil }
        let number = question.estimateNumber
        switch (term, customer.isEmpty) {
        case (.estimate, false):
            return String(
                localized:
                    "Starting an invoice from a draft finalizes \(customer)'s estimate as \(number) and marks it Accepted. You can still make a new version of it later."
            )
        case (.estimate, true):
            return String(
                localized:
                    "Starting an invoice from a draft finalizes this estimate as \(number) and marks it Accepted. You can still make a new version of it later."
            )
        case (.quote, false):
            return String(
                localized:
                    "Starting an invoice from a draft finalizes \(customer)'s quote as \(number) and marks it Accepted. You can still make a new version of it later."
            )
        case (.quote, true):
            return String(
                localized:
                    "Starting an invoice from a draft finalizes this quote as \(number) and marks it Accepted. You can still make a new version of it later."
            )
        }
    }
}
