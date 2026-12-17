import Foundation
import OutLoudDomain
import SwiftData

// Raw backing properties are read and written only in this package. Everything else uses these.

extension Document {
    public var kind: DocumentKind {
        get { DocumentKind(rawValue: kindRaw) ?? .estimate }
        set { kindRaw = newValue.rawValue }
    }

    public var state: DocumentState {
        get { DocumentState(rawValue: stateRaw) ?? .draft }
        set { stateRaw = newValue.rawValue }
    }

    public var stateBeforeDeletion: DocumentState? {
        get { stateBeforeDeletionRaw.flatMap(DocumentState.init(rawValue:)) }
        set { stateBeforeDeletionRaw = newValue?.rawValue }
    }

    /// The word a finished estimate was issued under (TERM-05). nil on drafts, which follow the setting.
    /// The word this document is fixed to: its own once finished, its original's while it is a
    /// version draft (TERM-05). nil for an ordinary draft, which follows Settings.
    public var fixedTerm: DocumentTerm? { issuedTerm ?? previousVersion?.issuedTerm }

    public var issuedTerm: DocumentTerm? {
        get { issuedTermRaw.flatMap(DocumentTerm.init(rawValue:)) }
        set { issuedTermRaw = newValue?.rawValue }
    }

    public var paperSize: PaperSize {
        get { PaperSize(rawValue: paperSizeRaw) ?? .letter }
        set { paperSizeRaw = newValue.rawValue }
    }

    /// nil while a draft has no number. A version draft already carries its original's number.
    public var number: DocumentNumber? {
        get {
            guard let numberPrefix, let numberValue else { return nil }
            return DocumentNumber(prefix: numberPrefix, value: numberValue, version: version)
        }
        set {
            numberPrefix = newValue?.prefix
            numberValue = newValue?.value
            version = newValue?.version ?? 1
        }
    }

    public var currency: CurrencyCode { CurrencyCode(identifier: currencyCode) }

    public var isVersionDraft: Bool { state == .draft && previousVersion != nil }

    public var orderedLines: [LineItem] { (lines ?? []).sorted { $0.position < $1.position } }
    public var lineValues: [LineValues] { orderedLines.map(\.values) }

    public var paymentTerms: PaymentTerms {
        get { Coding.decode(PaymentTerms.self, from: termsData) ?? .initial }
        set { termsData = Coding.encode(newValue) }
    }

    public var validityPeriod: ValidityPeriod {
        get { Coding.decode(ValidityPeriod.self, from: termsData) ?? .initial }
        set { termsData = Coding.encode(newValue) }
    }

    public var companySnapshot: CompanySnapshot? {
        get { Coding.decode(CompanySnapshot.self, from: companySnapshotData) }
        set { companySnapshotData = newValue.flatMap(Coding.encode) }
    }

    /// Due date on an invoice, valid-until on an estimate.
    public var endDate: Date? {
        get { kind == .invoice ? dueDate : validUntil }
        set {
            if kind == .invoice { dueDate = newValue } else { validUntil = newValue }
        }
    }

    /// The rate and label this document computes with. A finished document and a version draft
    /// that still follows its original use what they captured; any other draft follows the
    /// current setting, which is how turning tax off reaches every draft at once (TAX-01, LIFE-04).
    public func effectiveTax(settings: TaxSettings) -> (rate: Decimal?, label: String?) {
        if state != .draft || taxFromOriginal { return (taxRate, taxLabel) }
        return (settings.rateForDrafts, settings.isEnabled ? settings.label : nil)
    }

    public func totals(settings: TaxSettings) -> Totals {
        Totals.compute(lineValues, currency: currency, taxRate: effectiveTax(settings: settings).rate)
    }

    /// Keeps a draft's stored amounts and search text current, so rows, Owed to you and export
    /// never load lines (LIST-12). A finished document's stored amounts are never rewritten (SYNC-06).
    public func refreshDerived(settings: TaxSettings) {
        rebuildSearchText()
        guard state == .draft else { return }
        let totals = totals(settings: settings)
        subtotalAmount = totals.subtotal.amount
        taxAmount = totals.tax?.amount ?? 0
        totalAmount = totals.total.amount
    }

