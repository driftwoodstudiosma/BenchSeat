import Foundation
import OutLoudDomain
import SwiftData

/// What is used, and so what comes next (NUM-02, NUM-06). A number is used for a type and prefix
/// while any document carries it, in any state, Recently Deleted included, and for good once it
/// is in the profile's retired numbers.
public enum NumberingQueries {
    /// The one source for the next number: the first unused number at or above the saved Next
    /// Number, with `prefix` or, by default, the saved one. Settings, the numbering sheet, the
    /// Estimate or Quote screens, Preview and finalize all ask here.
    public static func nextNumber(
        for kind: DocumentKind, prefix: String? = nil, profile: CompanyProfile, in context: ModelContext
    ) throws -> DocumentNumber {
        let prefix = prefix ?? profile.prefix(for: kind)
        let start = profile.configuredNext(for: kind)
        let used = try usedNumbers(kind, prefix: prefix, from: start, profile: profile, in: context)
        return DocumentNumber(prefix: prefix, value: NumberAllocator.firstUnused(from: start, used: used))
    }

    /// Used numbers at or above `start`: all that stepping over needs.
    static func usedNumbers(
        _ kind: DocumentKind, prefix: String, from start: Int, profile: CompanyProfile, in context: ModelContext
    ) throws -> Set<Int> {
        let kindRaw = kind.rawValue
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate {
                $0.kindRaw == kindRaw && $0.numberPrefix == prefix && ($0.numberValue ?? 0) >= start
            })
        descriptor.propertiesToFetch = [\.numberValue]
        var used = Set(try context.fetch(descriptor).compactMap(\.numberValue))
        for retired in profile.retiredNumbers
        where retired.kind == kind && retired.prefix == prefix && retired.value >= start {
            used.insert(retired.value)
        }
        return used
    }

    /// Every prefix this type has finalized a document with, removed documents included.
    static func usedPrefixes(_ kind: DocumentKind, profile: CompanyProfile, in context: ModelContext) throws
        -> Set<String>
    {
        Set(try usedByPrefix(kind, profile: profile, in: context).keys)
    }

    static func usedByPrefix(_ kind: DocumentKind, profile: CompanyProfile, in context: ModelContext) throws
        -> [String: Set<Int>]
    {
        let kindRaw = kind.rawValue
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate { $0.kindRaw == kindRaw && $0.numberValue != nil })
        descriptor.propertiesToFetch = [\.numberValue, \.numberPrefix]
        var used: [String: Set<Int>] = [:]
        for document in try context.fetch(descriptor) {
            guard let prefix = document.numberPrefix, let value = document.numberValue else { continue }
            used[prefix, default: []].insert(value)
        }
        for retired in profile.retiredNumbers where retired.kind == kind {
            used[retired.prefix, default: []].insert(retired.value)
        }
        return used
    }

    /// Every document that carries this printed number, versions included.
    static func carriers(of number: RetiredNumber, in context: ModelContext) throws -> [Document] {
        let (kindRaw, prefix, value) = (number.kind.rawValue, number.prefix, number.value)
        return try context.fetch(
            FetchDescriptor<Document>(
                predicate: #Predicate { $0.kindRaw == kindRaw && $0.numberValue == value && $0.numberPrefix == prefix }
            ))
    }

    /// The numbering sheet's rules with the store's facts as they are now (NUM-07).
    static func sheet(for kind: DocumentKind, profile: CompanyProfile, in context: ModelContext) throws
        -> NumberingSheet
    {
        let other: DocumentKind = kind == .estimate ? .invoice : .estimate
        return NumberingSheet(
            savedPrefix: profile.prefix(for: kind), savedNext: profile.configuredNext(for: kind),
            facts: NumberingFacts(
                otherKindPrefix: profile.prefix(for: other),
                otherKindUsed: try usedPrefixes(other, profile: profile, in: context),
                used: try usedByPrefix(kind, profile: profile, in: context)))
    }
}

