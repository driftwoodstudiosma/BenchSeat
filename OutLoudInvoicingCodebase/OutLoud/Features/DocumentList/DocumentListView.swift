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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private static let topRow = "list-top"
    @State private var scroller = ListScroller()
    @State private var bubble = TopBubbleTracker()
    @State private var isOnScreen = false
    @FocusState private var searchFocused: Bool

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
        ScrollViewReader { proxy in
            list(summary, selection: $router.selection)
                .toolbar {
                    // Settings only while the header is open, so the gear never follows the user down
                    // the list (SET-05). Top is the bubble over the list (LIST-13); the bar's leading
                    // side stays empty.
                    if !headerIsOffScreen {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Settings", systemImage: "gearshape") { app.router.openSettings() }
                                .accessibilityIdentifier("settings-button")
                        }
                    }
                }
                .overlay(alignment: .bottom) {
                    TopBubbleButton(
                        tracker: bubble,
                        listOnScreen: isOnScreen && app.router.sheet == nil,
                        keyboardUp: searchFocused
                    ) {
                        scrollToTop(proxy)
                    }
                }
        }
    }

    /// Only scrolls: the filter, the search text and the owed view stay as they are (LIST-13).
    private func scrollToTop(_ proxy: ScrollViewProxy) {
        if scroller.scrollToTop(animated: !reduceMotion) {
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                scroller.settleAtTop()
            }
            return
        }
        if reduceMotion {
            proxy.scrollTo(Self.topRow, anchor: .top)
        } else {
            withAnimation { proxy.scrollTo(Self.topRow, anchor: .top) }
        }
    }

    private func list(_ summary: OwedSummary, selection: Binding<DetailRoute?>) -> some View {
        List(selection: selection) {
            OwedHeader(
                summary: summary, hasFinishedInvoices: !finishedInvoices.isEmpty, locale: app.locale,
                showsOthers: $showsOtherCurrencies
            ) {
                showsOwedOnly.toggle()
                if showsOwedOnly { storedFilter = ListFilter.invoices.rawValue }
            }
            .background { ScrollViewFinder(scroller: scroller) }
            .plainListRow()
            .id(Self.topRow)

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
        // The search field is iOS's own glass, which the app cannot outline. A hard edge puts it
        // on a solid band instead of white on the pale page (LIST-08, VIS-04).
        .scrollEdgeEffectStyle(.hard, for: .bottom)
        // The system's large title: the document is the product, so the screen says Documents.
        // Scrolled, it stays Documents and its menu changes the filter from anywhere in the list;
        // the filter and what is owed move to the subtitle (LIST-06, LIST-07).
        .navigationTitle("Documents")
        .navigationBarTitleDisplayMode(.large)
        .toolbarTitleMenu {
            Picker("Filter", selection: menuBinding) { filterChoices }
        }
        .navigationSubtitle(headerIsOffScreen ? foldedSummary(summary) : Text(verbatim: ""))
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > TopBubble.foldedOffset
        } action: { _, isOff in
            headerIsOffScreen = isOff
        }
        .onScrollGeometryChange(for: ListPosition.self) { geometry in
            let top = geometry.contentInsets.top
            return ListPosition(
                offset: geometry.contentOffset.y + top,
                end: geometry.contentSize.height + top + geometry.contentInsets.bottom - geometry.containerSize.height)
        } action: { _, position in
            bubble.scrolled(to: position.offset, end: position.end)
        }
        .onScrollPhaseChange { _, phase in
            switch phase {
            case .idle: bubble.motionChanged(.resting)
            case .tracking, .interacting: bubble.motionChanged(.touched)
            default: bubble.motionChanged(.moving)
            }
        }
        .onAppear { isOnScreen = true }
        .onDisappear { isOnScreen = false }
        .searchable(text: $query, prompt: "Search")
        .searchFocused($searchFocused)
        .toolbar {
            DefaultToolbarItem(kind: .search, placement: .bottomBar)
            ToolbarSpacer(.flexible, placement: .bottomBar)
            ToolbarItem(placement: .bottomBar) {
                Button {
                    app.router.sheet = .newDocument
                } label: {
                    BarLabel("New", systemImage: "plus")
                }
                .barMainAction()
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

    /// The title menu's items: the segments' order, with All named in full as the title names it.
    @ViewBuilder private var filterChoices: some View {
        ForEach(ListFilter.allCases, id: \.self) { choice in
            Text(choice.title(owedOnly: false).words(term)).tag(choice)
        }
    }

    /// The same state as the segments; the owed view checks Invoices, and any choice leaves it.
    private var menuBinding: Binding<ListFilter> {
        Binding(
            get: { filter.checked(owedOnly: showsOwedOnly) },
            set: { filterBinding.wrappedValue = $0 })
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

    /// The bar's subtitle once the header has scrolled away: the filter when one is chosen, then
    /// what is owed in the main currency, with only overdue in color. Nothing owed, no owed part
    /// (LIST-06, LIST-07).
    private func foldedSummary(_ summary: OwedSummary) -> Text {
        let onAll = filter == .all && !showsOwedOnly
        let name = filter.title(owedOnly: showsOwedOnly).words(term)
        guard let main = summary.main else { return Text(verbatim: onAll ? "" : name) }
        let total = OwedHeader.total(main, fallback: profiles.first?.currency ?? .usd, locale: app.locale)
        let owed = onAll ? Text("Owed to you \(total)") : Text("\(name) · Owed \(total)")
        guard main.overdueCount > 0 else { return owed }
        let overdue = Text("\(main.overdueCount) overdue").foregroundStyle(Palette.overdue)
        return Text("\(owed) · \(overdue)")
    }
}

/// Where the list is, in points from its top, and where its last screenful starts (LIST-13).
private struct ListPosition: Equatable {
    var offset: Double
    var end: Double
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
                Button("Show All", action: showAll)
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
            // A draft is never sent, so its row has no Share, only Share's room (LIST-10).
            DocumentRowView(
                snapshot: snapshot,
                trailing: snapshot.isDraft ? .reserved : .share { Task { await app.share(snapshot.id) } }
            )
            .tag(DetailRoute.document(snapshot.id))
            .contentShape(.contextMenuPreview, .rect(cornerRadius: 12))
            .contextMenu { DocumentMenu(snapshot: snapshot, place: .row) }
            .documentCardRow()
        }

        if visible.isEmpty {
            emptyState.plainListRow()
        }
    }

    @ViewBuilder private var emptyState: some View {
        if !Search.fold(query).isEmpty {
            EmptyStateText(
                title: String(localized: "No documents match \"\(query)\""),
                detail: String(localized: "Try the customer's name or street address."))
        } else if filter == .drafts {
            StartCard(term: term, scope: .drafts)
        } else if filter == .all {
            StartCard(term: term, scope: .all)
        } else if filter == .estimates {
            StartCard(term: term, scope: .estimates)
        } else if filter == .invoices, !owedOnly {
            StartCard(term: term, scope: .invoices)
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

/// Nothing to list yet (LIST-11, screen 03): the same card on every filter,
/// with the ways to start that belong to that filter.
private struct StartCard: View {
    enum Scope { case all, estimates, invoices, drafts }

    @Environment(AppModel.self) private var app
    let term: DocumentTerm
    let scope: Scope

    var body: some View {
        VStack(spacing: 12) {
            // One miniature page on every card (LIST-11, owner, December 15).
            DocumentThumbnailView(image: nil, isDraft: true)
                .padding(.bottom, 4)
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Palette.ink)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .multilineTextAlignment(.center)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { startButtons }
                VStack(spacing: 12) { startButtons }
            }
            .padding(.top, 8)
            // The Estimates card shows the sample estimate, first launch and Invoices the invoice.
            // Drafts has none: someone with no drafts has already begun (owner, December 16).
            if scope != .drafts {
                let showsInvoice = scope != .estimates
                Button(showsInvoice ? String(localized: "View Sample Invoice") : term.viewSample) {
                    app.router.sheet = .sample(showsInvoice ? .invoice : .estimate)
                }
                .fontWeight(.semibold)
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 20)
        .background(Palette.card, in: .rect(cornerRadius: 12))
        .padding(.horizontal, -4)
    }

    private var title: String {
        switch scope {
        case .all: String(localized: "No documents yet")
        case .estimates: term.noneYetTitle
        case .invoices: String(localized: "No invoices yet")
        case .drafts: String(localized: "No drafts")
        }
    }

    private var detail: String {
        switch scope {
        case .all:
            term == .estimate
                ? String(localized: "Start with an estimate, or create an invoice for work you've already done.")
                : String(localized: "Start with a quote, or create an invoice for work you've already done.")
        case .estimates: term.noneYetDetail
        case .invoices: String(localized: "Invoices appear here.")
        case .drafts:
            term == .estimate
                ? String(localized: "Estimates and invoices you start but don't finish appear here.")
                : String(localized: "Quotes and invoices you start but don't finish appear here.")
        }
    }

    @ViewBuilder private var startButtons: some View {
        if scope != .invoices {
            Button(term.newTitle) { app.router.startNew(.estimate) }
                .buttonStyle(OutlinedButtonStyle())
                .accessibilityIdentifier(scope == .estimates ? "empty-new-estimate" : "")
        }
        if scope != .estimates {
            Button("New Invoice") { app.router.startNew(.invoice) }
                .buttonStyle(OutlinedButtonStyle())
                .accessibilityIdentifier(scope == .invoices ? "empty-new-invoice" : "")
        }
    }
}
