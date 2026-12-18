import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

/// Estimate or Quote (TERM-02, TERM-03, screens 35h and 35i).
struct EstimateOrQuoteView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var asking: Question?

    struct Question: Identifiable {
        let id = UUID()
        var term: DocumentTerm
        var counts: EstimateCounts
    }

    var body: some View {
        Form {
            Section {
                ForEach(DocumentTerm.allCases, id: \.self) { term in
                    ChoiceRow(
                        title: term.choiceTitle, detail: "\(nextNumber(term)) · \(term.totalLabel)",
                        isSelected: profile.documentTerm == term
                    ) { choose(term) }
                }
            } footer: {
                Text(
                    "Names new documents and drafts. Finished documents keep the word and number they were finalized with."
                )
            }
        }
        .settingsScreen(String(localized: "Estimate or Quote"))
        .confirmationDialog(
            asking.map { title($0.term) } ?? "",
            isPresented: Binding(get: { asking != nil }, set: { if !$0 { asking = nil } }),
            titleVisibility: .visible, presenting: asking
        ) { question in
            Button(confirm(question.term)) { Task { await app.update(.term(question.term)) } }
            Button("Cancel", role: .cancel) {}
        } message: { question in
            Text(message(question))
        }
    }

    /// The number the next one would get under each word: the prefix follows the word unless the user set their own.
    private func nextNumber(_ term: DocumentTerm) -> String {
        let prefix = PrefixValidator.estimatePrefix(
            current: profile.estimatePrefix, isDefault: profile.estimatePrefixIsDefault, term: term,
            invoicePrefix: profile.invoicePrefix)
        return DocumentNumber(prefix: prefix, value: profile.nextNumber(for: .estimate)).display
    }

    private func choose(_ term: DocumentTerm) {
        guard term != profile.documentTerm else { return }
        Task {
            // With nothing to rename there is nothing to ask (TERM-03).
            if let counts = await app.estimateCounts(), counts.drafts > 0 || counts.finished > 0 {
                asking = Question(term: term, counts: counts)
            } else {
                await app.update(.term(term))
            }
        }
    }

    private func title(_ term: DocumentTerm) -> String {
        term == .quote ? String(localized: "Call them quotes?") : String(localized: "Call them estimates?")
    }

    private func confirm(_ term: DocumentTerm) -> String {
        term == .quote ? String(localized: "Call Them Quotes") : String(localized: "Call Them Estimates")
    }

    private func message(_ question: Question) -> String {
        let (drafts, finished) = (question.counts.drafts, question.counts.finished)
        let number = nextNumber(question.term)
        let first: String
        // About the finished estimates as they are: their own word and prefix, which a switch
        // never changes (TERM-03, TERM-07), and a plainer sentence when they don't share one.
        let second: String? =
            switch (finished, question.counts.finishedTerm, question.counts.finishedPrefix) {
            case (0, _, _): nil
            case (1, .quote, let prefix?):
                String(localized: "Your finished quote keeps its \(prefix) number and its PDF.")
            case (1, _, let prefix?):
                String(localized: "Your finished estimate keeps its \(prefix) number and its PDF.")
            case (_, .estimate, let prefix?):
                String(localized: "Your \(finished) finished estimates keep \(prefix) numbers and their PDFs.")
            case (_, .quote, let prefix?):
                String(localized: "Your \(finished) finished quotes keep \(prefix) numbers and their PDFs.")
            default: String(localized: "Your \(finished) finished documents keep their numbers and their PDFs.")
            }
        switch question.term {
        case .quote:
            first =
                switch drafts {
                case 0: String(localized: "New quotes will say Quote, numbered from \(number).")
                case 1: String(localized: "New quotes and your draft will say Quote, numbered from \(number).")
                default:
                    String(localized: "New quotes and your \(drafts) drafts will say Quote, numbered from \(number).")
                }
        case .estimate:
            first =
                switch drafts {
                case 0: String(localized: "New estimates will say Estimate, numbered from \(number).")
                case 1: String(localized: "New estimates and your draft will say Estimate, numbered from \(number).")
                default:
                    String(
                        localized: "New estimates and your \(drafts) drafts will say Estimate, numbered from \(number)."
                    )
                }
        }
        return [first, second].compactMap(\.self).joined(separator: " ")
    }
}

