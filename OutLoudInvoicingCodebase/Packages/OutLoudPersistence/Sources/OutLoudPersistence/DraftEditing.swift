import Foundation
import OutLoudDomain
import SwiftData

/// One line as the editor holds it: its content and the identity that follows it through
/// reordering, so a line keeps its place in the sheet and its tint (EDIT-10).
public struct DraftLine: Hashable, Identifiable, Sendable {
    public var id: UUID
    public var values: LineValues

    public init(id: UUID = UUID(), values: LineValues) {
        self.id = id
        self.values = values
    }
}

/// The payment terms of an invoice or the validity period of an estimate.
public enum DraftTerms: Hashable, Sendable {
    case invoice(PaymentTerms)
    case estimate(ValidityPeriod)

    /// nil for Due on receipt and No end date.
    public var days: Int? {
        switch self {
        case .invoice(.days(let days)), .estimate(.days(let days)): days
        case .invoice(.dueOnReceipt), .estimate(.none): nil
        }
    }
}

/// The due or valid-until date of a draft (DATE-02, DATE-04).
public enum EndDateChoice: Hashable, Sendable {
    /// Worked out from today's date and the document's terms until finalize fixes it.
    case followsTerms
    /// A day the user picked. nil is Due on receipt or No end date.
    case picked(CalendarDay?)
}

/// Everything the user can change on a draft, as plain values. The editor works on this and
/// the store writes it, so typing never touches the store (EDIT-13, PERF-04).
public struct DraftContent: Hashable, Sendable {
    public var customerName = ""
    public var jobName = ""
    public var address = ""
    public var customerPhone = ""
    public var customerEmail = ""
    public var notes = ""
    public var terms: DraftTerms
    public var endDate: EndDateChoice = .followsTerms
    public var lines: [DraftLine] = []

    public init(terms: DraftTerms) {
        self.terms = terms
    }

    /// The content as it is stored: one-line fields on one line, no blank lines around the longer
    /// ones, and every field within its limit. Saving compares and writes this, so text from any
    /// route is held to the same rules as text typed in a field.
    public var cleaned: DraftContent {
        var result = self
        result.customerName = TextRules.oneLine(customerName, limit: TextLimit.name)
        result.jobName = TextRules.oneLine(jobName, limit: TextLimit.name)
        result.address = TextRules.block(address, limit: TextLimit.address)
        result.customerPhone = TextRules.oneLine(customerPhone, limit: TextLimit.contact)
        result.customerEmail = TextRules.oneLine(customerEmail, limit: TextLimit.contact)
        result.notes = TextRules.block(notes, limit: TextLimit.notes)
        for index in result.lines.indices {
            result.lines[index].values.description = TextRules.block(
                result.lines[index].values.description, limit: TextLimit.lineDescription)
        }
        return result
    }

    /// The content with each field cut to its limit and nothing else changed: what a field holds
    /// while it is typed in, so text stops going in and the cursor never moves.
    public var limitedAsTyped: DraftContent {
        var result = self
        result.customerName = TextRules.limited(customerName, to: TextLimit.name)
        result.jobName = TextRules.limited(jobName, to: TextLimit.name)
        result.address = TextRules.limited(address, to: TextLimit.address)
        result.customerPhone = TextRules.limited(customerPhone, to: TextLimit.contact)
        result.customerEmail = TextRules.limited(customerEmail, to: TextLimit.contact)
        result.notes = TextRules.limited(notes, to: TextLimit.notes)
        return result
    }

    /// What NEW-03 calls something meaningful: a customer, a job detail, a note or a line with content.
    public var hasMeaningfulContent: Bool {
        let fields = [customerName, jobName, address, customerPhone, customerEmail, notes]
        return fields.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            || lines.contains { !$0.values.isCompletelyEmpty }
    }
}

/// The rate and label a version draft keeps from its original (LIFE-04).
public struct DraftTax: Hashable, Sendable {
    public var rate: Decimal?
    public var label: String?
}

