import Foundation
import OutLoudDomain
import SwiftData

/// The text fields of the Company screen (PROF-02), as plain values.
public struct ProfileFields: Hashable, Sendable {
    public var name = ""
    public var address = ""
    public var phone = ""
    public var email = ""
    public var website = ""
    public var idLabel1 = ""
    public var idNumber1 = ""
    public var idLabel2 = ""
    public var idNumber2 = ""
    public var paymentInstructions = ""

    public init() {}

    public init(_ profile: CompanyProfile) {
        name = profile.name
        address = profile.address
        phone = profile.phone
        email = profile.email
        website = profile.website
        idLabel1 = profile.idLabel1
        idNumber1 = profile.idNumber1
        idLabel2 = profile.idLabel2
        idNumber2 = profile.idNumber2
        paymentInstructions = profile.paymentInstructions
    }

    private static var all: [WritableKeyPath<ProfileFields, String>] {
        [
            \.name, \.address, \.phone, \.email, \.website, \.idLabel1, \.idNumber1, \.idLabel2, \.idNumber2,
            \.paymentInstructions,
        ]
    }

    /// These values with only the fields the user changed since `baseline` taken from `edits`. A
    /// screen that loaded earlier then writes back what was typed there, never its stale copy of the
    /// rest, which another screen or device may have changed since (SET-01, PROF-01).
    public func merging(_ edits: ProfileFields, since baseline: ProfileFields) -> ProfileFields {
        var merged = self
        for field in Self.all where edits[keyPath: field] != baseline[keyPath: field] {
            merged[keyPath: field] = edits[keyPath: field]
        }
        return merged
    }

    /// After another screen or device changed the profile: fields typed here since `baseline` stay,
    /// and so do fields that differ from `live` only by the spaces saving trims, so a pause in
    /// typing never eats a space; the rest take `live`.
    public func refreshed(from live: ProfileFields, since baseline: ProfileFields) -> ProfileFields {
        var result = live
        let mine = normalized
        for field in Self.all
        where self[keyPath: field] != baseline[keyPath: field] || mine[keyPath: field] == live[keyPath: field] {
            result[keyPath: field] = self[keyPath: field]
        }
        return result
    }

    /// The values as they are saved: trimmed, and with the default labels.
    public var normalized: ProfileFields {
        func trimmed(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
        var result = ProfileFields()
        for field in Self.all { result[keyPath: field] = trimmed(self[keyPath: field]) }
        if result.idLabel1.isEmpty { result.idLabel1 = "Lic." }
        if result.idLabel2.isEmpty { result.idLabel2 = "Tax ID" }
        return result
    }

    /// Labels fall back to their defaults: a row without a label would print a bare number.
    func write(to profile: CompanyProfile) {
        let saved = normalized
        profile.name = saved.name
        profile.address = saved.address
        profile.phone = saved.phone
        profile.email = saved.email
        profile.website = saved.website
        profile.idLabel1 = saved.idLabel1
        profile.idNumber1 = saved.idNumber1
        profile.idLabel2 = saved.idLabel2
        profile.idNumber2 = saved.idNumber2
        profile.paymentInstructions = saved.paymentInstructions
    }
}

/// One committed change from Settings (SET-01). Each is its own save.
public enum ProfileChange: Sendable {
    case fields(ProfileFields)
    /// nil removes the logo (PROF-05).
    case logo(Data?, isWide: Bool)
    case template(String)
    case term(DocumentTerm)
    case laborWord(LaborWord)
    case invoiceTerms(PaymentTerms)
    case estimateValidity(ValidityPeriod)
    case currency(CurrencyCode)
    case paperSize(PaperSize)
    case remindMissingCustomer(Bool)
    case tax(TaxSettings)
}

/// What Settings › Numbering did with a typed Next number (NUM-03).
public enum NextNumberOutcome: Equatable, Sendable {
    case saved(Int)
    /// The typed value was lower than allowed, so the lowest allowed value was kept instead.
    case raisedToLowest(Int, highestUsed: Int)
}

/// The logo as stored, kept so Remove Logo can be undone (PROF-05).
public struct StoredLogo: Equatable, Sendable {
    public var data: Data
    public var isWide: Bool
}

/// How many estimates a switch of word touches (TERM-03).
public struct EstimateCounts: Equatable, Sendable {
    /// Drafts that follow the word, so not version drafts, which keep their original's (TERM-05).
    public var drafts: Int
    public var finished: Int
    /// The word and prefix every finished estimate carries; nil when they differ.
    public var finishedTerm: DocumentTerm?
    public var finishedPrefix: String?

