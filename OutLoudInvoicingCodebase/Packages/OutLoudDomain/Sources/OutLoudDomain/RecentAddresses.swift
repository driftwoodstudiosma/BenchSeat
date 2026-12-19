import Foundation

/// An address on one of the user's documents, and when that document was last changed.
public struct AddressUse: Equatable, Sendable {
    public var address: String
    public var customerName: String
    public var usedAt: Date

    public init(address: String, customerName: String, usedAt: Date) {
        self.address = address
        self.customerName = customerName
        self.usedAt = usedAt
    }
}

/// An address offered before anything is typed, and whether it is this customer's own (EDIT-05).
public struct RecentAddress: Equatable, Sendable {
    public var address: String
    public var usedAt: Date
    public var isThisCustomers: Bool

    public init(address: String, usedAt: Date, isThisCustomers: Bool) {
        self.address = address
        self.usedAt = usedAt
        self.isThisCustomers = isThisCustomers
    }

    /// The street on the first line; the town and the rest on the second.
    public var parts: AddressParts { AddressParts(address) }
}

/// The empty Address field's list (EDIT-05): this customer's last address first, then the most
/// recently used others, without repeats.
public enum RecentAddresses {
    public static let limit = 3

    /// `uses` come most recent first, from the user's own documents only (PRIV-01).
    public static func ranked(_ uses: [AddressUse], customer: String) -> [RecentAddress] {
        let customerKey = key(customer)
        var ranked: [RecentAddress] = []
        var seen: Set<String> = []
        if !customerKey.isEmpty,
            let own = uses.first(where: { key($0.customerName) == customerKey && !key($0.address).isEmpty })
        {
            seen.insert(key(own.address))
            ranked.append(RecentAddress(address: trimmed(own.address), usedAt: own.usedAt, isThisCustomers: true))
        }
        for use in uses where ranked.count < limit {
            let addressKey = key(use.address)
            guard !addressKey.isEmpty, seen.insert(addressKey).inserted else { continue }
            ranked.append(RecentAddress(address: trimmed(use.address), usedAt: use.usedAt, isThisCustomers: false))
        }
        return ranked
    }

    /// Spaces at the ends and letter case don't make a different customer or address; a line
    /// break and a comma don't make a different address.
    static func key(_ text: String) -> String {
        trimmed(text).replacingOccurrences(of: "\n", with: ", ").lowercased()
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// An address split for a suggestion row: the street, then the town and whatever follows.
public struct AddressParts: Equatable, Sendable {
    public var street: String
    public var town: String

    public init(_ address: String) {
        let text = address.trimmingCharacters(in: .whitespacesAndNewlines)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: true)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        if lines.count > 1 {
            street = lines[0]
            town = lines.dropFirst().joined(separator: ", ")
        } else if let comma = text.firstIndex(of: ",") {
            street = text[..<comma].trimmingCharacters(in: .whitespaces)
            town = text[text.index(after: comma)...].trimmingCharacters(in: .whitespaces)
        } else {
            street = text
            town = ""
        }
    }
}
