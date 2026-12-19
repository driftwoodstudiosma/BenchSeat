import Foundation

public enum PaymentTerms: Hashable, Codable, Sendable {
    case dueOnReceipt
    case days(Int)

    public static let initial = PaymentTerms.days(15)
}

public enum ValidityPeriod: Hashable, Codable, Sendable {
    case none
    case days(Int)

    public static let initial = ValidityPeriod.days(30)
}

/// The due or valid-until day while it still follows the document's terms (DATE-02, DATE-04).
/// Called with today on a draft and with the issue day at finalize, which is why a draft
/// finalized a week late still gives the customer the full period.
public enum EndDateResolver {
    /// nil means Due on receipt.
    public static func dueDay(issueDay: CalendarDay, terms: PaymentTerms) -> CalendarDay? {
        switch terms {
        case .dueOnReceipt: nil
        case .days(let days): issueDay.adding(days: days)
        }
    }

    /// nil means No end date.
    public static func validUntil(issueDay: CalendarDay, period: ValidityPeriod) -> CalendarDay? {
        switch period {
        case .none: nil
        case .days(let days): issueDay.adding(days: days)
        }
    }
}

/// What a row or a document screen shows. Overdue and Expired exist only here: they are worked
/// out from days and never stored (DATE-03, DATE-04).
public enum DisplayStatus: Equatable, Sendable {
    case draft
    case open, expired
    case accepted(CalendarDay?), declined(CalendarDay?)
    case unpaid(daysSinceIssue: Int)
    case overdue(daysPastDue: Int)
    case paid(CalendarDay?)
    case void, replaced, deleted
}

public struct StatusInput: Equatable, Sendable {
    public var state: DocumentState
    public var issueDay: CalendarDay?
    /// Due day for an invoice (nil: due on receipt); valid-until for an estimate (nil: no end date).
    public var endDay: CalendarDay?
    public var acceptedDay: CalendarDay?
    public var declinedDay: CalendarDay?
    public var paidDay: CalendarDay?

    public init(
        state: DocumentState, issueDay: CalendarDay? = nil, endDay: CalendarDay? = nil,
        acceptedDay: CalendarDay? = nil, declinedDay: CalendarDay? = nil, paidDay: CalendarDay? = nil
    ) {
        self.state = state
        self.issueDay = issueDay
        self.endDay = endDay
        self.acceptedDay = acceptedDay
        self.declinedDay = declinedDay
        self.paidDay = paidDay
    }
}

public enum StatusCalculator {
    /// `today` is the device's current day, passed in so tests can move the clock and so callers
    /// work the status out again when the day or the time zone changes (DATE-03). The document's
    /// own days never move with the zone.
    public static func status(for input: StatusInput, today: CalendarDay) -> DisplayStatus {
        switch input.state {
        case .draft: return .draft
        case .accepted: return .accepted(input.acceptedDay)
        case .declined: return .declined(input.declinedDay)
        case .paid: return .paid(input.paidDay)
        case .void: return .void
        case .replaced: return .replaced
        case .deleted: return .deleted
        case .open:
            // Only open estimates expire, from the day after the valid-until day (LIFE-03).
            guard let validUntil = input.endDay else { return .open }
            return today > validUntil ? .expired : .open
        case .unpaid:
            let issue = input.issueDay ?? today
            // Due on receipt is overdue after the issue day (DATE-03).
            let pastDue = (input.endDay ?? issue).days(to: today)
            if pastDue > 0 { return .overdue(daysPastDue: pastDue) }
            return .unpaid(daysSinceIssue: max(0, issue.days(to: today)))
        }
    }
}
