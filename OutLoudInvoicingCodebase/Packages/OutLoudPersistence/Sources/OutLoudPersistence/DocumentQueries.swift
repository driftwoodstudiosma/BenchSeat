import Foundation
import OutLoudDomain
import SwiftData

public enum ListFilter: String, CaseIterable, Sendable {
    case all, estimates, invoices, drafts

    /// What the Documents bar's title names (LIST-07). The owed view is a narrowing of Invoices
    /// with its own words; the words themselves, Estimates or Quotes among them, are the app's.
    public func title(owedOnly: Bool) -> ListTitle {
        if owedOnly { return .unpaidInvoices }
        return switch self {
        case .all: .allDocuments
        case .estimates: .estimates
        case .invoices: .invoices
        case .drafts: .drafts
        }
    }

    /// The filter the title menu checks: the owed view counts as Invoices (LIST-06).
    public func checked(owedOnly: Bool) -> ListFilter { owedOnly ? .invoices : self }
}

/// The Documents bar's title (LIST-07).
public enum ListTitle: Sendable, Equatable {
    case allDocuments, estimates, invoices, drafts, unpaidInvoices
}

public enum DocumentQueries {
    /// LIST-09 order: recent activity, then the newer number, so every device shows the same list.
    public static let listSort: [SortDescriptor<Document>] = [
        SortDescriptor(\.lastActivityAt, order: .reverse),
        SortDescriptor(\.numberValue, order: .reverse),
        SortDescriptor(\.version, order: .reverse),
    ]

    /// The Documents list (LIST-07, LIST-08). Replaced versions and deleted documents never appear.
    /// Estimates and Invoices show finished documents of that type; drafts of both are under Drafts.
    public static func list(filter: ListFilter, query: String = "") -> FetchDescriptor<Document> {
        // The store narrows by up to three words; `matching` checks any others on the rows
        // returned, since a predicate cannot take a list of words of any length. One word alone
        // left every row with a common word to be loaded (measured at 5,000 documents).
        let terms = Search.Terms(query)
        let folded = terms.anchor
        let digits = terms.digits ?? folded
        let (second, third) = terms.alsoNarrowBy
        let deleted = DocumentState.deleted.rawValue
        let replaced = DocumentState.replaced.rawValue
        let draft = DocumentState.draft.rawValue
        let predicate: Predicate<Document>
        switch filter {
        case .all:
            predicate = #Predicate {
                $0.stateRaw != deleted && $0.stateRaw != replaced
                    && (folded.isEmpty || $0.searchText.contains(folded) || $0.searchText.contains(digits))
                    && (second.isEmpty || $0.searchText.contains(second))
                    && (third.isEmpty || $0.searchText.contains(third))
            }
        case .estimates, .invoices:
            // Drafts show under their kind as well as under Drafts (owner, December 14).
            let kind = (filter == .estimates ? DocumentKind.estimate : .invoice).rawValue
            predicate = #Predicate {
                $0.kindRaw == kind && $0.stateRaw != deleted && $0.stateRaw != replaced
                    && (folded.isEmpty || $0.searchText.contains(folded) || $0.searchText.contains(digits))
                    && (second.isEmpty || $0.searchText.contains(second))
                    && (third.isEmpty || $0.searchText.contains(third))
            }
        case .drafts:
            predicate = #Predicate {
                $0.stateRaw == draft
                    && (folded.isEmpty || $0.searchText.contains(folded) || $0.searchText.contains(digits))
                    && (second.isEmpty || $0.searchText.contains(second))
                    && (third.isEmpty || $0.searchText.contains(third))
            }
        }
        return FetchDescriptor(predicate: predicate, sortBy: listSort)
    }

    /// Unpaid invoices, oldest due first: the Owed to you view and the header's sums (LIST-06).
    /// Overdue is worked out by the caller from each due date; it is never stored.
    public static func owed() -> FetchDescriptor<Document> {
        let invoice = DocumentKind.invoice.rawValue
        let unpaid = DocumentState.unpaid.rawValue
        return FetchDescriptor(
            predicate: #Predicate { $0.kindRaw == invoice && $0.stateRaw == unpaid },
            sortBy: [SortDescriptor(\.dueDayRaw), SortDescriptor(\.issueDayRaw), SortDescriptor(\.numberValue)])
    }

    /// Choose an estimate (NEW-04): every estimate that is not deleted or replaced, drafts included.
    public static func estimatePicker(query: String = "") -> FetchDescriptor<Document> {
        let terms = Search.Terms(query)
        let folded = terms.anchor
        let digits = terms.digits ?? folded
        let (second, third) = terms.alsoNarrowBy
        let estimate = DocumentKind.estimate.rawValue
        let deleted = DocumentState.deleted.rawValue
        let replaced = DocumentState.replaced.rawValue
        return FetchDescriptor(
            predicate: #Predicate {
                $0.kindRaw == estimate && $0.stateRaw != deleted && $0.stateRaw != replaced
                    && (folded.isEmpty || $0.searchText.contains(folded) || $0.searchText.contains(digits))
                    && (second.isEmpty || $0.searchText.contains(second))
                    && (third.isEmpty || $0.searchText.contains(third))
            }, sortBy: listSort)
    }

    public static func deleted() -> FetchDescriptor<Document> {
        let deleted = DocumentState.deleted.rawValue
        return FetchDescriptor(
            predicate: #Predicate { $0.stateRaw == deleted }, sortBy: [SortDescriptor(\.deletedAt, order: .reverse)])
    }

    public static func byID(_ id: UUID) -> FetchDescriptor<Document> {
        var descriptor = FetchDescriptor<Document>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return descriptor
    }

    /// The rows of a search: those holding every word, primary matches first, in list order
    /// within each group (LIST-07, LIST-08).
    public static func matching(_ documents: [Document], query: String) -> [Document] {
        let terms = Search.Terms(query)
        guard !terms.isEmpty else { return documents }
        let found = documents.filter { $0.matches(terms) }
        return found.filter { terms.found(in: $0.primarySearchText) }
            + found.filter { !terms.found(in: $0.primarySearchText) }
    }

    /// Recently Deleted shows each deletion as one item (LIFE-07, LIFE-08): a chain deleted
    /// together shows its newest member. A version draft discarded earlier was its own deletion,
    /// so it never hides its original, and the original never hides it.
    public static func recentlyDeletedHeads(_ deleted: [Document]) -> [Document] {
        deleted.filter { document in
            !(document.versions ?? []).contains { $0.state == .deleted && $0.deletedAt == document.deletedAt }
        }
    }
}