    public init(drafts: Int, finished: Int, finishedTerm: DocumentTerm? = nil, finishedPrefix: String? = nil) {
        self.drafts = drafts
        self.finished = finished
        self.finishedTerm = finishedTerm
        self.finishedPrefix = finishedPrefix
    }
}

extension DocumentStore {
    /// nil when there is no logo.
    public func logo(profileDefaults: ProfileStore.Defaults) throws -> StoredLogo? {
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return profile.logoData.map { StoredLogo(data: $0, isWide: profile.logoShapeRaw == "wide") }
    }

    public func updateProfile(_ change: ProfileChange, now: Date, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            switch change {
            case .fields(let fields): fields.write(to: profile)
            case .logo(let data, let isWide):
                profile.logoData = data
                profile.logoShapeRaw = isWide ? "wide" : "square"
            case .template(let id): profile.templateID = id
            case .term(let term): profile.documentTerm = term
            case .laborWord(let word): profile.laborWord = word
            case .invoiceTerms(let terms): profile.invoiceTerms = terms
            case .estimateValidity(let period): profile.estimateValidity = period
            case .currency(let currency): profile.currency = currency
            case .paperSize(let size): profile.paperSize = size
            case .remindMissingCustomer(let remind): profile.remindMissingCustomer = remind
            case .tax(let settings):
                profile.taxSettings = settings
                // Drafts' stored amounts feed the list rows, so they follow the setting at once
                // (TAX-01, TAX-05). Version drafts on their original's rate are left alone.
                for draft in try modelContext.fetch(DocumentQueries.list(filter: .drafts)) {
                    draft.refreshDerived(settings: settings)
                }
            }
            profile.editedAt = now
        }
    }

    /// Returns the reason a prefix was refused, or nil when it was saved (NUM-04).
    public func setPrefix(
        _ text: String, for kind: DocumentKind, now: Date, profileDefaults: ProfileStore.Defaults
    ) throws -> PrefixIssue? {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let other: DocumentKind = kind == .estimate ? .invoice : .estimate
            if let issue = PrefixValidator.issue(for: text, otherKindPrefix: profile.prefix(for: other)) {
                return issue
            }
            let prefix = PrefixValidator.normalized(text)
            guard prefix != profile.prefix(for: kind) else { return nil }
            switch kind {
            case .estimate: profile.setEstimatePrefix(prefix)
            case .invoice: profile.invoicePrefix = prefix
            }
            profile.editedAt = now
            return nil
        }
    }

    /// The next number can be raised freely and never set at or below a number already used (NUM-03, NUM-06).
    public func setNextNumber(
        _ value: Int, for kind: DocumentKind, now: Date, profileDefaults: ProfileStore.Defaults
    ) throws -> NextNumberOutcome {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let highest = profile.highestNumberUsed(for: kind)
            let lowest = NumberAllocator.lowestAllowedNext(highestUsed: highest)
            let next = max(value, lowest)
            switch kind {
            case .estimate: profile.nextEstimateNumber = next
            case .invoice: profile.nextInvoiceNumber = next
            }
            profile.editedAt = now
            return value < lowest ? .raisedToLowest(next, highestUsed: highest) : .saved(next)
        }
    }

    public func estimateCounts() throws -> EstimateCounts {
        let estimates = try modelContext.fetch(DocumentQueries.list(filter: .all)).filter { $0.kind == .estimate }
        let drafts = estimates.filter { $0.state == .draft }
        let finished = estimates.filter { $0.state != .draft }
        let terms = Set(finished.map { $0.issuedTerm ?? .estimate })
        let prefixes = Set(finished.compactMap { $0.number?.prefix })
        return EstimateCounts(
            drafts: drafts.count { $0.previousVersion == nil }, finished: finished.count,
            finishedTerm: terms.count == 1 ? terms.first : nil,
            finishedPrefix: prefixes.count == 1 ? prefixes.first : nil)
    }

    /// The document the Template screens draw (PDF-01): the latest finished invoice that is
    /// still current, else the latest such estimate. nil means the sample job; drafts are never used.
    public func templatePreviewSource() throws -> UUID? {
        let current = try modelContext.fetch(DocumentQueries.list(filter: .all)).filter {
            $0.state.isFinalized && $0.state != .replaced && $0.state != .deleted
        }
        func latest(_ kind: DocumentKind) -> Document? {
            current.filter { $0.kind == kind }.max {
                ($0.finalizedAt ?? .distantPast) < ($1.finalizedAt ?? .distantPast)
            }
        }
        return (latest(.invoice) ?? latest(.estimate))?.id
    }

    /// For Share diagnostics (SET-04): numbers only, nothing from any document.
    public func countsByState() throws -> [DocumentState: Int] {
        var counts: [DocumentState: Int] = [:]
        for document in try modelContext.fetch(FetchDescriptor<Document>()) {
            counts[document.state, default: 0] += 1
        }
        return counts
    }
}
