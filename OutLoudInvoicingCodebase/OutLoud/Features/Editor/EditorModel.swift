import Foundation
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

enum ScrollTarget: Hashable {
    case line(UUID)
    case field(PageField)
}

/// The state of one editing session. It holds the draft as plain values, so typing never
/// touches the store; the store is written through `SaveScheduler` (EDIT-13).
@Observable
final class EditorModel {
    let id: UUID
    let kind: DocumentKind
    let number: DocumentNumber?
    let currency: CurrencyCode
    let sourceEstimate: String?
    /// Set on a version draft: the finished version it replaces (LIFE-05).
    let original: VersionOriginal?
    private(set) var taxFromOriginal: DraftTax?
    private let defaultTerms: DraftTerms

    /// Everything committed to the page. A line in the sheet is in `lineDraft` until it is committed.
    var content: DraftContent {
        didSet { if content != oldValue { scheduler.schedule() } }
    }
    var taxSettings: TaxSettings

    /// False until the first save has created the document (NEW-03).
    private(set) var isStored: Bool
    private(set) var openLineID: UUID?
    var lineDraft: LineDraft?
    var newLineDraft: LineDraft?
    /// Add line was tapped on a form with no description (EDIT-15).
    var newLineNeedsDescription = false
    /// Lines just added are tinted, then fade a few seconds after the page is back in view (EDIT-10).
    private(set) var sessionNewLineIDs: Set<UUID> = []
    private var newLineFade: Task<Void, Never>?
    static let newLineTintSeconds = 3
    /// Set by Preview on a document with problem lines; cleared when it previews (VAL-02).
    private(set) var showsProblems = false
    /// What the page should bring into view: a line above the sheet, or a field with its suggestions.
    var scrollTarget: ScrollTarget?

    private(set) var customerSuggestions: [CustomerSuggestion] = []
    private(set) var ownAddresses: [String] = []
    let addressCompleter = AddressCompleter()

    @ObservationIgnored unowned let app: AppModel
    @ObservationIgnored private var lastSaved: DraftContent
    @ObservationIgnored private var changedThisSession = false
    @ObservationIgnored private var chosenCustomer: String?
    @ObservationIgnored private var chosenAddress: String?
    @ObservationIgnored private var customerLookup: Task<Void, Never>?
    @ObservationIgnored private var addressLookup: Task<Void, Never>?
    @ObservationIgnored private var scheduler: SaveScheduler

    init(_ draft: DraftSnapshot, taxSettings: TaxSettings, app: AppModel) {
        id = draft.id
        kind = draft.kind
        number = draft.number
        currency = draft.currency
        sourceEstimate = draft.sourceEstimate
        original = draft.original
        taxFromOriginal = draft.taxFromOriginal
        defaultTerms = draft.defaultTerms
        content = draft.content
        lastSaved = draft.content
        isStored = draft.isStored
        self.taxSettings = taxSettings
        self.app = app
        scheduler = SaveScheduler {}
        scheduler = SaveScheduler { [weak self] in await self?.save() }
    }

    var locale: Locale { app.locale }

    // MARK: Saving

    private func save() async {
        let snapshot = content
        guard snapshot != lastSaved else { return }
        guard let outcome = await app.saveDraft(id: id, kind: kind, content: snapshot) else { return }
        lastSaved = snapshot
        if outcome == .created || outcome == .updated {
            isStored = true
            changedThisSession = true
        }
    }

    private func saveNow() {
        Task { await scheduler.flush() }
    }

    /// The editor is closing or the app is leaving the screen: write what is on the page, and
    /// after a change move the draft to the top of the list, once (EDIT-14, LIST-09).
    func leave() async {
        commitDraft()
        await scheduler.flush()
        guard changedThisSession else { return }
        changedThisSession = false
        await app.finishEditing(id)
    }

    // MARK: Lines and totals