/// Owed to you, grouped by currency and never converted (LIST-06).
public struct OwedSummary: Equatable, Sendable {
    public struct Group: Equatable, Sendable {
        public var currency: CurrencyCode
        public var total: Decimal
        public var count: Int
        public var overdueCount: Int
    }

    /// The main group first, then the others with the most invoices first.
    public var groups: [Group]

    public var main: Group? { groups.first }
    public var others: [Group] { Array(groups.dropFirst()) }

    /// `rows` are unpaid invoices as (currency, stored total, overdue). The main currency is the
    /// profile's when anything is owed in it, otherwise the one with the most invoices, ties to the larger total.
    public init(rows: [(currency: CurrencyCode, total: Decimal, isOverdue: Bool)], profileCurrency: CurrencyCode) {
        var byCurrency: [CurrencyCode: Group] = [:]
        for row in rows {
            var group = byCurrency[row.currency] ?? Group(currency: row.currency, total: 0, count: 0, overdueCount: 0)
            group.total += row.total
            group.count += 1
            group.overdueCount += row.isOverdue ? 1 : 0
            byCurrency[row.currency] = group
        }
        let ranked = byCurrency.values.sorted {
            ($0.count, $0.total, $1.currency.identifier) > ($1.count, $1.total, $0.currency.identifier)
        }
        if let preferred = ranked.firstIndex(where: { $0.currency == profileCurrency }) {
            groups = [ranked[preferred]] + ranked.enumerated().filter { $0.offset != preferred }.map(\.element)
        } else {
            groups = ranked
        }
    }
}
