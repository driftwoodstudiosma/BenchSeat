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
    /// A version draft's word, which a switch in Settings doesn't change (TERM-05).
    let fixedTerm: DocumentTerm?
    /// The estimate this invoice came from, as accepted, until the draft has chosen its tax.
    private(set) var sourceFacts: SourceEstimateFacts?
    /// That estimate's newer finalized version, when it has one.
    let newerSourceVersion: Int?
    /// A version draft whose business details differ from the ones its original printed.
    let businessDetailsChanged: Bool
    /// True once the store said this is no longer a draft: nothing typed after that is kept.
    private(set) var isClosed = false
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
    /// Set while the open line is a new row: on the page, but not in `content` until it has
    /// something in it (EDIT-09, LINE-08).
    private(set) var newLineID: UUID?
    /// Where the new row sits, and is inserted when it is committed.
    private var newLineIndex = 0
    /// What Add Line Item starts from: the last line added in this session (LINE-07).
    private var lastAddedTemplate: LineValues?
    /// Lines just added: tinted until the sheet lets go of them, then fading (EDIT-10).
    private(set) var sessionNewLineIDs: Set<UUID> = []
    /// The ones letting go of their tint now.
    private(set) var fadingLineIDs: Set<UUID> = []
    /// Set by the editor, so a line knows how to let go when the sheet closes.
    @ObservationIgnored var reduceMotion = false
    /// Rows on screen, as the page reports them: a fade waits for its row to be seen (EDIT-10).
    @ObservationIgnored private var visibleLineIDs: Set<UUID> = []
    @ObservationIgnored private var waitingToFade: Set<UUID> = []
    @ObservationIgnored private var fades: [UUID: Task<Void, Never>] = [:]
    private var newLineFade: Task<Void, Never>?
    /// The new line the sheet last closed on, for the scroll, haptic and announcement (EDIT-10).
    private(set) var addedLine: AddedLine?
    /// Set by Preview on a document with problem lines; cleared when it previews (VAL-02).
    private(set) var showsProblems = false
    /// What the page should bring into view: a line above the sheet, or a field with its suggestions.
    var scrollTarget: ScrollTarget?

    private(set) var customerSuggestions: [CustomerSuggestion] = []
    private(set) var ownAddresses: [String] = []
    /// Offered while the Address field is empty and has the cursor (EDIT-05).
    private(set) var recentAddresses: [RecentAddress] = []
    /// The buttons over the keyboard while Customer Email has no @ (EDIT-16).
    private(set) var emailDomains = EmailDomains.defaults
    let addressCompleter = AddressCompleter()

    @ObservationIgnored unowned let app: AppModel
    @ObservationIgnored private var lastSaved: DraftContent
    @ObservationIgnored private var changedThisSession = false
    @ObservationIgnored private var chosenCustomer: String?
    @ObservationIgnored private var chosenAddress: String?
    @ObservationIgnored private var customerLookup: Task<Void, Never>?
    @ObservationIgnored private var addressLookup: Task<Void, Never>?
    @ObservationIgnored private var addressHasFocus = false
    @ObservationIgnored private var scheduler: SaveScheduler

    init(_ draft: DraftSnapshot, taxSettings: TaxSettings, app: AppModel) {
        id = draft.id
        kind = draft.kind
        number = draft.number
        currency = draft.currency
        sourceEstimate = draft.sourceEstimate
        original = draft.original
        fixedTerm = draft.fixedTerm
        taxFromOriginal = draft.taxFromOriginal
        sourceFacts = draft.sourceEstimateFacts
        newerSourceVersion = draft.newerSourceVersion
        businessDetailsChanged = draft.businessDetailsChanged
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
        guard !isClosed, snapshot != lastSaved else { return }
        guard let outcome = await app.saveDraft(id: id, kind: kind, content: snapshot) else { return }
        lastSaved = snapshot
        if outcome == .noLongerDraft {
            // Finalized or deleted somewhere else: typing on would be written nowhere.
            isClosed = true
            lineDraft = nil
            await app.editorLostItsDraft(id)
            return
        }
        if outcome == .created || outcome == .updated {
            isStored = true
            changedThisSession = true
        }
    }

    /// A field stops taking text at its limit, with no message. Called after the text changed,
    /// never from the field's own setter, so the field shows the shortened text.
    func contentChanged(from old: DraftContent) {
        let kept = content.limitedAsTyped
        if kept != content { content = kept }
        if content.customerName != old.customerName { customerNameChanged() }
        if content.address != old.address { addressChanged() }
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

    /// The lines as the page shows them: the line in the sheet reads live from its draft, and a
    /// new row shows in its place before it is committed (LINE-05, EDIT-09).
    var lines: [DraftLine] {
        var all = content.lines
        if let newLineID {
            all.insert(DraftLine(id: newLineID, values: LineValues()), at: min(newLineIndex, all.count))
        }
        guard let openLineID, let lineDraft else { return all }
        let live = lineDraft.values(currency: currency, locale: locale)
        return all.map { $0.id == openLineID ? DraftLine(id: $0.id, values: live) : $0 }
    }

    /// A version draft keeps its original's rate; every other draft follows the setting (TAX-01, LIFE-04).
    var taxRate: Decimal? { taxFromOriginal.map(\.rate) ?? taxSettings.rateForDrafts }
    var taxLabel: String { (taxFromOriginal.map(\.label) ?? taxSettings.labelForDrafts) ?? "" }
    var showsTaxable: Bool { taxRate != nil }

    var totals: Totals {
        Totals.compute(lines.map(\.values), currency: currency, taxRate: taxRate)
    }

    func money(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: currency.identifier).locale(locale))
    }

    /// A unit price keeps the decimals it was typed with, so it multiplies out to the amount
    /// beside it, as the PDF prints it (ENG-03).
    func rate(_ price: Decimal) -> String {
        RateFormatter.string(price, currency: currency, locale: locale)
    }

    func isNew(_ lineID: UUID) -> Bool { sessionNewLineIDs.contains(lineID) }
    func isFading(_ lineID: UUID) -> Bool { fadingLineIDs.contains(lineID) }

    var openLineNumber: Int? {
        lines.firstIndex { $0.id == openLineID }.map { $0 + 1 }
    }

    var openLineIsNew: Bool { openLineID != nil && openLineID == newLineID }

    /// The open line has everything the page's Needs… note asks for (LINE-02, VAL-04).
    var openLineIsComplete: Bool { lineDraft?.isComplete(currency: currency, locale: locale) ?? false }

    /// The sheet covers the page's total band, so its header carries the total; with one line on
    /// the page the total would only repeat the line amount (LINE-02). A new row counts: it is
    /// on the page.
    var showsDocumentTotalInSheet: Bool { openLineID != nil && lines.count > 1 }

    // MARK: The line sheet (LINE-01 to LINE-13)

    func openLine(_ lineID: UUID) {
        guard lineID != openLineID else { return }
        commitDraft()
        guard let line = content.lines.first(where: { $0.id == lineID }) else { return }
        lineDraft = LineDraft(line.values, currency: currency, locale: locale)
        openLineID = lineID
        scrollTarget = .line(lineID)
    }

    /// Swiping the sheet down, the checkmark, tapping the page, tapping another line or Add Another Line: the
    /// draft is written into the line once (EDIT-13). A new row with nothing in it is dropped.
    func commitDraft() {
        guard let openLineID, let lineDraft else { return }
        let values = lineDraft.values(currency: currency, locale: locale)
        if openLineID == newLineID {
            newLineID = nil
            guard !values.isCompletelyEmpty else { return }
            content.lines.insert(DraftLine(id: openLineID, values: values), at: min(newLineIndex, content.lines.count))
            sessionNewLineIDs.insert(openLineID)
            lastAddedTemplate = values.nextLineTemplate
            saveNow()
            return
        }
        guard let index = content.lines.firstIndex(where: { $0.id == openLineID }),
            content.lines[index].values != values
        else { return }
        content.lines[index].values = values
        saveNow()
    }

    func closeLine() {
        let closing = openLineID
        addedLine = nil
        commitDraft()
        openLineID = nil
        lineDraft = nil
        if let closing, sessionNewLineIDs.contains(closing),
            let index = content.lines.firstIndex(where: { $0.id == closing })
        {
            addedLine = AddedLine(id: closing, number: index + 1, amount: content.lines[index].values)
            letGo(closing)
        }
    }

    /// The sheet is leaving this line. A complete one starts to fade, at once if its row is on
    /// screen; an unfinished one shows its ochre straight away, with no blue first (EDIT-10, VAL-04).
    private func letGo(_ lineID: UUID) {
        guard sessionNewLineIDs.contains(lineID), let line = content.lines.first(where: { $0.id == lineID })
        else { return }
        let unfinished = unfinishedNote(line.values) != nil || !(problems[lineID] ?? []).isEmpty
        switch NewLineTint.marker(unfinished: unfinished) {
        case .unfinished: sessionNewLineIDs.remove(lineID)
        case .new: if visibleLineIDs.contains(lineID) { startFade(lineID) } else { waitingToFade.insert(lineID) }
        }
    }

    private func startFade(_ lineID: UUID) {
        waitingToFade.remove(lineID)
        guard fades[lineID] == nil, sessionNewLineIDs.contains(lineID) else { return }
        // With Reduce Motion the tint stays, then goes at once.
        if !reduceMotion { fadingLineIDs.insert(lineID) }
        fades[lineID] = Task {
            try? await Task.sleep(for: .seconds(NewLineTint.plainAfter(reduceMotion: reduceMotion)))
            guard !Task.isCancelled else { return }
            fades[lineID] = nil
            fadingLineIDs.remove(lineID)
            sessionNewLineIDs.remove(lineID)
        }
    }

    func lineVisibilityChanged(_ lineID: UUID, visible: Bool) {
        if visible {
            visibleLineIDs.insert(lineID)
            if waitingToFade.contains(lineID) { startFade(lineID) }
        } else {
            visibleLineIDs.remove(lineID)
        }
    }

    /// Add Line Item: an empty row at the end of the page, open in the sheet (EDIT-09). It starts
    /// from the last line added in this session, or the first category by the hour (LINE-04).
    func startNewLine() {
        closeLine()
        addedLine = nil
        let template =
            lastAddedTemplate
            ?? LineValues(category: .labor, unit: .hours, isTaxable: taxSettings.taxableByDefault.contains(.labor))
        openNewRow(template, at: content.lines.count)
    }

    /// Add Another Line: keeps this line, then a new row right below it with the same category,
    /// charge-by and Taxable; the sheet stays open (LINE-07).
    func anotherLine() {
        guard let openLineID, let lineDraft else { return }
        let template = lineDraft.values(currency: currency, locale: locale).nextLineTemplate
        let position = lines.firstIndex { $0.id == openLineID } ?? content.lines.count
        commitDraft()
        let kept = content.lines.contains { $0.id == openLineID }
        // The line being left lets go now; the new row is the open one (EDIT-10).
        if kept { letGo(openLineID) }
        openNewRow(template, at: kept ? position + 1 : position)
    }

    private func openNewRow(_ template: LineValues, at index: Int) {
        let id = UUID()
        newLineIndex = index
        newLineID = id
        lineDraft = LineDraft(template, currency: currency, locale: locale)
        openLineID = id
        scrollTarget = .line(id)
    }

    /// Once the sheet has finished closing, the added line scrolls into view. Its fade began as
    /// the sheet started to close if its row was on screen; a row that had to scroll starts when
    /// it is seen, and one the list never reports lets go after the scroll all the same (EDIT-10).
    func sheetDidClose() {
        guard lineDraft == nil else { return }
        if let addedLine { scrollTarget = .line(addedLine.id) }
        guard !waitingToFade.isEmpty else { return }
        newLineFade?.cancel()
        newLineFade = Task {
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            for lineID in waitingToFade { startFade(lineID) }
        }
    }

    /// On a new row with nothing in it there is nothing to delete; with something in it, the
    /// row is kept first so Undo can bring it back (LINE-09).
    func deleteLine(_ lineID: UUID, undoManager: UndoManager?) {
        closeLine()
        addedLine = nil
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

    /// The offsets are the page's rows, which include a new row not yet in `content`; the
    /// order is worked out on the page's rows, then applied to the lines that remain.
    func moveLines(from source: IndexSet, to destination: Int) {
        var order = lines.map(\.id)
        order.move(fromOffsets: source, toOffset: destination)
        // An untouched new row stays a new row, open in the sheet, in its new place.
        if let id = newLineID, canDuplicateOpenLine == false {
            newLineIndex = order.firstIndex(of: id) ?? newLineIndex
        } else {
            commitDraft()
        }
        let byID = Dictionary(uniqueKeysWithValues: content.lines.map { ($0.id, $0) })
        content.lines = order.compactMap { byID[$0] }
        saveNow()
    }

    /// Duplicate needs something to copy: an untouched new row has nothing.
    var canDuplicateOpenLine: Bool {
        !(openLineIsNew && (lineDraft?.isCompletelyEmpty ?? true))
    }

    /// A copy directly below, tinted as new and opened in the sheet (LINE-13).
    func duplicateOpenLine() {
        guard canDuplicateOpenLine else { return }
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

    // MARK: Validation (VAL-01, VAL-02)

    /// Lines with a blocking problem by id, read live so a mark goes as soon as its line is fixed.
    /// Unfinished lines are never here: they get the ochre note (VAL-04).
    var problems: [UUID: [ValidationIssue]] {
        guard showsProblems else { return [:] }
        var found: [UUID: [ValidationIssue]] = [:]
        for line in lines {
            let issues = LineValidator.issues(for: line.values, currency: currency).filter(\.blocks)
            if !issues.isEmpty { found[line.id] = issues }
        }
        return found
    }

    /// Back from Preview's Show or Fix Them First: the first unfinished line opens (SEND-01, SEND-10).
    func openFirstUnfinishedLine() {
        let issues = LineValidator.documentIssues(content.lines.map(\.values), currency: currency, taxRate: taxRate)
        guard let first = issues.unfinishedLines.first else { return }
        openLine(content.lines[first].id)
    }

    var totalIsTooLarge: Bool { showsProblems && totals.total.exceedsMaximum }

    /// Opens the preview, or marks what stops it (an amount or total too large) and opens the
    /// first such line. Unfinished lines never stop it (VAL-01).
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
        // An invoice that took its estimate's tax names the estimate; a version names the original.
        let source = self.original == nil ? sourceEstimate : nil
        let current = taxSettings.rateForDrafts
        guard original.rate != current else { return nil }
        func percent(_ rate: Decimal) -> String { self.percent(rate) }
        func rateNote(_ was: Decimal) -> String {
            source.map { String(localized: "Tax rate from \($0), \(percent(was)).") }
                ?? String(localized: "Tax rate from the original, \(percent(was)).")
        }
        switch (original.rate, current) {
        case (let was?, let now?):
            return (rateNote(was), String(localized: "Use \(percent(now))"))
        case (let was?, nil):
            return (rateNote(was), String(localized: "Remove Tax"))
        case (nil, let now?):
            return (
                source.map { String(localized: "No tax, as on \($0).") }
                    ?? String(localized: "No tax, as on the original."),
                String(localized: "Add \(taxSettings.label) (\(percent(now)))")
            )
        case (nil, nil): return nil
        }
    }

    func percent(_ rate: Decimal) -> String {
        (rate / 100).formatted(.percent.precision(.fractionLength(0...3)).locale(locale))
    }

    func useCurrentTax() async {
        await scheduler.flush()
        if await app.useCurrentTax(for: id) { taxFromOriginal = nil }
    }

    // MARK: An invoice's tax against its estimate's

    /// Set while this invoice draft would be taxed differently from the estimate it came from
    /// and its lines are still the estimate's. Gone once the draft has chosen.
    var sourceTaxOffer: SourceTaxOffer? {
        guard let facts = sourceFacts, taxFromOriginal == nil else { return nil }
        return SourceTaxOffer(
            estimate: facts, draftLines: content.lines.map(\.values), currentRate: taxSettings.rateForDrafts,
            currentLabel: taxSettings.labelForDrafts)
    }

    func useSourceTax() async {
        await scheduler.flush()
        guard let tax = await app.useSourceTax(for: id) else { return }
        taxFromOriginal = tax
        sourceFacts = nil
    }

    // MARK: The end date (DATE-02, DATE-04)

    var followsTerms: Bool { content.endDate == .followsTerms }

    /// The due or valid-until date as it would be finalized today. nil is Due on receipt or No end date.
    var endDate: CalendarDay? {
        switch content.endDate {
        case .picked(let day): day
        case .followsTerms: Self.day(for: content.terms, from: app.today)
        }
    }

    /// The calendar the date picker counts in: Gregorian, as dates are written (`DayWords`).
    var pickerCalendar: Calendar { DayWords.pickerCalendar(zone: app.calendar.timeZone) }

    /// Where the calendar opens when the document has no end date.
    var calendarDate: Date {
        (endDate ?? Self.day(for: defaultTerms, from: app.today) ?? app.today).date(in: pickerCalendar)
    }

    /// The day tapped in the calendar, read in the calendar that drew it.
    func pickEndDate(fromPicker date: Date) {
        pickEndDate(CalendarDay(date, calendar: pickerCalendar))
    }

    var termsDays: Int? { content.terms.days }
    var defaultDays: Int? { defaultTerms.days }

    func pickEndDate(_ date: CalendarDay?) {
        content.endDate = .picked(date)
    }

    func resetEndDate() {
        content.terms = defaultTerms
        content.endDate = .followsTerms
    }

    private static func day(for terms: DraftTerms, from today: CalendarDay) -> CalendarDay? {
        switch terms {
        case .invoice(let terms): EndDateResolver.dueDay(issueDay: today, terms: terms)
        case .estimate(let period): EndDateResolver.validUntil(issueDay: today, period: period)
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
        guard !Self.isBlank(text) else {
            ownAddresses = []
            addressCompleter.clear()
            if addressHasFocus { loadRecentAddresses() }
            return
        }
        recentAddresses = []
        addressCompleter.update(text)
        addressLookup = Task {
            let found = await app.addressSuggestions(matching: text, excluding: id)
            if !Task.isCancelled { ownAddresses = found }
        }
    }

    /// The empty field offers recent addresses at once, before any typing, from the user's own
    /// documents only: nothing goes to Apple until something is typed (EDIT-05, PRIV-01).
    func addressFocusChanged(_ focused: Bool) {
        addressHasFocus = focused
        if focused, Self.isBlank(content.address) { loadRecentAddresses() }
    }

    private func loadRecentAddresses() {
        addressLookup?.cancel()
        let customer = content.customerName
        addressLookup = Task {
            let uses = await app.addressUses(excluding: id)
            if !Task.isCancelled { recentAddresses = RecentAddresses.ranked(uses, customer: customer) }
        }
    }

    /// True while the list under Address comes from the empty field: VoiceOver says Recent addresses.
    var addressSuggestionsAreRecent: Bool { Self.isBlank(content.address) }

    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func emailFocused() {
        Task { emailDomains = EmailDomains.choices(recent: await app.recentEmailDomains(excluding: id)) }
    }

    func chooseEmailDomain(_ domain: String) {
        content.customerEmail = EmailDomains.completing(content.customerEmail, with: domain)
    }

    func chooseAddress(_ address: String) {
        chosenAddress = address
        content.address = address
        clearAddressSuggestions()
    }

    func clearAddressSuggestions() {
        addressLookup?.cancel()
        ownAddresses = []
        recentAddresses = []
        addressCompleter.clear()
    }

    /// Before typing, recent addresses (EDIT-05). Then the user's own addresses first, then
    /// Apple's, without repeating one; four at most, so the list stays above the keyboard.
    var addressSuggestions: [AddressSuggestion] {
        if addressSuggestionsAreRecent { return recentAddresses.map(recentSuggestion) }
        let own = ownAddresses.map {
            let parts = AddressParts($0)
            return AddressSuggestion.own(street: parts.street, subtitle: parts.town, fills: $0, typed: content.address)
        }
        let known = Set(ownAddresses.map { $0.lowercased() })
        let found = addressCompleter.suggestions.filter { !known.contains($0.address.lowercased()) }
        return Array((own + found).prefix(4))
    }

    /// The town, then where the address came from: this customer's last job, or when it was used.
    private func recentSuggestion(_ recent: RecentAddress) -> AddressSuggestion {
        let parts = recent.parts
        let customer = content.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let source =
            recent.isThisCustomers
            ? String(localized: "\(customer), last job", comment: "Where a recent address came from (EDIT-05)")
            : String(
                localized: "used \(usedDate(recent.usedAt))", comment: "When a recent address was last used (EDIT-05)")
        let subtitle = [parts.town, source].filter { !$0.isEmpty }.joined(separator: " · ")
        return AddressSuggestion.own(street: parts.street, subtitle: subtitle, fills: recent.address)
    }

    private func usedDate(_ date: Date) -> String {
        let sameYear = app.calendar.isDate(date, equalTo: app.now, toGranularity: .year)
        let style = Date.FormatStyle(locale: locale, calendar: app.calendar).month(.abbreviated).day()
        return date.formatted(sameYear ? style : style.year())
    }
}

/// A line the sheet has just closed on: where it is and what it adds, for VoiceOver (A11Y-02).
struct AddedLine: Equatable {
    var id: UUID
    var number: Int
    var amount: LineValues
}
