import Foundation
import OutLoudDomain
import OutLoudPersistence

public enum DueLine: Hashable, Sendable {
    case due(Date)
    case onReceipt
    case validUntil(Date)
}

/// Only the filled fields are printed (PDF-03).
public struct CustomerBlock: Hashable, Sendable {
    public var name: String
    public var address: String
    public var phone: String
    public var email: String

    public init(name: String = "", address: String = "", phone: String = "", email: String = "") {
        self.name = name
        self.address = address
        self.phone = phone
        self.email = email
    }
}

public struct LogoImage: Hashable, Sendable {
    public var data: Data
    /// Wide logos get three times the width at the same height (PROF-04).
    public var isWide: Bool

    public init(data: Data, isWide: Bool) {
        self.data = data
        self.isWide = isWide
    }
}

/// Everything a page is drawn from, as plain values, so layout can run on any thread.
public struct LayoutInput: Equatable, Sendable {
    public var kind: DocumentKind
    /// The word an estimate was finalized with (TERM-05).
    public var term: DocumentTerm
    /// nil for a draft that cannot be numbered yet; the page then reads Draft.
    public var number: DocumentNumber?
    public var provisional: Bool
    public var issueDate: Date
    public var dueOrValid: DueLine?
    public var company: CompanySnapshot
    public var logo: LogoImage?
    public var customer: CustomerBlock
    public var jobName: String
    public var sourceEstimate: String?
    public var lines: [LineValues]
    public var totals: Totals
    public var taxLabel: String?
    public var taxRate: Decimal?
    public var notes: String
    public var paper: PaperSize
    public var locale: Locale
    public var timeZone: TimeZone
    /// Set when the document's currency is not the one this business normally bills in (MONEY-03).
    public var showsCurrencyCode: Bool

    public init(
        kind: DocumentKind, term: DocumentTerm = .estimate, number: DocumentNumber?, provisional: Bool = false,
        issueDate: Date, dueOrValid: DueLine?, company: CompanySnapshot, logo: LogoImage? = nil,
        customer: CustomerBlock, jobName: String = "", sourceEstimate: String? = nil, lines: [LineValues],
        totals: Totals, taxLabel: String? = nil, taxRate: Decimal? = nil, notes: String = "",
        paper: PaperSize = .letter, locale: Locale, timeZone: TimeZone, showsCurrencyCode: Bool = false
    ) {
        self.kind = kind
        self.term = term
        self.number = number
        self.provisional = provisional
        self.issueDate = issueDate
        self.dueOrValid = dueOrValid
        self.company = company
        self.logo = logo
        self.customer = customer
        self.jobName = jobName
        self.sourceEstimate = sourceEstimate
        self.lines = lines
        self.totals = totals
        self.taxLabel = taxLabel
        self.taxRate = taxRate
        self.notes = notes
        self.paper = paper
        self.locale = locale
        self.timeZone = timeZone
        self.showsCurrencyCode = showsCurrencyCode
    }
}

extension LayoutInput {
    func money(_ money: Money) -> String {
        money.amount.formatted(.currency(code: money.currency.identifier).locale(locale))
    }

    func date(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale)
        style.timeZone = timeZone
        return date.formatted(style)
    }

    func percent(_ rate: Decimal) -> String {
        (rate / 100).formatted(.percent.precision(.fractionLength(0...3)).locale(locale))
    }
}