/// Labor or Time (TERM-10, TERM-12, screen 35j): switches at once, with no question.
struct LaborOrTimeView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile

    var body: some View {
        let rate = Decimal(85).formatted(.currency(code: profile.currency.identifier).locale(app.locale))
        Form {
            Section {
                ForEach(LaborWord.allCases, id: \.self) { word in
                    let name = LineCategory.labor.title(word)
                    ChoiceRow(
                        title: name, detail: "\(name) · 6 \(LineUnit.hours.shortLabel) × \(rate)",
                        isSelected: profile.laborWord == word
                    ) {
                        guard word != profile.laborWord else { return }
                        Task { await app.update(.laborWord(word)) }
                    }
                }
            } footer: {
                Text(
                    "The name for hours and days of work on your lines. Changes drafts and new documents. Finished documents keep the word they were finalized with."
                )
            }
        }
        .settingsScreen(String(localized: "Labor or Time"))
    }
}

/// Invoices due (SET-03, screen 35d).
struct InvoicesDueView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile

    var body: some View {
        let current = profile.invoiceTerms
        Form {
            Section {
                ForEach(PaymentTerms.choices, id: \.self) { terms in
                    ChoiceRow(title: terms.label, isSelected: current == terms) {
                        Task { await app.update(.invoiceTerms(terms)) }
                    }
                }
                CustomRow(value: PaymentTerms.choices.contains(current) ? nil : current.label, kind: .invoice)
            } footer: {
                Text("You can change the due date while editing an invoice.")
            }
        }
        .settingsScreen(String(localized: "Invoices Due"))
    }
}

/// Estimates valid for (SET-03, screen 35e).
struct EstimatesValidForView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile

    var body: some View {
        let current = profile.estimateValidity
        let term = profile.documentTerm
        Form {
            // The choice that is not a number of days first and Custom last, as Invoices Due reads.
            Section {
                ChoiceRow(title: ValidityPeriod.none.label, isSelected: current == .none) {
                    Task { await app.update(.estimateValidity(.none)) }
                }
                ForEach(ValidityPeriod.choices, id: \.self) { period in
                    ChoiceRow(title: period.label, isSelected: current == period) {
                        Task { await app.update(.estimateValidity(period)) }
                    }
                }
                CustomRow(
                    value: current == .none || ValidityPeriod.choices.contains(current) ? nil : current.label,
                    kind: .estimate)
            } footer: {
                Text("You can change the date while editing \(term.withArticle).")
            }
        }
        .settingsScreen(term.validForTitle)
    }
}

/// The Custom row: it shows the custom number of days when one is in force.
private struct CustomRow: View {
    let value: String?
    let kind: DocumentKind

    var body: some View {
        NavigationLink(value: SettingsRoute.customDays(kind)) {
            LabeledContent("Custom") {
                HStack(spacing: 8) {
                    if let value {
                        Text(value)
                        Image(systemName: "checkmark")
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.accent)
                            .accessibilityHidden(true)
                    }
                }
            }
            .accessibilityElement(children: .combine)
        }
        .accessibilityAddTraits(value == nil ? [] : .isSelected)
        .accessibilityIdentifier("choice-Custom")
    }
}

/// A custom number of days for either default (SET-03).
struct CustomDaysView: View {
    @Environment(AppModel.self) private var app
    let kind: DocumentKind
    let profile: CompanyProfile
    @State private var text = ""
    @FocusState private var focused: Bool

    private static let range = 1...365

    private var days: Int? {
        guard let value = Int(text), Self.range.contains(value) else { return nil }
        return value
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Days") {
                    TextField("Days", text: $text, prompt: Text(verbatim: "45"))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .focused($focused)
                        .accessibilityIdentifier("custom-days")
                        .onChange(of: text) { _, new in
                            let digits = String(new.filter { $0.isASCII && $0.isNumber }.prefix(3))
                            if digits != new { text = digits }
                        }
                }
            } footer: {
                Text(
                    kind == .invoice
                        ? String(localized: "Invoices are due this many days after their date, from 1 to 365.")
                        : profile.documentTerm == .quote
                            ? String(localized: "Quotes are valid for this many days after their date, from 1 to 365.")
                            : String(
                                localized: "Estimates are valid for this many days after their date, from 1 to 365."))
            }
        }
        .settingsScreen(String(localized: "Custom"))
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    guard let days else { return }
                    // Back one screen through the router, which owns this path (TD-10).
                    app.router.settingsPath.removeLast()
                    Task {
                        await app.update(kind == .invoice ? .invoiceTerms(.days(days)) : .estimateValidity(.days(days)))
                    }
                }
                .disabled(days == nil)
            }
        }
        .onAppear {
            let current: Int? =
                switch kind {
                case .invoice: if case .days(let days) = profile.invoiceTerms { days } else { nil }
                case .estimate: if case .days(let days) = profile.estimateValidity { days } else { nil }
                }
            text = current.map(String.init) ?? ""
            focused = true
        }
    }
}

