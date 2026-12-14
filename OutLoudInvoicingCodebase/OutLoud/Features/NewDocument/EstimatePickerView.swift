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
                    Button(number.map { String(localized: "Open \($0)") } ?? String(localized: "Open draft")) {
                        app.router.open(invoiceID)
                    }
                    Button("Start another invoice") { start(question.estimateID) }
                case .declined:
                    Button("Start invoice") { start(question.estimateID) }
                }
                Button("Cancel", role: .cancel) {}
            }
            .documentCardRow()
        }
    }

    private func questionBinding(for estimateID: UUID) -> Binding<Bool> {
        Binding(get: { question?.estimateID == estimateID }, set: { if !$0 { question = nil } })
    }

    private func choose(_ snapshot: RowSnapshot, invoice: Document?) {
        // A draft estimate is finalized on the way (screen 11c), which needs its page drawn: M4.
        guard snapshot.state != .draft, let number = snapshot.number else { return }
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
        }
    }
}
