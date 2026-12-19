import Foundation

/// What a draft is finalized without (SEND-10). The sender counts as missing only when nothing
/// on the page says who sent it (`SenderIdentity`); a customer address with no customer name
/// does not count as a customer.
public enum MissingNames: Equatable, Sendable {
    case none
    case business
    case customer
    case both

    /// With Remind If No Customer off (SET-03) the customer is never reported missing.
    public init(customerName: String, senderIsMissing: Bool, remindMissingCustomer: Bool) {
        let customer = remindMissingCustomer && customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        self =
            switch (senderIsMissing, customer) {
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
        case pastEndDate(picked: CalendarDay, fallback: CalendarDay?)
        case zeroTotal
        /// The device's date is before a document already finalized, so it is probably set
        /// wrong, and it is about to be printed for good. A date set ahead cannot be told.
        case deviceDateBefore(today: CalendarDay, number: String, issued: CalendarDay)
    }

    public enum Action: Equatable, Sendable {
        case finalize
        case useDefaultDateAndFinalize
        case keepDateAndFinalize
        /// Opens the company profile; nothing is finalized.
        case addBusinessDetails
        /// Back to the editor at the customer name; nothing is finalized.
        case addCustomer
        /// The company profile, then the editor at the customer name; nothing is finalized.
        case addBusinessAndCustomer
        /// Back to the editor with the first unfinished line open; nothing is finalized.
        case fixUnfinishedLines
        /// Finalize, and turn Remind If No Customer off as the button is tapped (SEND-10).
        case finalizeAndStopAsking
    }

    public struct Input: Equatable, Sendable {
        public var customerName: String
        public var remindMissingCustomer: Bool
        /// Nothing in the profile says who sent it: no name, logo, address, phone or email (`SenderIdentity`).
        public var senderIsMissing: Bool
        public var endDatePickedByUser: Bool
        public var endDay: CalendarDay?
        /// The end day the document's default would give from the issue day.
        public var defaultEndDay: CalendarDay?
        /// Today, which finalize prints as the issue date.
        public var issueDay: CalendarDay
        /// The newest finalized document of the same type: its number and issue day.
        public var newestFinalized: Newest?
        /// The state of the version this draft replaces; nil when it is not a new version.
        public var replacing: DocumentState?
        public var total: Decimal
        /// Lines with no description, price or quantity (VAL-04).
        public var unfinishedLineCount: Int

        public struct Newest: Equatable, Sendable {
            public var number: String
            public var issueDay: CalendarDay

            public init(number: String, issueDay: CalendarDay) {
                self.number = number
                self.issueDay = issueDay
            }
        }

        public init(
            customerName: String, remindMissingCustomer: Bool, senderIsMissing: Bool, endDatePickedByUser: Bool,
            endDay: CalendarDay?, defaultEndDay: CalendarDay?, issueDay: CalendarDay, replacing: DocumentState?,
            total: Decimal, unfinishedLineCount: Int = 0, newestFinalized: Newest? = nil
        ) {
            self.customerName = customerName
            self.remindMissingCustomer = remindMissingCustomer
            self.senderIsMissing = senderIsMissing
            self.endDatePickedByUser = endDatePickedByUser
            self.endDay = endDay
            self.defaultEndDay = defaultEndDay
            self.issueDay = issueDay
            self.newestFinalized = newestFinalized
            self.replacing = replacing
            self.total = total
            self.unfinishedLineCount = unfinishedLineCount
        }
    }

    /// Set on a new version: the message then says what it replaces (LIFE-05).
    public var replacing: DocumentState?
    /// Asked first of all, on its own, with `unfinishedActions`; 0 skips it.
    public var unfinishedLineCount: Int
    /// The unfinished-lines question's two buttons, Finalize first; empty when every line is finished.
    public var unfinishedActions: [Action]
    /// Asked next, on its own, with `nameActions`; the rest waits for its Finalize.
    public var missing: MissingNames
    public var notes: [Note]
    /// The missing-name question's two buttons, Finalize first; empty when nothing is missing.
    public var nameActions: [Action]
    /// The confirmation's buttons, in the order shown. Cancel always follows and is not listed.
    public var actions: [Action]

    public init(_ input: Input) {
        replacing = input.replacing
        unfinishedLineCount = max(0, input.unfinishedLineCount)
        unfinishedActions = unfinishedLineCount > 0 ? [.finalize, .fixUnfinishedLines] : []
        missing = MissingNames(
            customerName: input.customerName, senderIsMissing: input.senderIsMissing,
            remindMissingCustomer: input.remindMissingCustomer)
        nameActions =
            switch missing {
            case .none: []
            case .business: [.finalize, .addBusinessDetails]
            // Only where the customer alone is missing: the business question is never switched off.
            case .customer: [.finalize, .addCustomer, .finalizeAndStopAsking]
            case .both: [.finalize, .addBusinessAndCustomer]
            }
        var notes: [Note] = []
        // A date on the issue date itself is not past. A date that follows the default is
        // worked out again at finalize, so it can never be past.
        var datePassed = false
        if input.endDatePickedByUser, let picked = input.endDay, picked < input.issueDay {
            datePassed = true
            notes.append(.pastEndDate(picked: picked, fallback: input.defaultEndDay))
        }
        if let newest = input.newestFinalized, input.issueDay < newest.issueDay {
            notes.append(.deviceDateBefore(today: input.issueDay, number: newest.number, issued: newest.issueDay))
        }
        // Unfinished lines are often why the total is 0, and the first question already said so.
        if input.total == 0, unfinishedLineCount == 0 { notes.append(.zeroTotal) }
        self.notes = notes
        actions = datePassed ? [.useDefaultDateAndFinalize, .keepDateAndFinalize] : [.finalize]
    }

    /// The missing-name question still has to be answered after the unfinished-lines question's Finalize.
    public var asksAboutNames: Bool { missing != .none }

    /// The passed-date question still has to be answered after the missing-name question's Finalize.
    public var asksAboutDate: Bool { actions.contains(.keepDateAndFinalize) }
}
