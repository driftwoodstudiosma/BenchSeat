import Foundation
import OutLoudDomain
import SwiftData

/// TD-05: CloudKit cannot enforce one profile, so two devices can each make one before they
/// first sync. This finds the profile, and when there are several folds them into one.
public enum ProfileStore {
    public static let singletonKey = "company"

    /// Values a brand-new profile starts with. They come from the device once and are never
    /// re-read, so a later region change does not move the currency or paper size (MONEY-03, PDF-02).
    public struct Defaults: Sendable {
        public var currency: CurrencyCode
        public var paperSize: PaperSize
        public var taxLabel: String

        public init(locale: Locale, taxLabel: String) {
            self.currency = .forRegion(of: locale)
            self.paperSize = .forRegion(of: locale)
            self.taxLabel = taxLabel
        }
    }

    /// The one profile, created or merged as needed. Saves only when it changed something.
    @discardableResult
    public static func current(in context: ModelContext, defaults: Defaults) throws -> CompanyProfile {
        let key = singletonKey
        let found = try context.fetch(FetchDescriptor<CompanyProfile>(predicate: #Predicate { $0.singletonKey == key }))
        if found.isEmpty {
            let profile = CompanyProfile()
            profile.currency = defaults.currency
            profile.paperSize = defaults.paperSize
            profile.invoiceTerms = .initial
            profile.estimateValidity = .initial
            profile.taxSettings = .initial(label: defaults.taxLabel)
            context.insert(profile)
            try context.save()
            return profile
        }
        // Latest edit first; the remaining order is fixed so every device picks the same winner.
        let ordered = found.sorted {
            ($0.editedAt, $0.name, $0.nextInvoiceNumber) > ($1.editedAt, $1.name, $1.nextInvoiceNumber)
        }
        let winner = ordered[0]
        guard ordered.count > 1 else { return winner }
        for other in ordered.dropFirst() {
            merge(other, into: winner)
            context.delete(other)
        }
        try context.save()
        return winner
    }

    /// The winner keeps its own values; an empty field takes the other record's. Each Next Number
    /// is the one changed later, whichever record holds it, and the numbers of removed documents
    /// are combined, so a number retired on one device is retired on both (NUM-06).
    static func merge(_ other: CompanyProfile, into winner: CompanyProfile) {
        func fill(_ keyPath: ReferenceWritableKeyPath<CompanyProfile, String>) {
            if winner[keyPath: keyPath].isEmpty { winner[keyPath: keyPath] = other[keyPath: keyPath] }
        }
        fill(\.name)
        fill(\.address)
        fill(\.phone)
        fill(\.email)
        fill(\.website)
        fill(\.idNumber1)
        fill(\.idNumber2)
        fill(\.paymentInstructions)
        if winner.logoData == nil {
            winner.logoData = other.logoData
            winner.logoShapeRaw = other.logoShapeRaw
        }
        if winner.currencyCode == nil { winner.currencyCode = other.currencyCode }
        if winner.invoiceTermsData == nil { winner.invoiceTermsData = other.invoiceTermsData }
        if winner.estimateValidityData == nil { winner.estimateValidityData = other.estimateValidityData }
        if winner.taxSettingsData == nil { winner.taxSettingsData = other.taxSettingsData }
        for kind in DocumentKind.allCases {
            // A missing time loses: it is a value nobody changed.
            guard let theirs = other.nextNumberEditedAt(for: kind) else { continue }
            if let mine = winner.nextNumberEditedAt(for: kind), mine >= theirs { continue }
            winner.setConfiguredNext(other.configuredNext(for: kind), for: kind, at: theirs)
        }
        let retired = winner.retiredNumbers.union(other.retiredNumbers)
        if retired != winner.retiredNumbers { winner.retiredNumbers = retired }
    }
}
