import Foundation

/// What the finalize confirmation says and offers (SEND-02, SEND-10). A pure function of the
/// draft and the settings, so every combination can be tested; the wording lives with the screen.
public struct FinalizePrompt: Equatable, Sendable {
    public enum Note: Equatable, Sendable {
        case missingCustomer
        case missingBusiness
        /// The date the user picked is before the issue date. `fallback` is the default worked
        /// out from the issue date; nil is No end date or Due on receipt.
        case pastEndDate(picked: Date, fallback: Date?)
        case zeroTotal
    }

    public enum Action: Equatable, Sendable {
        case finalize
        /// Finalizes and turns off Remind if no customer (SET-03).
        case finalizeAndStopReminding
        case useDefaultDateAndFinalize
        case keepDateAndFinalize
        /// Opens the company profile; nothing is finalized.
        case addBusinessName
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
    public var notes: [Note]
    /// In the order shown. Cancel always follows and is not listed.
    public var actions: [Action]

    public init(_ input: Input, calendar: Calendar) {
        replacing = input.replacing
        var notes: [Note] = []
        let noCustomer = input.customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let remindsCustomer = noCustomer && input.remindMissingCustomer
        if remindsCustomer { notes.append(.missingCustomer) }
        if input.businessIsMissing { notes.append(.missingBusiness) }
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

        var actions: [Action]
        if datePassed {
            actions = [.useDefaultDateAndFinalize, .keepDateAndFinalize]
        } else if remindsCustomer, !input.businessIsMissing {
            actions = [.finalize, .finalizeAndStopReminding]
        } else {
            actions = [.finalize]
        }
        if input.businessIsMissing { actions.append(.addBusinessName) }
        self.actions = actions
    }
}