/// A draft as the editor opens it.
public struct DraftSnapshot: Equatable, Sendable {
    public var id: UUID
    public var kind: DocumentKind
    public var state: DocumentState
    /// Only a version draft has one before finalize.
    public var number: DocumentNumber?
    public var currency: CurrencyCode
    /// nil when the draft follows the current tax setting, as every draft but a version draft does.
    public var taxFromOriginal: DraftTax?
    public var sourceEstimate: String?
    /// What Reset goes back to: the terms in Settings now.
    public var defaultTerms: DraftTerms
    /// False for a new document that has not been written yet (NEW-03).
    public var isStored: Bool
    public var content: DraftContent
    /// The finished version a version draft replaces when it is finalized (LIFE-05).
    public var original: VersionOriginal? = nil
    /// A version draft's word, its original's (TERM-05); nil follows Settings.
    public var fixedTerm: DocumentTerm? = nil
    /// An invoice draft's finalized estimate as it was accepted, until the draft has answered
    /// which tax it uses; nil for every other draft.
    public var sourceEstimateFacts: SourceEstimateFacts? = nil
    /// The estimate this invoice draft came from has a newer finalized version: its number.
    public var newerSourceVersion: Int? = nil
    /// A version draft whose business details now differ from the ones its original printed.
    public var businessDetailsChanged = false
}

/// What the banner on a version draft names (LIFE-05).
public struct VersionOriginal: Equatable, Sendable {
    public var id: UUID
    public var number: String
    public var state: DocumentState
}

public enum DraftSaveOutcome: Equatable, Sendable {
    /// A new document with nothing meaningful in it: no record is made (NEW-03).
    case nothingToSave
    /// The stored draft already holds this content, so its modified date is left alone (EDIT-14).
    case unchanged
    case created
    case updated
    /// The document was finalized or deleted while the editor still held it, here or on another
    /// device. Nothing is written: a finished document never takes a draft's edits (SYNC-06).
    case noLongerDraft
}

/// A customer from an earlier document, offered while a name is typed (EDIT-03).
public struct CustomerSuggestion: Hashable, Sendable {
    public var name: String
    /// The job and number of the most recent document for this customer.
    public var jobName: String
    public var number: String?
    public var phone: String
    public var email: String
}

extension Document {
    var draftTerms: DraftTerms {
        kind == .invoice ? .invoice(paymentTerms) : .estimate(validityPeriod)
    }

    var draftContent: DraftContent {
        var content = DraftContent(terms: draftTerms)
        content.customerName = customerName
        content.jobName = jobName
        content.address = address
        content.customerPhone = customerPhone
        content.customerEmail = customerEmail
        content.notes = notes
        content.endDate = endDatePickedByUser ? .picked(endDay) : .followsTerms
        content.lines = orderedLines.map { DraftLine(id: $0.id, values: $0.values) }
        return content
    }
}

extension CompanyProfile {
    public func defaultTerms(for kind: DocumentKind) -> DraftTerms {
        kind == .invoice ? .invoice(invoiceTerms) : .estimate(estimateValidity)
    }
}

extension DocumentStore {
    // MARK: Opening

    public func draftSnapshot(_ id: UUID, profileDefaults: ProfileStore.Defaults) throws -> DraftSnapshot {
        let document = try require(id)
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return DraftSnapshot(
            id: document.id, kind: document.kind, state: document.state, number: document.number,
            currency: document.currency,
            taxFromOriginal: document.taxFromOriginal
                ? DraftTax(rate: document.taxRate, label: document.taxLabel) : nil,
            sourceEstimate: document.kind == .invoice ? document.sourceEstimateNumberDisplay : nil,
            defaultTerms: profile.defaultTerms(for: document.kind), isStored: true, content: document.draftContent,
            original: document.previousVersion.flatMap { original in
                original.number.map { VersionOriginal(id: original.id, number: $0.display, state: original.state) }
            }, fixedTerm: document.fixedTerm, sourceEstimateFacts: sourceFacts(for: document),
            newerSourceVersion: newerSourceVersion(for: document),
            businessDetailsChanged: document.previousVersion?.companySnapshot.map { $0 != profile.snapshot } ?? false)
    }