    /// The lines as the page shows them: the line in the sheet reads live from its draft (LINE-05).
    var lines: [DraftLine] {
        guard let openLineID, let lineDraft else { return content.lines }
        let live = lineDraft.values(currency: currency, locale: locale)
        return content.lines.map { $0.id == openLineID ? DraftLine(id: $0.id, values: live) : $0 }
    }

    /// A version draft keeps its original's rate; every other draft follows the setting (TAX-01, LIFE-04).
    var taxRate: Decimal? { taxFromOriginal.map(\.rate) ?? taxSettings.rateForDrafts }
    var taxLabel: String { (taxFromOriginal.map(\.label) ?? taxSettings.label) ?? "" }
    var showsTaxable: Bool { taxRate != nil }

    var totals: Totals {
        Totals.compute(lines.map(\.values), currency: currency, taxRate: taxRate)
    }

    func money(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: currency.identifier).locale(locale))
    }

    func isNew(_ lineID: UUID) -> Bool { sessionNewLineIDs.contains(lineID) }

    var openLineNumber: Int? {
        content.lines.firstIndex { $0.id == openLineID }.map { $0 + 1 }
    }

    // MARK: The line sheet (LINE-01 to LINE-13)

    func openLine(_ lineID: UUID) {
        guard lineID != openLineID else { return }
        commitDraft()
        guard let line = content.lines.first(where: { $0.id == lineID }) else { return }
        lineDraft = LineDraft(line.values, currency: currency, locale: locale)
        openLineID = lineID
        scrollTarget = .line(lineID)
    }

    /// Done, swiping the sheet down, or tapping another line: the draft is written into the line once.
    func commitDraft() {
        guard let openLineID, let lineDraft,
            let index = content.lines.firstIndex(where: { $0.id == openLineID })
        else { return }
        let values = lineDraft.values(currency: currency, locale: locale)
        guard content.lines[index].values != values else { return }
        content.lines[index].values = values
        saveNow()
    }

    func closeLine() {
        commitDraft()
        openLineID = nil
        lineDraft = nil
        fadeNewLines()
    }

    /// Starts the fade once no sheet covers the page, so the user sees the tint before it goes.
    /// A later addition restarts the clock for every line still tinted.
    private func fadeNewLines() {
        guard !sessionNewLineIDs.isEmpty, newLineDraft == nil, lineDraft == nil else { return }
        newLineFade?.cancel()
        newLineFade = Task {
            try? await Task.sleep(for: .seconds(Self.newLineTintSeconds))
            if !Task.isCancelled { sessionNewLineIDs.removeAll() }
        }
    }

    func deleteLine(_ lineID: UUID, undoManager: UndoManager?) {
        closeLine()
        guard let index = content.lines.firstIndex(where: { $0.id == lineID }) else { return }
        let line = content.lines.remove(at: index)
        saveNow()
        app.toast = Toast(message: String(localized: "Line deleted")) { [weak self] in
            self?.restore(line, at: index)
        }
        // Shake and the three-finger gesture undo it too (LINE-09).
        undoManager?.registerUndo(withTarget: self) { model in
            MainActor.assumeIsolated { model.restore(line, at: index) }
        }
    }

    private func restore(_ line: DraftLine, at index: Int) {
        guard !content.lines.contains(where: { $0.id == line.id }) else { return }
        content.lines.insert(line, at: min(index, content.lines.count))
        saveNow()
    }

    func moveLines(from source: IndexSet, to destination: Int) {
        commitDraft()
        content.lines.move(fromOffsets: source, toOffset: destination)
        saveNow()
    }

    /// A copy directly below, tinted as new and opened in the sheet (LINE-13).
    func duplicateOpenLine() {
        commitDraft()
        guard let index = content.lines.firstIndex(where: { $0.id == openLineID }) else { return }
        let copy = DraftLine(values: content.lines[index].values)
        content.lines.insert(copy, at: index + 1)
        sessionNewLineIDs.insert(copy.id)
        saveNow()
        openLine(copy.id)
    }

    /// A sheet's view of its draft. A sheet is still on screen for a moment after its draft is
    /// gone, so this never unwraps: it reads a blank line and drops late writes.
    func binding(_ draft: ReferenceWritableKeyPath<EditorModel, LineDraft?>) -> Binding<LineDraft> {
        Binding(
            get: { [self] in self[keyPath: draft] ?? LineDraft(LineValues(), currency: currency, locale: locale) },
            set: { [self] in if self[keyPath: draft] != nil { self[keyPath: draft] = $0 } })
    }

    // MARK: The new line sheet (EDIT-09, EDIT-15, LINE-07)

    func beginNewLine() {
        closeLine()
        newLineNeedsDescription = false
        // LINE-04: a new line starts on the first category, charged by the hour.
        let blank = LineValues(
            category: .labor, unit: .hours, isTaxable: taxSettings.taxableByDefault.contains(.labor))
        newLineDraft = LineDraft(blank, currency: currency, locale: locale)
    }

    /// Add line and Add + another. False when the form has no description yet.
    @discardableResult
    func addNewLine(keepOpen: Bool) -> Bool {
        guard let draft = newLineDraft else { return false }
        let values = draft.values(currency: currency, locale: locale)
        guard !values.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            newLineNeedsDescription = true
            return false
        }
        let line = DraftLine(values: values)
        content.lines.append(line)
        sessionNewLineIDs.insert(line.id)
        newLineNeedsDescription = false
        newLineDraft = keepOpen ? LineDraft(values.nextLineTemplate, currency: currency, locale: locale) : nil
        if !keepOpen { scrollTarget = .line(line.id) }
        saveNow()
        fadeNewLines()
        return true
    }

    func cancelNewLine() {
        newLineDraft = nil
        newLineNeedsDescription = false
        fadeNewLines()
    }

    /// The total the document would have with the form's line added (EDIT-15).
    var totalWithNewLine: Totals {
        var values = content.lines.map(\.values)
        if let newLineDraft { values.append(newLineDraft.values(currency: currency, locale: locale)) }
        return Totals.compute(values, currency: currency, taxRate: taxRate)
    }

    // MARK: Validation (VAL-01, VAL-02)

    /// Problem lines by id, read live so a mark goes as soon as its line is fixed.
    var problems: [UUID: [ValidationIssue]] {
        guard showsProblems else { return [:] }
        var found: [UUID: [ValidationIssue]] = [:]
        for line in lines {
            let issues = LineValidator.issues(for: line.values, currency: currency)
            if !issues.isEmpty { found[line.id] = issues }
        }
        return found
    }

    var totalIsTooLarge: Bool { showsProblems && totals.total.exceedsMaximum }

    /// Opens the preview, or marks what stops it and opens the first problem line.
    func preview() async {
        closeLine()
        let issues = LineValidator.documentIssues(content.lines.map(\.values), currency: currency, taxRate: taxRate)
        guard !issues.hasNoLines else { return }
        if let first = issues.firstProblemLine {
            showsProblems = true
            openLine(content.lines[first].id)
            return
        }
        showsProblems = issues.totalTooLarge
        guard !issues.totalTooLarge else { return }
        await scheduler.flush()
        guard isStored else { return }
        app.router.showPreview(of: id)
    }

    // MARK: A version draft's tax (LIFE-04, screen 14d)

    /// Set while a version draft's tax differs from the setting: what the page says, and the
    /// action that moves this draft to the current setting.
    var currentTaxOffer: (note: String, action: String)? {
        guard let original = taxFromOriginal else { return nil }
        let current = taxSettings.rateForDrafts
        guard original.rate != current else { return nil }
        func percent(_ rate: Decimal) -> String {
            (rate / 100).formatted(.percent.precision(.fractionLength(0...3)).locale(locale))
        }
        switch (original.rate, current) {
        case (let was?, let now?):
            return (
                String(localized: "Tax rate from the original, \(percent(was))."),
                String(localized: "Use \(percent(now))")
            )
        case (let was?, nil):
            return (String(localized: "Tax rate from the original, \(percent(was))."), String(localized: "Remove Tax"))
        case (nil, let now?):
            return (
                String(localized: "No tax, as on the original."),
                String(localized: "Add \(taxSettings.label) (\(percent(now)))")
            )
        case (nil, nil): return nil
        }
    }

    func useCurrentTax() async {
        await scheduler.flush()
        if await app.useCurrentTax(for: id) { taxFromOriginal = nil }
    }

    // MARK: The end date (DATE-02, DATE-04)

    var followsTerms: Bool { content.endDate == .followsTerms }

    /// The due or valid-until date as it would be finalized today. nil is Due on receipt or No end date.
    var endDate: Date? {
        switch content.endDate {
        case .picked(let date): date
        case .followsTerms: Self.date(for: content.terms, from: app.now, calendar: app.calendar)
        }
    }

    /// Where the calendar opens when the document has no end date.
    var calendarDate: Date {
        endDate ?? Self.date(for: defaultTerms, from: app.now, calendar: app.calendar) ?? app.now
    }

    var termsDays: Int? { content.terms.days }
    var defaultDays: Int? { defaultTerms.days }

    func pickEndDate(_ date: Date?) {
        content.endDate = .picked(date)
    }

    func resetEndDate() {
        content.terms = defaultTerms
        content.endDate = .followsTerms
    }

    private static func date(for terms: DraftTerms, from today: Date, calendar: Calendar) -> Date? {
        switch terms {
        case .invoice(let terms): EndDateResolver.dueDate(issueDate: today, terms: terms, calendar: calendar)
        case .estimate(let period): EndDateResolver.validUntil(issueDate: today, period: period, calendar: calendar)
        }
    }

    // MARK: Customer and address (EDIT-03 to EDIT-05)

    func customerNameChanged() {
        customerLookup?.cancel()
        let text = content.customerName
        guard text != chosenCustomer else {
            customerSuggestions = []
            return
        }
        chosenCustomer = nil
        customerLookup = Task {
            let found = await app.customerSuggestions(matching: text, excluding: id)
            if !Task.isCancelled { customerSuggestions = found }
        }
    }

    /// Fills the name, and the phone and email only where the user has typed none. Never the
    /// address: each job may be somewhere different.
    func fillCustomer(name: String, phone: String, email: String) {
        chosenCustomer = name
        customerSuggestions = []
        content.customerName = name
        if content.customerPhone.trimmingCharacters(in: .whitespaces).isEmpty, !phone.isEmpty {
            content.customerPhone = formattedPhone(phone)
        }
        if content.customerEmail.trimmingCharacters(in: .whitespaces).isEmpty, !email.isEmpty {
            content.customerEmail = email
        }
    }

    func formattedPhone(_ text: String) -> String {
        PhoneFormatter.format(text, region: locale.region?.identifier)
    }

    func addressChanged() {
        addressLookup?.cancel()
        let text = content.address
        guard text != chosenAddress else {
            clearAddressSuggestions()
            return
        }
        chosenAddress = nil
        addressCompleter.update(text)
        addressLookup = Task {
            let found = await app.addressSuggestions(matching: text, excluding: id)
            if !Task.isCancelled { ownAddresses = found }
        }
    }

    func chooseAddress(_ address: String) {
        chosenAddress = address
        content.address = address
        clearAddressSuggestions()
    }

    func clearAddressSuggestions() {
        addressLookup?.cancel()
        ownAddresses = []
        addressCompleter.clear()
    }

    /// The user's own addresses first, then Apple's, without repeating one (EDIT-05). Four at
    /// most, so the list stays above the keyboard.
    var addressSuggestions: [AddressSuggestion] {
        let own = ownAddresses.map { AddressSuggestion(title: $0, subtitle: "") }
        let known = Set(ownAddresses.map { $0.lowercased() })
        let found = addressCompleter.suggestions.filter { !known.contains($0.address.lowercased()) }
        return Array((own + found).prefix(4))
    }

    /// The collapsed Job details row: the filled-in fields on one line (EDIT-04).
    var jobSummary: String {
        [content.jobName, content.address, content.customerPhone, content.customerEmail]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }
}