    /// What NEW-03 calls something meaningful: a customer, a job detail, a note or a line with content.
    public var hasMeaningfulContent: Bool {
        let fields = [customerName, jobName, address, customerPhone, customerEmail, notes]
        return fields.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            || lineValues.contains { !$0.isCompletelyEmpty }
    }

    public var statusInput: StatusInput {
        StatusInput(
            state: state, issueDate: issueDate, endDate: endDate,
            acceptedAt: acceptedAt, declinedAt: declinedAt, paidAt: paidAt)
    }

    /// An uninserted draft with the profile's defaults. The caller inserts it once it has
    /// meaningful content (NEW-03).
    public static func draft(kind: DocumentKind, profile: CompanyProfile, now: Date) -> Document {
        let document = Document()
        document.kind = kind
        document.createdAt = now
        document.modifiedAt = now
        document.lastActivityAt = now
        document.currencyCode = profile.currency.identifier
        document.applyDefaultTerms(from: profile)
        return document
    }

    /// Reset, and the starting point of every new draft: the end date follows the default again (DATE-02, DATE-04).
    public func applyDefaultTerms(from profile: CompanyProfile) {
        switch kind {
        case .invoice: paymentTerms = profile.invoiceTerms
        case .estimate: validityPeriod = profile.estimateValidity
        }
        endDatePickedByUser = false
        dueDate = nil
        validUntil = nil
    }

    /// The date shown and printed for a draft whose end date still follows its terms, worked out
    /// from `issueDate` (today on a draft, the finalize date at finalize). A picked date is returned as picked.
    public func resolvedEndDate(issueDate: Date, calendar: Calendar) -> Date? {
        if endDatePickedByUser { return endDate }
        switch kind {
        case .invoice: return EndDateResolver.dueDate(issueDate: issueDate, terms: paymentTerms, calendar: calendar)
        case .estimate:
            return EndDateResolver.validUntil(issueDate: issueDate, period: validityPeriod, calendar: calendar)
        }
    }

    /// Every version of this document, oldest first, with any version draft last.
    public var versionChain: [Document] {
        var first = self
        while let earlier = first.previousVersion { first = earlier }
        var members = [first]
        var frontier = [first]
        while let node = frontier.popLast() {
            let later = (node.versions ?? []).sorted { $0.version < $1.version }
            members.append(contentsOf: later)
            frontier.append(contentsOf: later)
        }
        return members
    }

    /// The most recent invoice made from this estimate, in any of its versions, that is neither
    /// void nor deleted (NEW-04). The picker reads this for a few rows; the list never does.
    public var existingInvoice: Document? {
        let invoices = versionChain.flatMap { $0.invoicesFromThis ?? [] }
        let live = invoices.filter {
            $0.state != .void && $0.state != .deleted && $0.state != .replaced && !$0.isVersionDraft
        }
        return live.max { $0.createdAt < $1.createdAt }
    }

    /// Where Choose an Estimate puts this estimate (NEW-04). Reads stored fields and relationships
    /// only, so rows never touch files.
    public var pickerPlacement: PickerPlacement {
        let invoices = versionChain.flatMap { $0.invoicesFromThis ?? [] }.map {
            PickerPlacement.LinkedInvoice(
                id: $0.id, state: $0.state, number: $0.number?.display, isVersionDraft: $0.isVersionDraft,
                createdAt: $0.createdAt, issueDate: $0.issueDate)
        }
        return PickerPlacement(estimateState: state, isVersionDraft: isVersionDraft, invoices: invoices)
    }

    /// Replaces the lines with copies of `values`, in order, with new identities.
    func setLines(_ values: [LineValues], in context: ModelContext) {
        for old in lines ?? [] { context.delete(old) }
        var copies: [LineItem] = []
        for (position, value) in values.enumerated() {
            let item = LineItem()
            item.position = position
            item.values = value
            context.insert(item)
            copies.append(item)
        }
        lines = copies
    }
}

