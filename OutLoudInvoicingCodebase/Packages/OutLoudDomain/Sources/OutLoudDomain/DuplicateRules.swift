import Foundation

/// Who a duplicate is for (NEW-07): the same customer again, or a new one for the same job.
public enum DuplicateRecipient: Sendable {
    case sameCustomer
    case newCustomer
}

/// What a duplicate takes from its original. Dates, numbers, versions and links never come
/// across; those are the store's to set (NEW-07).
public struct CopiedContent: Equatable, Sendable {
    public var customerName: String
    public var customerPhone: String
    public var customerEmail: String
    public var address: String
    public var jobName: String
    public var notes: String
    public var lines: [LineValues]

    public init(
        customerName: String, customerPhone: String, customerEmail: String, address: String, jobName: String,
        notes: String, lines: [LineValues]
    ) {
        self.customerName = customerName
        self.customerPhone = customerPhone
        self.customerEmail = customerEmail
        self.address = address
        self.jobName = jobName
        self.notes = notes
        self.lines = lines
    }

    /// For a new customer the old customer's name and ways to reach them stay behind, so they
    /// never end up on someone else's document; the job and its priced lines come across.
    public func duplicated(for recipient: DuplicateRecipient) -> CopiedContent {
        guard recipient == .newCustomer else { return self }
        var copy = self
        copy.customerName = ""
        copy.customerPhone = ""
        copy.customerEmail = ""
        copy.address = ""
        return copy
    }
}