    private func sourceFacts(for draft: Document) -> SourceEstimateFacts? {
        guard draft.kind == .invoice, draft.state == .draft, !draft.sourceTaxSettled, !draft.taxFromOriginal,
            let source = draft.sourceEstimate, source.state.isFinalized, let number = source.number
        else { return nil }
        return SourceEstimateFacts(
            number: number.display, total: Money(amount: source.totalAmount, currency: source.currency),
            taxRate: source.taxRate, taxLabel: source.taxLabel, lines: source.lineValues)
    }

    private func newerSourceVersion(for draft: Document) -> Int? {
        guard draft.kind == .invoice, draft.state == .draft, let source = draft.sourceEstimate else { return nil }
        let newest = source.versionChain.last { $0.state.isFinalized }
        guard let newest, newest.id != source.id, newest.version > source.version else { return nil }
        return newest.version
    }

    /// A new document that exists only in the editor until something meaningful is saved (NEW-03).
    public func newDraftSnapshot(
        kind: DocumentKind, id: UUID, profileDefaults: ProfileStore.Defaults
    ) throws -> DraftSnapshot {
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        let terms = profile.defaultTerms(for: kind)
        return DraftSnapshot(
            id: id, kind: kind, state: .draft, number: nil, currency: profile.currency, taxFromOriginal: nil,
            sourceEstimate: nil, defaultTerms: terms, isStored: false, content: DraftContent(terms: terms))
    }

    // MARK: Saving

    /// Writes the editor's content into the draft in one change. A new document is created the
    /// first time it has something meaningful; a draft whose content has not changed is not touched.
    @discardableResult
    public func saveDraft(
        id: UUID, kind: DocumentKind, content: DraftContent, now: Date, profileDefaults: ProfileStore.Defaults
    ) throws -> DraftSaveOutcome {
        try transaction {
            let content = content.cleaned
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let existing = try modelContext.fetch(DocumentQueries.byID(id)).first
            if let existing {
                guard existing.state == .draft else { return .noLongerDraft }
                guard existing.draftContent != content else { return .unchanged }
            } else if !content.hasMeaningfulContent {
                return .nothingToSave
            }
            let document: Document
            if let existing {
                document = existing
            } else {
                document = Document.draft(kind: kind, profile: profile, now: now)
                document.id = id
                modelContext.insert(document)
            }
            apply(content, to: document)
            document.modifiedAt = now
            document.refreshDerived(settings: profile.taxSettings)
            return existing == nil ? .created : .updated
        }
    }

    /// When the editor closes after a change: the draft moves to the top of the list once,
    /// so saving while the user types never reorders it (LIST-09, EDIT-14).
    public func finishEditing(_ id: UUID, now: Date) throws {
        try transaction {
            guard let document = try modelContext.fetch(DocumentQueries.byID(id)).first, document.state == .draft
            else { return }
            document.lastActivityAt = now
        }
    }

    private func apply(_ content: DraftContent, to document: Document) {
        document.customerName = content.customerName
        document.jobName = content.jobName
        document.address = content.address
        document.customerPhone = content.customerPhone
        document.customerEmail = content.customerEmail
        document.notes = content.notes
        switch content.terms {
        case .invoice(let terms): document.paymentTerms = terms
        case .estimate(let period): document.validityPeriod = period
        }
        switch content.endDate {
        case .followsTerms:
            document.endDatePickedByUser = false
            document.dueDay = nil
            document.validUntilDay = nil
        case .picked(let date):
            document.endDatePickedByUser = true
            document.endDay = date
        }

        var stored: [UUID: LineItem] = [:]
        for item in document.lines ?? [] { stored[item.id] = item }
        var kept: [LineItem] = []
        for (position, line) in content.lines.enumerated() {
            let item: LineItem
            if let found = stored.removeValue(forKey: line.id) {
                item = found
            } else {
                item = LineItem()
                item.id = line.id
                modelContext.insert(item)
            }
            if item.values != line.values { item.values = line.values }
            if item.position != position { item.position = position }
            kept.append(item)
        }
        for removed in stored.values { modelContext.delete(removed) }
        document.lines = kept
    }