extension LineItem {
    public var category: LineCategory {
        get { LineCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    public var unit: LineUnit {
        get { LineUnit(rawValue: unitRaw) ?? .flat }
        set { unitRaw = newValue.rawValue }
    }

    public var values: LineValues {
        get {
            LineValues(
                description: itemDescription, category: category, unit: unit,
                quantity: quantity, price: price, isTaxable: isTaxable)
        }
        set {
            itemDescription = newValue.description
            category = newValue.category
            unit = newValue.unit
            quantity = newValue.quantity
            price = newValue.price
            isTaxable = newValue.isTaxable
        }
    }
}

extension CompanyProfile {
    public var documentTerm: DocumentTerm {
        get { DocumentTerm(rawValue: documentTermRaw) ?? .estimate }
        set {
            documentTermRaw = newValue.rawValue
            estimatePrefix = PrefixValidator.estimatePrefix(
                current: estimatePrefix, isDefault: estimatePrefixIsDefault, term: newValue,
                invoicePrefix: invoicePrefix)
        }
    }

    public var laborWord: LaborWord {
        get { LaborWord(rawValue: laborWordRaw) ?? .labor }
        set { laborWordRaw = newValue.rawValue }
    }

    public var paperSize: PaperSize {
        get { PaperSize(rawValue: paperSizeRaw) ?? .letter }
        set { paperSizeRaw = newValue.rawValue }
    }

    public var currency: CurrencyCode {
        get { CurrencyCode(identifier: currencyCode ?? "USD") }
        set { currencyCode = newValue.identifier }
    }

    public var invoiceTerms: PaymentTerms {
        get { Coding.decode(PaymentTerms.self, from: invoiceTermsData) ?? .initial }
        set { invoiceTermsData = Coding.encode(newValue) }
    }

    public var estimateValidity: ValidityPeriod {
        get { Coding.decode(ValidityPeriod.self, from: estimateValidityData) ?? .initial }
        set { estimateValidityData = Coding.encode(newValue) }
    }

    /// The label is empty until the app writes its localized default at first launch.
    public var taxSettings: TaxSettings {
        get { Coding.decode(TaxSettings.self, from: taxSettingsData) ?? .initial(label: "") }
        set { taxSettingsData = Coding.encode(newValue) }
    }

    /// A prefix the user typed is theirs from then on and no longer follows Estimate or Quote (TERM-04).
    public func setEstimatePrefix(_ text: String) {
        estimatePrefix = PrefixValidator.normalized(text)
        estimatePrefixIsDefault = false
    }

    public func prefix(for kind: DocumentKind) -> String {
        kind == .estimate ? estimatePrefix : invoicePrefix
    }

    public func highestNumberUsed(for kind: DocumentKind) -> Int {
        kind == .estimate ? highestEstimateNumberUsed : highestInvoiceNumberUsed
    }

    public func nextNumber(for kind: DocumentKind) -> Int {
        NumberAllocator.next(
            highestUsed: highestNumberUsed(for: kind),
            configuredNext: kind == .estimate ? nextEstimateNumber : nextInvoiceNumber)
    }

    /// After a finalize: the number is used for good, and Settings shows the true next number (NUM-06).
    func recordUsed(_ value: Int, for kind: DocumentKind) {
        switch kind {
        case .estimate:
            highestEstimateNumberUsed = max(highestEstimateNumberUsed, value)
            nextEstimateNumber = max(nextEstimateNumber, value + 1)
        case .invoice:
            highestInvoiceNumberUsed = max(highestInvoiceNumberUsed, value)
            nextInvoiceNumber = max(nextInvoiceNumber, value + 1)
        }
    }

    public var snapshot: CompanySnapshot {
        CompanySnapshot(
            name: name, address: address, phone: phone, email: email, website: website,
            idLabel1: idLabel1, idNumber1: idNumber1, idLabel2: idLabel2, idNumber2: idNumber2,
            paymentInstructions: paymentInstructions, laborWord: laborWord)
    }
}

enum Coding {
    static func decode<T: Decodable>(_ type: T.Type, from data: Data?) -> T? {
        data.flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    static func encode<T: Encodable>(_ value: T) -> Data? {
        try? JSONEncoder().encode(value)
    }
}