/// Currency (MONEY-03, screen 35f): every currency, A to Z, with the current one pinned on top.
struct CurrencyView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var query = ""

    private struct Entry: Identifiable {
        var code: String
        var name: String
        var symbol: String
        var id: String { code }
    }

    private func entry(_ code: String) -> Entry {
        Entry(
            code: code, name: SettingsWords.currencyName(code, locale: app.locale),
            symbol: SettingsWords.currencySymbol(code, locale: app.locale))
    }

    var body: some View {
        let selected = profile.currency.identifier
        let folded = query.trimmingCharacters(in: .whitespaces)
        let all = Locale.commonISOCurrencyCodes.map(entry)
            .filter {
                folded.isEmpty || $0.name.localizedStandardContains(folded) || $0.code.localizedStandardContains(folded)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        List {
            if folded.isEmpty {
                Section("Selected") { row(entry(selected), selected: true) }
            }
            Section {
                ForEach(all) { row($0, selected: $0.code == selected) }
            } header: {
                Text("All Currencies")
            } footer: {
                Text("Changes apply to new documents. Existing documents keep their currency.")
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search Currencies")
        // The title and the way back stay while searching, as on screen 35f.
        .searchPresentationToolbarBehavior(.avoidHidingContent)
        .settingsScreen(String(localized: "Currency"))
    }

    private func row(_ entry: Entry, selected: Bool) -> some View {
        ChoiceRow(title: entry.name, detail: "\(entry.code) · \(entry.symbol)", isSelected: selected) {
            guard entry.code != profile.currency.identifier else { return }
            Task { await app.update(.currency(CurrencyCode(identifier: entry.code))) }
        }
    }
}

/// Paper size (PDF-02, screen 35g): both pages drawn to scale above the two choices.
struct PaperSizeView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile

    var body: some View {
        Form {
            Section {
                VStack(spacing: 10) {
                    HStack(alignment: .bottom, spacing: 36) {
                        ForEach(PaperSize.allCases, id: \.self) { size in
                            // The pictures choose too, like the rows under them (PDF-02).
                            Button {
                                choose(size)
                            } label: {
                                page(size, selected: profile.paperSize == size)
                            }
                            .buttonStyle(.plain)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel("\(size.label), \(size.dimensions)")
                            .accessibilityAddTraits(profile.paperSize == size ? .isSelected : [])
                            .accessibilityIdentifier("paper-page-\(size.rawValue)")
                        }
                    }
                    Text("Drawn to scale. A4 is slightly narrower and taller.")
                        .font(.footnote)
                        .foregroundStyle(Palette.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            Section {
                ForEach(PaperSize.allCases, id: \.self) { size in
                    ChoiceRow(title: size.label, isSelected: profile.paperSize == size) { choose(size) }
                }
            } footer: {
                Text("Finished documents keep their size.")
            }
        }
        .settingsScreen(String(localized: "Paper Size"))
    }

    private func choose(_ size: PaperSize) {
        guard size != profile.paperSize else { return }
        Task { await app.update(.paperSize(size)) }
    }

    /// One tenth of a point per point of paper, so the two keep their true proportions.
    private func page(_ size: PaperSize, selected: Bool) -> some View {
        let scale = 0.11
        return VStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach([0.75, 0.5, 0.75], id: \.self) { width in
                    Capsule().fill(Palette.separator).frame(
                        width: size.pointSize.width * scale * 0.7 * width, height: 2)
                }
                Spacer()
                Capsule().fill(Palette.separator).frame(width: 22, height: 3).frame(
                    maxWidth: .infinity, alignment: .trailing)
            }
            .padding(7)
            .frame(width: size.pointSize.width * scale, height: size.pointSize.height * scale)
            .background(Palette.paper)
            .overlay(
                Rectangle().strokeBorder(selected ? Palette.accent : Palette.separator, lineWidth: selected ? 2 : 1))
            Text(size.label).font(.footnote).foregroundStyle(Palette.ink)
            Text(size.dimensions).font(.footnote).foregroundStyle(Palette.secondary)
        }
        .contentShape(.rect)
    }
}