    // MARK: Suggestions

    /// Customers from the user's own documents whose name contains the typed text, most recently
    /// used first, without duplicates, at most three (EDIT-03). The phone and email come from the
    /// most recent document that has them.
    public func customerSuggestions(matching text: String, excluding id: UUID) throws -> [CustomerSuggestion] {
        let folded = Search.fold(text)
        guard !folded.isEmpty else { return [] }
        var order: [String] = []
        var found: [String: CustomerSuggestion] = [:]
        for document in try recentDocuments(containing: folded, excluding: id) {
            let key = Search.fold(document.customerName)
            guard key.contains(folded) else { continue }
            if var known = found[key] {
                if known.phone.isEmpty { known.phone = document.customerPhone }
                if known.email.isEmpty { known.email = document.customerEmail }
                found[key] = known
            } else {
                order.append(key)
                found[key] = CustomerSuggestion(
                    name: document.customerName.trimmingCharacters(in: .whitespacesAndNewlines),
                    jobName: document.jobName, number: document.number?.display, phone: document.customerPhone,
                    email: document.customerEmail)
            }
        }
        return order.prefix(Self.suggestionLimit).compactMap { found[$0] }
    }

    /// Addresses from the user's own documents that contain the typed text, most recently used
    /// first, without duplicates, at most three (EDIT-05).
    public func addressSuggestions(matching text: String, excluding id: UUID) throws -> [String] {
        let folded = Search.fold(text)
        guard !folded.isEmpty else { return [] }
        var seen: Set<String> = []
        var addresses: [String] = []
        for document in try recentDocuments(containing: folded, excluding: id) {
            let key = Search.fold(document.address)
            guard key.contains(folded), key != folded, seen.insert(key).inserted else { continue }
            addresses.append(document.address.trimmingCharacters(in: .whitespacesAndNewlines))
            if addresses.count == Self.suggestionLimit { break }
        }
        return addresses
    }

    /// Addresses on the user's own documents with the customer and the time each was last used,
    /// most recent first, for the empty Address field (EDIT-05). Only the device's documents are
    /// read; nothing goes to Apple before typing (PRIV-01).
    public func addressUses(excluding id: UUID) throws -> [AddressUse] {
        let deleted = DocumentState.deleted.rawValue
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate { $0.stateRaw != deleted && $0.id != id && $0.address != "" },
            sortBy: [SortDescriptor(\.modifiedAt, order: .reverse)])
        descriptor.fetchLimit = 200
        return try modelContext.fetch(descriptor).map {
            AddressUse(address: $0.address, customerName: $0.customerName, usedAt: $0.modifiedAt)
        }
    }

    /// The domains of the customer emails on the user's own documents, most recently used first,
    /// for the buttons over the keyboard (EDIT-16). Repeats are left for EmailDomains to drop.
    public func recentEmailDomains(excluding id: UUID?) throws -> [String] {
        let deleted = DocumentState.deleted.rawValue
        let excluded = id ?? UUID()
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate { $0.stateRaw != deleted && $0.id != excluded && $0.customerEmail.contains("@") },
            sortBy: [SortDescriptor(\.modifiedAt, order: .reverse)])
        descriptor.fetchLimit = 200
        return try modelContext.fetch(descriptor).compactMap { EmailDomains.domain(of: $0.customerEmail) }
    }

    private static let suggestionLimit = 3

    private func recentDocuments(containing folded: String, excluding id: UUID) throws -> [Document] {
        let deleted = DocumentState.deleted.rawValue
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate {
                $0.stateRaw != deleted && $0.id != id && $0.primarySearchText.contains(folded)
            }, sortBy: [SortDescriptor(\.modifiedAt, order: .reverse)])
        // Enough to find three distinct customers without reading the whole store on every keystroke.
        descriptor.fetchLimit = 200
        return try modelContext.fetch(descriptor)
    }
}
