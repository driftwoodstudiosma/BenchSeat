import Foundation

/// What Replace with New Version says before it makes a draft (LIFE-05). The wording lives
/// with the screen; this decides which message applies and what it names.
public struct NewVersionQuestion: Equatable, Sendable {
    public enum Original: Equatable, Sendable {
        /// A paid invoice: it stays Paid until the new version is finalized, then that is Unpaid.
        case paid
        /// An accepted or declined estimate: it keeps its status until the new version is
        /// finalized, then that is Open.
        case accepted, declined
        /// Unpaid, overdue, open or expired: it stays as it is.
        case sent
    }

    /// INV-0041, or INV-0041 v2 for a version of a version.
    public var number: String
    /// The label the new version gets: v2, or v3 after a second version.
    public var nextVersion: String
    public var original: Original
    /// nil when the document has no customer name: the message then says "your customer".
    public var customer: String?

    /// nil when the document cannot have a new version (LIFE-04).
    public init?(kind: DocumentKind, state: DocumentState, number: DocumentNumber, customerName: String) {
        guard StateMachine.canApply(.newVersion, kind: kind, state: state) else { return nil }
        self.number = number.display
        nextVersion = "v\(number.version + 1)"
        original =
            switch state {
            case .paid: .paid
            case .accepted: .accepted
            case .declined: .declined
            default: .sent
            }
        let name = customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        customer = name.isEmpty ? nil : name
    }
}

/// What Start Invoice says when the estimate already has an invoice (NEW-06, screen 11b): the
/// invoice's status and stored amount, so the user sees they would bill the job twice.
public struct InvoiceAgainQuestion: Equatable, Sendable {
    public enum Invoice: Equatable, Sendable {
        case unpaid(Money)
        case overdue(Money)
        /// `on` is nil only for a paid invoice with no recorded date, which then reads by its amount.
        case paid(on: Date?, Money)
        /// The invoice is still a draft: there is nothing billed yet.
        case draft
    }

    public var invoice: Invoice
    /// nil when the estimate has no customer name.
    public var customer: String?

    /// `total` is the invoice's stored total in its own currency (MONEY-03, SYNC-06), never its lines.
    public init(
        invoiceState: DocumentState, issueDate: Date?, dueDate: Date?, paidAt: Date?, total: Money,
        customerName: String, today: Date, calendar: Calendar
    ) {
        let status = StatusCalculator.status(
            for: StatusInput(state: invoiceState, issueDate: issueDate, endDate: dueDate, paidAt: paidAt),
            today: today, calendar: calendar)
        invoice =
            switch status {
            case .overdue: .overdue(total)
            case .paid(let date): .paid(on: date, total)
            case .draft: .draft
            default: .unpaid(total)
            }
        let name = customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        customer = name.isEmpty ? nil : name
    }
}
