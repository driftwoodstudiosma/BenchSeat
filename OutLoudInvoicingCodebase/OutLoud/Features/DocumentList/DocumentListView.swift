import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Home (LIST-01): Owed to you, the type filters, the documents, search and New.
struct DocumentListView: View {
    @Environment(AppModel.self) private var app
    @AppStorage("listFilter") private var storedFilter = ListFilter.all.rawValue
    @Query private var profiles: [CompanyProfile]
    @Query(DocumentQueries.owed()) private var owed: [Document]
    @Query(DocumentListView.anyInvoice) private var finishedInvoices: [Document]

    @State private var query = ""
    /// The temporary narrowing to what is owed (LIST-06). Not remembered between launches.
    @State private var showsOwedOnly = false
    @State private var showsOtherCurrencies = false
    @State private var headerIsOffScreen = false

    private static var anyInvoice: FetchDescriptor<Document> {
        var descriptor = DocumentQueries.list(filter: .invoices)
        descriptor.fetchLimit = 1
        return descriptor
    }

    private var filter: ListFilter { ListFilter(rawValue: storedFilter) ?? .all }
    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    private var summary: OwedSummary {
        OwedSummary(
            rows: owed.map { invoice in
                let status = StatusCalculator.status(for: invoice.statusInput, today: app.now, calendar: app.calendar)
                let isOverdue = if case .overdue = status { true } else { false }
                return (invoice.currency, invoice.totalAmount, isOverdue)
            },
            profileCurrency: profiles.first?.currency ?? .usd)
    }

