import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Choose an estimate (NEW-04, screens 11 to 11f): estimates you can bill now and those whose
/// invoice is still a draft, with estimates already invoiced behind Already Invoiced.
struct EstimatePickerView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let term: DocumentTerm
    @State private var query = ""
    /// Starts closed every time the picker opens.
    @State private var showsInvoiced = false

    var body: some View {
        List {
            PickerRows(query: query, term: term, showsInvoiced: $showsInvoiced)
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var estimates: [Document]
    let query: String
    let term: DocumentTerm
    @Binding var showsInvoiced: Bool

    /// The estimate the user is being asked about, and why.
    @State private var question: Question?

    struct Question: Identifiable {
        enum Reason {
            case hasInvoice(id: UUID, number: String?, InvoiceAgainQuestion)
            case declined
            /// A draft is finalized and accepted on the way (screen 11c).
            case draft(customer: String)
        }
        let id = UUID()
        var estimateID: UUID
        var estimateNumber: String
        var reason: Reason
    }

    private struct Placed: Identifiable {
        let document: Document
        let placement: PickerPlacement
        var id: UUID { document.id }
    }

    init(query: String, term: DocumentTerm, showsInvoiced: Binding<Bool>) {
        self.query = query
        self.term = term
        _showsInvoiced = showsInvoiced
        _estimates = Query(DocumentQueries.estimatePicker(query: query))
    }

    private var isSearching: Bool { !Search.fold(query).isEmpty }

    var body: some View {
        let placed = DocumentQueries.primaryMatchesFirst(estimates, query: query).map {
            Placed(document: $0, placement: $0.pickerPlacement)
        }
        let main = placed.filter { $0.placement.group == .main }
        let invoiced = placed.filter { $0.placement.group == .alreadyInvoiced }.sorted {
            ($0.placement.latestInvoiceDate ?? .distantPast) > ($1.placement.latestInvoiceDate ?? .distantPast)
        }
        if isSearching {
            if main.isEmpty && invoiced.isEmpty {
                Text("No documents match \"\(query)\"")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 48)
                    .plainListRow()
            }
            // Search looks through both groups; Already Invoiced is open while searching.
            if !main.isEmpty {
                ForEach(main) { row($0) }
            }
            if !invoiced.isEmpty {
                Section {
                    ForEach(invoiced) { row($0) }
                } header: {
                    Text("Already Invoiced")
                        .accessibilityIdentifier("picker-invoiced-heading")
                }
            }
        } else {
            if main.isEmpty {
                PickerEmptyCard(term: term, anyInvoiced: !invoiced.isEmpty)
                    .plainListRow()
                    .padding(.vertical, 8)
            } else {
                Text(term.pickerNote)
                    .font(.footnote)
                    .foregroundStyle(Palette.secondary)
                    .padding(.vertical, 8)
                    .plainListRow()
                ForEach(main) { row($0) }
            }
            if !invoiced.isEmpty {
                invoicedButton(count: invoiced.count)
                // Opens in place, like a folder (NEW-04). A DisclosureGroup would indent the cards.
                Section(isExpanded: $showsInvoiced) {
                    ForEach(invoiced) { row($0) }
                } header: {
                    EmptyView()
                }
            }
        }
    }

    private func invoicedButton(count: Int) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .default) { showsInvoiced.toggle() }
        } label: {
            HStack {
                Text("Already Invoiced")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.accent)
                Spacer()
                Text(count, format: .number)
                    .monospacedDigit()
                    .foregroundStyle(Palette.secondary)
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.secondary)
                    .rotationEffect(.degrees(showsInvoiced ? 90 : 0))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("picker-already-invoiced")
        .accessibilityValue(showsInvoiced ? Text("Expanded") : Text("Collapsed"))
        .documentCardRow()
    }

    private func row(_ placed: Placed) -> some View {
        let placement = placed.placement
        let reference =
            placement.invoiceNumber ?? (placement.showsInvoiceDraft ? String(localized: "Invoice draft") : nil)
        let snapshot = RowSnapshot(
            placed.document, term: term, today: app.now, calendar: app.calendar, locale: app.locale, query: query,
            reference: reference)
        return Button {
            choose(snapshot, placed.document, tap: placement.tap)
        } label: {
            DocumentRowView(snapshot: snapshot, trailing: .none)
        }
        .buttonStyle(.plain)
        // On the row, so iOS can point the question at the estimate it is about.
        .confirmationDialog(
            question.map(message) ?? "", isPresented: questionBinding(for: snapshot.id), titleVisibility: .visible,
            presenting: question
        ) { question in
            switch question.reason {
            case .hasInvoice(let invoiceID, let number, _):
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
            Text(detail(question))
        }
        .documentCardRow()
    }

    private func questionBinding(for estimateID: UUID) -> Binding<Bool> {
        Binding(get: { question?.estimateID == estimateID }, set: { if !$0 { question = nil } })
    }

    private func choose(_ snapshot: RowSnapshot, _ estimate: Document, tap: PickerPlacement.Tap) {
        switch tap {
        case .finalizeAndAcceptFirst:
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
        case .reopenInvoiceDraft(let invoiceID):
            app.router.open(invoiceID)
        case .askAlreadyInvoiced(let invoiceID, let number):
            // The same invoice the placement chose: the newest live one (NEW-04).
            guard let estimateNumber = snapshot.number, let invoice = estimate.existingInvoice else { return }
            let about = InvoiceAgainQuestion(
                ExistingInvoice(invoice), customerName: estimate.customerName, today: app.now, calendar: app.calendar)
            question = Question(
                estimateID: snapshot.id, estimateNumber: estimateNumber,
                reason: .hasInvoice(id: invoiceID, number: number, about))
        case .askDeclined:
            guard let estimateNumber = snapshot.number else { return }
            question = Question(estimateID: snapshot.id, estimateNumber: estimateNumber, reason: .declined)
        case .startInvoice:
            start(snapshot.id)
        }
    }

    private func start(_ estimateID: UUID) {
        Task { await app.startInvoice(from: estimateID) }
    }

    private func message(_ question: Question) -> String {
        switch question.reason {
        case .hasInvoice(_, let number, _):
            LifecycleWords.alreadyInvoicedTitle(question.estimateNumber, invoice: number)
        case .declined:
            LifecycleWords.declinedTitle(question.estimateNumber)
        case .draft:
            term == .quote
                ? String(localized: "Finalize and accept this quote?")
                : String(localized: "Finalize and accept this estimate?")
        }
    }

    private func detail(_ question: Question) -> String {
        let number = question.estimateNumber
        let customer: String
        switch question.reason {
        case .hasInvoice(_, let invoice, let about):
            return LifecycleWords.alreadyInvoicedMessage(
                about, invoice: invoice ?? "", today: app.now, calendar: app.calendar, locale: app.locale)
        case .declined:
            return LifecycleWords.declinedMessage(number)
        case .draft(let name):
            customer = name
        }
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

/// Nothing to invoice from (NEW-04, LIST-11, screens 11e and 11f): the same white card and one
/// miniature page as the list's empty states.
private struct PickerEmptyCard: View {
    @Environment(AppModel.self) private var app
    let term: DocumentTerm
    /// Some estimates are already invoiced: Already Invoiced shows below the card.
    let anyInvoiced: Bool

    var body: some View {
        VStack(spacing: 12) {
            DocumentThumbnailView(image: nil, isDraft: true)
                .padding(.bottom, 4)
            Text(anyInvoiced ? term.noneUninvoicedTitle : term.noneYetTitle)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("picker-empty-title")
            Text(anyInvoiced ? term.noneUninvoicedDetail : term.pickerNoneYetDetail)
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .multilineTextAlignment(.center)
            VStack(spacing: 12) {
                Button(term.newTitle) { app.router.startNew(.estimate) }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("picker-new-estimate")
                // The same width as the filled button above it, so the two read as a pair.
                Button {
                    app.router.startNew(.invoice)
                } label: {
                    Text("New Blank Invoice").frame(maxWidth: .infinity)
                }
                .buttonStyle(OutlinedButtonStyle())
                .accessibilityIdentifier("picker-new-blank-invoice")
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 20)
        .background(Palette.card, in: .rect(cornerRadius: 12))
    }
}
