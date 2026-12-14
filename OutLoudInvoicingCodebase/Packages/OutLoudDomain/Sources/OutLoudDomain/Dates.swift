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

/// The due or valid-until date while it still follows the document's terms (DATE-02, DATE-04).
/// Called with today's date on a draft and with the finalize date at finalize, which is why a
/// draft finalized a week late still gives the customer the full period.
public enum EndDateResolver {
    /// nil means Due on receipt.
    public static func dueDate(issueDate: Date, terms: PaymentTerms, calendar: Calendar) -> Date? {
        switch terms {
        case .dueOnReceipt: nil
        case .days(let days): adding(days, to: issueDate, calendar: calendar)
        }
    }

    /// nil means No end date.
    public static func validUntil(issueDate: Date, period: ValidityPeriod, calendar: Calendar) -> Date? {
        switch period {
        case .none: nil
        case .days(let days): adding(days, to: issueDate, calendar: calendar)
        }
    }

    private static func adding(_ days: Int, to date: Date, calendar: Calendar) -> Date? {
        calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: date))
    }
}

/// What a row or a document screen shows. Overdue and Expired exist only here: they are worked
/// out from dates and never stored (DATE-03, DATE-04).
public enum DisplayStatus: Equatable, Sendable {
    case draft
    case open, expired
    case accepted(Date?), declined(Date?)
    case unpaid(daysSinceIssue: Int)
    case overdue(daysPastDue: Int)
    case paid(Date?)
    case void, replaced, deleted
}

public struct StatusInput: Equatable, Sendable {
    public var state: DocumentState
    public var issueDate: Date?
    /// Due date for an invoice (nil: due on receipt); valid-until for an estimate (nil: no end date).
    public var endDate: Date?
    public var acceptedAt: Date?
    public var declinedAt: Date?
    public var paidAt: Date?

    public init(
        state: DocumentState, issueDate: Date? = nil, endDate: Date? = nil,
        acceptedAt: Date? = nil, declinedAt: Date? = nil, paidAt: Date? = nil
    ) {
        self.state = state
        self.issueDate = issueDate
        self.endDate = endDate
        self.acceptedAt = acceptedAt
        self.declinedAt = declinedAt
        self.paidAt = paidAt
    }
}

public enum StatusCalculator {
    /// `today` and `calendar` are passed in so tests can move the clock and the time zone, and so
    /// callers can work the status out again when either changes (DATE-03).
    public static func status(for input: StatusInput, today: Date, calendar: Calendar) -> DisplayStatus {
        switch input.state {
        case .draft: return .draft
        case .accepted: return .accepted(input.acceptedAt)
        case .declined: return .declined(input.declinedAt)
        case .paid: return .paid(input.paidAt)
        case .void: return .void
        case .replaced: return .replaced
        case .deleted: return .deleted
        case .open:
            // Only open estimates expire, from the day after the valid-until date (LIFE-03).
            guard let validUntil = input.endDate else { return .open }
            return days(from: validUntil, to: today, calendar: calendar) > 0 ? .expired : .open
        case .unpaid:
            let issue = input.issueDate ?? today
            // Due on receipt is overdue after the issue date (DATE-03).
            let pastDue = days(from: input.endDate ?? issue, to: today, calendar: calendar)
            if pastDue > 0 { return .overdue(daysPastDue: pastDue) }
            return .unpaid(daysSinceIssue: max(0, days(from: issue, to: today, calendar: calendar)))
        }
    }

    /// Whole calendar days, so an invoice due March 16 is Unpaid all of March 16 in the user's time zone.
    public static func days(from start: Date, to end: Date, calendar: Calendar) -> Int {
        let from = calendar.startOfDay(for: start)
        let to = calendar.startOfDay(for: end)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }
}