    var body: some View {
        @Bindable var router = app.router
        let summary = summary
        List(selection: $router.selection) {
            OwedHeader(
                summary: summary, hasFinishedInvoices: !finishedInvoices.isEmpty, locale: app.locale,
                showsOthers: $showsOtherCurrencies
            ) {
                showsOwedOnly.toggle()
                if showsOwedOnly { storedFilter = ListFilter.invoices.rawValue }
            }
            .plainListRow()

            filterPicker
                .padding(.top, 16)
                .padding(.bottom, 10)
                .plainListRow()

            DocumentRows(
                filter: filter, query: query, owedOnly: showsOwedOnly, term: term,
                showAll: { showsOwedOnly = false })
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .navigationTitle("Documents")
        .navigationSubtitle(headerIsOffScreen ? foldedSummary(summary) : "")
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > 96
        } action: { _, isOff in
            headerIsOffScreen = isOff
        }
        .searchable(text: $query, prompt: "Search")
        .toolbar {
            DefaultToolbarItem(kind: .search, placement: .bottomBar)
            ToolbarSpacer(.flexible, placement: .bottomBar)
            ToolbarItem(placement: .bottomBar) {
                Button {
                    app.router.sheet = .newDocument
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("New")
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.card)
                    .padding(.horizontal, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
                .keyboardShortcut("n")
            }
        }
        .onAppear { showsOtherCurrencies = false }
    }

    private var filterPicker: some View {
        Picker("Show", selection: filterBinding) {
            Text("All").tag(ListFilter.all)
            Text(term.pluralTitle).tag(ListFilter.estimates)
            Text("Invoices").tag(ListFilter.invoices)
            Text("Drafts").tag(ListFilter.drafts)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }

    /// Choosing any filter leaves the owed view.
    private var filterBinding: Binding<ListFilter> {
        Binding(
            get: { filter },
            set: {
                storedFilter = $0.rawValue
                showsOwedOnly = false
            })
    }

    /// The header as it reads in the navigation bar once it has scrolled away: the main currency only.
    private func foldedSummary(_ summary: OwedSummary) -> String {
        let total = OwedHeader.total(summary.main, fallback: profiles.first?.currency ?? .usd, locale: app.locale)
        guard let main = summary.main, main.overdueCount > 0 else { return String(localized: "Owed to you \(total)") }
        return String(localized: "Owed to you \(total) · \(main.overdueCount) overdue")
    }
}

/// The rows for one filter and search. A separate view so the query is rebuilt when either changes.
private struct DocumentRows: View {
    @Environment(AppModel.self) private var app
    @Query private var documents: [Document]

    let filter: ListFilter
    let query: String
    let owedOnly: Bool
    let term: DocumentTerm
    let showAll: () -> Void

    init(filter: ListFilter, query: String, owedOnly: Bool, term: DocumentTerm, showAll: @escaping () -> Void) {
        self.filter = filter
        self.query = query
        self.owedOnly = owedOnly
        self.term = term
        self.showAll = showAll
        _documents = Query(owedOnly ? DocumentQueries.owed() : DocumentQueries.list(filter: filter, query: query))
    }

    private var visible: [Document] {
        guard owedOnly else { return DocumentQueries.primaryMatchesFirst(documents, query: query) }
        let folded = Search.fold(query)
        return folded.isEmpty ? documents : documents.filter { $0.searchText.contains(folded) }
    }

    var body: some View {
        let visible = visible
        if owedOnly {
            HStack {
                Text("Showing \(visible.count) unpaid")
                    .foregroundStyle(Palette.secondary)
                Spacer()
                Button("Show all", action: showAll)
                    .fontWeight(.semibold)
                    .buttonStyle(.borderless)
                    .foregroundStyle(Palette.accent)
            }
            .font(.subheadline)
            .frame(minHeight: 44)
            .plainListRow()
        }

        ForEach(visible) { document in
            let snapshot = RowSnapshot(
                document, term: term, today: app.now, calendar: app.calendar, locale: app.locale, query: query)
            DocumentRowView(snapshot: snapshot) { app.router.open(snapshot.id) }
                .tag(DetailRoute.document(snapshot.id))
                .contentShape(.contextMenuPreview, .rect(cornerRadius: 12))
                .contextMenu { RowMenu(snapshot: snapshot) }
                .documentCardRow()
        }

        if visible.isEmpty {
            emptyState.plainListRow()
        } else if filter == .drafts, !owedOnly {
            Text("Drafts get a number when you finalize them.")
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .plainListRow()
        }
    }

    @ViewBuilder private var emptyState: some View {
        if !Search.fold(query).isEmpty {
            EmptyStateText(
                title: String(localized: "No documents match \"\(query)\""),
                detail: String(localized: "Try the customer's name or street address."))
        } else if filter == .drafts {
            EmptyStateText(
                title: String(localized: "No drafts"),
                detail: term == .estimate
                    ? String(localized: "Estimates and invoices you start but don't finish appear here.")
                    : String(localized: "Quotes and invoices you start but don't finish appear here."))
        } else if filter == .all {
            FirstLaunchState(term: term)
        }
    }
}

/// The long-press menu (LIST-10). Each action is offered only when the state allows it.
/// Share, Replace with new version, Delete and Void arrive with the screens they need (M4 to M6).
private struct RowMenu: View {
    @Environment(AppModel.self) private var app
    let snapshot: RowSnapshot

    private func can(_ transition: Transition) -> Bool {
        StateMachine.canApply(transition, kind: snapshot.kind, state: snapshot.state)
    }

    private func act(_ transition: Transition, _ message: String?) {
        Task { await app.apply(transition, to: snapshot.id, message: message) }
    }

    var body: some View {
        let number = snapshot.number ?? ""
        if can(.markPaid) {
            Button("Mark paid", systemImage: "checkmark") {
                act(.markPaid, String(localized: "\(number) marked paid"))
            }
        }
        if can(.markUnpaid) {
            Button("Mark unpaid", systemImage: "arrow.uturn.backward") {
                act(.markUnpaid, String(localized: "\(number) marked unpaid"))
            }
        }
        if snapshot.kind == .estimate, snapshot.state.isFinalized, snapshot.state != .replaced {
            Button("Start invoice", systemImage: "doc.text") {
                Task { await app.startInvoice(from: snapshot.id) }
            }
        }
        Section {
            if can(.markAccepted) {
                Button("Mark accepted", systemImage: "checkmark") {
                    act(.markAccepted, String(localized: "\(number) marked accepted"))
                }
            }
            if can(.markDeclined) {
                Button("Mark declined", systemImage: "xmark") {
                    act(.markDeclined, String(localized: "\(number) marked declined"))
                }
            }
            if can(.reopen) {
                Button("Mark Open again", systemImage: "arrow.uturn.backward") { act(.reopen, nil) }
            }
        }
        Section {
            Button("Duplicate", systemImage: "square.on.square") {
                let message =
                    snapshot.number.map { String(localized: "Copied from \($0)") }
                    ?? String(localized: "Copied from draft")
                Task { await app.duplicate(snapshot.id, message: message) }
            }
        }
    }
}

private struct EmptyStateText: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.ink)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

/// First launch (LIST-11, screen 03): one line, the two ways to start and the sample.
private struct FirstLaunchState: View {
    @Environment(AppModel.self) private var app
    let term: DocumentTerm

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                DocumentThumbnailView(image: nil, isDraft: true)
                DocumentThumbnailView(image: nil, isDraft: true)
            }
            .padding(.bottom, 4)
            Text("No documents yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.ink)
            Text(
                term == .estimate
                    ? "Start with an estimate, or create an invoice for work you've already done."
                    : "Start with a quote, or create an invoice for work you've already done."
            )
            .font(.subheadline)
            .foregroundStyle(Palette.secondary)
            .multilineTextAlignment(.center)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { startButtons }
                VStack(spacing: 12) { startButtons }
            }
            .padding(.top, 8)
            Button(term.viewSample) { app.router.sheet = .sampleEstimate }
                .fontWeight(.semibold)
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 20)
        .background(Palette.card, in: .rect(cornerRadius: 12))
        .padding(.horizontal, -4)
    }

    @ViewBuilder private var startButtons: some View {
        Button(term.newTitle) { app.router.startNew(.estimate) }
            .buttonStyle(OutlinedButtonStyle())
        Button("New invoice") { app.router.startNew(.invoice) }
            .buttonStyle(OutlinedButtonStyle())
    }
}
