import Foundation
import OutLoudDomain
import OutLoudPersistence

/// Everything a row draws, worked out once per row update from stored values. Building it never
/// loads lines (except to name a search match) and never touches files (LIST-12).
struct RowSnapshot: Identifiable, Equatable {
    let id: UUID
    var kind: DocumentKind
    var state: DocumentState
    /// INV-0042, or on a draft Estimate draft.
    var typeLine: String
    /// The number for messages such as INV-0042 marked paid. nil on a draft without one.
    var number: String?
    var title: String
    /// False when the title is a stand-in for a missing customer name.
    var hasCustomer: Bool
    /// The customer's name as typed, trimmed; empty when there is none.
    var customer: String
    var jobLine: String
    var amount: String
    var status: StatusText
    var displayStatus: DisplayStatus
    /// The word a finished estimate was issued with, or the user's word now on a draft.
    var term: DocumentTerm
    /// The user's word now, which a copy takes whatever the original was issued with (NEW-07).
    var copyTerm: DocumentTerm
    /// A finished document that replaced an earlier version (LIFE-09).
    var hasEarlierVersions: Bool
    /// Changes whenever the page miniature would.
    var thumbnailKey: String

    var isDraft: Bool { state == .draft }
    var accessibilityIdentifier: String { "row-\(number ?? "draft-\(title)")" }

    init(
        _ document: Document, term: DocumentTerm, today: Date, calendar: Calendar, locale: Locale,
        query: String = "", reference: String? = nil
    ) {
        id = document.id
        kind = document.kind
        state = document.state
        number = document.number?.display
        thumbnailKey =
            "\(document.id)|\(document.modifiedAt.timeIntervalSinceReferenceDate)|\(document.state == .draft)"
        // A finished estimate, and its version draft, keep the word it was issued with (TERM-05).
        let word = document.fixedTerm ?? term
        self.term = word
        copyTerm = term
        hasEarlierVersions = document.version > 1 && document.state.isFinalized
        let customer = document.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        hasCustomer = !customer.isEmpty
        self.customer = customer
        if document.state == .draft {
            typeLine = document.number?.display ?? document.kind.draftLabel(word)
            title = customer.isEmpty ? String(localized: "No customer yet") : customer
        } else {
            typeLine = document.number?.display ?? ""
            title = customer.isEmpty ? "\(document.kind.title(word)) · \(document.number?.display ?? "")" : customer
        }
        jobLine = document.jobName.isEmpty ? document.address : document.jobName
        amount = document.totalAmount.formatted(.currency(code: document.currencyCode).locale(locale))
        displayStatus = StatusCalculator.status(
            for: document.statusInput, today: CalendarDay(today, calendar: calendar))

        switch document.matchHint(for: query) {
        case .line(let text): status = .match(label: String(localized: "Line:"), text: text)
        case .notes(let text): status = .match(label: String(localized: "Notes:"), text: text)
        case nil:
            status = StatusText(
                displayStatus, endDate: document.endDay, edited: document.modifiedAt, voidedAt: document.voidedAt,
                duplicateNumber: document.duplicateNumberFlag, reference: reference, today: today,
                calendar: calendar, locale: locale)
        }
    }

    /// The whole row as VoiceOver reads it.
    var spoken: String {
        [typeLine, title, jobLine, amount, status.spoken].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
