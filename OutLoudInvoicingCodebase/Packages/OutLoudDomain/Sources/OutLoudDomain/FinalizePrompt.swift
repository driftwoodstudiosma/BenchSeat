import Foundation

/// The names a draft is finalized without (SEND-10). A logo alone counts as a business name
/// (EDIT-06); a customer address with no customer name does not count as a customer.
public enum MissingNames: Equatable, Sendable {
    case none
    case business
    case customer
    case both

    /// With Remind If No Customer off (SET-03) the customer is never reported missing.
    public init(customerName: String, businessIsMissing: Bool, remindMissingCustomer: Bool) {
        let customer = remindMissingCustomer && customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        self =
            switch (businessIsMissing, customer) {
            case (true, true): .both
            case (true, false): .business
            case (false, true): .customer
            case (false, false): .none
            }
    }
}

/// What the finalize confirmation says and offers (SEND-02, SEND-10). A pure function of the
/// draft and the settings, so every combination can be tested; the wording lives with the screen.
public struct FinalizePrompt: Equatable, Sendable {
    public enum Note: Equatable, Sendable {
        /// The date the user picked is before the issue date. `fallback` is the default worked
        /// out from the issue date; nil is No end date or Due on receipt.
        case pastEndDate(picked: Date, fallback: Date?)
        case zeroTotal
    }

    public enum Action: Equatable, Sendable {
        case finalize
        case useDefaultDateAndFinalize
        case keepDateAndFinalize
        /// Opens the company profile; nothing is finalized.
        case addBusinessName
        /// Back to the editor at the customer name; nothing is finalized.
        case addCustomer
        /// The company profile, then the editor at the customer name; nothing is finalized.
        case addBusinessAndCustomer
    }

    public struct Input: Equatable, Sendable {
        public var customerName: String
        public var remindMissingCustomer: Bool
        /// The profile has no name and no logo (EDIT-06).
        public var businessIsMissing: Bool
        public var endDatePickedByUser: Bool
        public var endDate: Date?
        /// The end date the document's default would give from the issue date.
        public var defaultEndDate: Date?
        public var issueDate: Date
        /// The state of the version this draft replaces; nil when it is not a new version.
        public var replacing: DocumentState?
        public var total: Decimal

        public init(
            customerName: String, remindMissingCustomer: Bool, businessIsMissing: Bool, endDatePickedByUser: Bool,
            endDate: Date?, defaultEndDate: Date?, issueDate: Date, replacing: DocumentState?, total: Decimal
        ) {
            self.customerName = customerName
            self.remindMissingCustomer = remindMissingCustomer
            self.businessIsMissing = businessIsMissing
            self.endDatePickedByUser = endDatePickedByUser
            self.endDate = endDate
            self.defaultEndDate = defaultEndDate
            self.issueDate = issueDate
            self.replacing = replacing
            self.total = total
        }
    }

    /// Set on a new version: the message then says what it replaces (LIFE-05).
    public var replacing: DocumentState?
    /// Asked first, on its own, with `nameActions`; the rest waits for its Finalize.
    public var missing: MissingNames
    public var notes: [Note]
    /// The missing-name question's two buttons, Finalize first; empty when nothing is missing.
    public var nameActions: [Action]
    /// The confirmation's buttons, in the order shown. Cancel always follows and is not listed.
    public var actions: [Action]

    public init(_ input: Input, calendar: Calendar) {
        replacing = input.replacing
        missing = MissingNames(
            customerName: input.customerName, businessIsMissing: input.businessIsMissing,
            remindMissingCustomer: input.remindMissingCustomer)
        nameActions =
            switch missing {
            case .none: []
            case .business: [.finalize, .addBusinessName]
            case .customer: [.finalize, .addCustomer]
            case .both: [.finalize, .addBusinessAndCustomer]
            }
        var notes: [Note] = []
        // A date on the issue date itself is not past. A date that follows the default is
        // worked out again at finalize, so it can never be past.
        var datePassed = false
        if input.endDatePickedByUser, let picked = input.endDate,
            StatusCalculator.days(from: picked, to: input.issueDate, calendar: calendar) > 0
        {
            datePassed = true
            notes.append(.pastEndDate(picked: picked, fallback: input.defaultEndDate))
        }
        if input.total == 0 { notes.append(.zeroTotal) }
        self.notes = notes
        actions = datePassed ? [.useDefaultDateAndFinalize, .keepDateAndFinalize] : [.finalize]
    }

    /// The passed-date question still has to be answered after the missing-name question's Finalize.
    public var asksAboutDate: Bool { actions.contains(.keepDateAndFinalize) }
}