/// What Save in the numbering sheet did (NUM-07).
public enum NumberingSaveOutcome: Equatable, Sendable {
    /// Both fields were written; this is the true next number.
    case saved(DocumentNumber)
    /// Nothing was written. The sheet's rules come back with the facts as they are now, so the
    /// message names what is true at this moment, such as a number another finalize just took.
    case refused(NumberingSheet)
}

extension DocumentStore {
    public func nextNumber(
        for kind: DocumentKind, prefix: String? = nil, profileDefaults: ProfileStore.Defaults
    ) throws -> DocumentNumber {
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return try NumberingQueries.nextNumber(for: kind, prefix: prefix, profile: profile, in: modelContext)
    }

    /// The next estimate number as it would read after a switch to `term` (screens 35h, 35i).
    public func nextEstimateNumber(ifTerm term: DocumentTerm, profileDefaults: ProfileStore.Defaults) throws
        -> DocumentNumber
    {
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        let prefix = PrefixValidator.estimatePrefix(
            current: profile.estimatePrefix, isDefault: profile.estimatePrefixIsDefault, term: term,
            invoicePrefix: profile.invoicePrefix,
            invoiceUsed: try NumberingQueries.usedPrefixes(.invoice, profile: profile, in: modelContext))
        return try NumberingQueries.nextNumber(for: .estimate, prefix: prefix, profile: profile, in: modelContext)
    }

    /// One read when the numbering sheet opens; the sheet then checks every edit in memory.
    public func numberingSheet(for kind: DocumentKind, profileDefaults: ProfileStore.Defaults) throws
        -> NumberingSheet
    {
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return try NumberingQueries.sheet(for: kind, profile: profile, in: modelContext)
    }

    /// Save in the numbering sheet: prefix and Next Number are checked against the store as it is
    /// now and written together, or nothing is written (NUM-03, NUM-04, NUM-07).
    public func saveNumbering(
        for kind: DocumentKind, prefixText: String, nextText: String, now: Date,
        profileDefaults: ProfileStore.Defaults
    ) throws -> NumberingSaveOutcome {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let sheet = try NumberingQueries.sheet(for: kind, profile: profile, in: modelContext)
            guard let accepted = sheet.evaluate(prefixText: prefixText, nextText: nextText).accepted else {
                return .refused(sheet)
            }
            if accepted.prefix != sheet.savedPrefix {
                switch kind {
                case .estimate: profile.setEstimatePrefix(accepted.prefix)
                case .invoice: profile.invoicePrefix = accepted.prefix
                }
            }
            if accepted.next != sheet.savedNext { profile.setConfiguredNext(accepted.next, for: kind, at: now) }
            profile.editedAt = now
            return .saved(try NumberingQueries.nextNumber(for: kind, profile: profile, in: modelContext))
        }
    }

    /// Reset Test Data, in tester builds only: every document in every state goes, no number is
    /// remembered, and both sequences start again at 1. The business details, logo, template,
    /// prefixes and other settings stay. Returns how many documents were removed.
    @discardableResult
    public func resetTestData(now: Date, profileDefaults: ProfileStore.Defaults) throws -> Int {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let documents = try modelContext.fetch(FetchDescriptor<Document>())
            for document in documents { modelContext.delete(document) }
            profile.retiredNumbers = []
            for kind in DocumentKind.allCases { profile.setConfiguredNext(1, for: kind, at: now) }
            profile.editedAt = now
            return documents.count
        }
    }

    /// How many documents Reset Test Data would remove, drafts and Recently Deleted included.
    public func documentCount() throws -> Int {
        try modelContext.fetchCount(FetchDescriptor<Document>())
    }
}

extension DocumentStore {
    /// Writes every document's search text again, for documents saved before it held phone
    /// digits, number forms and totals. Only rows whose text differs are written.
    public func rebuildSearchText() throws {
        try transaction {
            for document in try modelContext.fetch(FetchDescriptor<Document>()) { document.rebuildSearchText() }
        }
    }
}
