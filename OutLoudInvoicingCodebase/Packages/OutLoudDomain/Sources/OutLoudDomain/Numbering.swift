import Foundation

public struct DocumentNumber: Hashable, Codable, Sendable {
    public var prefix: String
    public var value: Int
    /// 1 is the original, shown with no label.
    public var version: Int

    public init(prefix: String, value: Int, version: Int = 1) {
        self.prefix = prefix
        self.value = value
        self.version = version
    }

    /// "INV-0042", "INV-0042 v2". Four digits at least, more after 9999 (NUM-01).
    public var display: String {
        version > 1 ? "\(base) v\(version)" : base
    }

    /// The number without its version label, as an invoice's Re: line shows its source.
    public var base: String {
        "\(prefix)-\(NumberAllocator.padded(value))"
    }
}

/// TD-03: the number is taken on the device that finalizes. Nothing renumbers afterwards.
public enum NumberAllocator {
    /// `highestUsed` survives purged deletions, so a number is never reused (NUM-06).
    public static func next(highestUsed: Int, configuredNext: Int) -> Int {
        max(highestUsed + 1, configuredNext)
    }

    /// The lowest value Settings accepts for Next number (NUM-03).
    public static func lowestAllowedNext(highestUsed: Int) -> Int {
        highestUsed + 1
    }

    /// Two devices' highest-used values merge by maximum, never by later save (NUM-06).
    public static func mergedHighestUsed(_ a: Int, _ b: Int) -> Int {
        max(a, b)
    }

    public static func padded(_ value: Int) -> String {
        let digits = String(value)
        return String(repeating: "0", count: max(0, 4 - digits.count)) + digits
    }

    /// Reads the Next number field: digits only, 1 to 9 of them, at least 1 (NUM-03).
    public static func parseNextNumber(_ text: String) -> Int? {
        guard (1...9).contains(text.count), text.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        guard let value = Int(text), value >= 1 else { return nil }
        return value
    }
}

public enum PrefixIssue: Equatable, Sendable {
    case empty, tooLong, invalidCharacters, sameAsOtherKind
}

public enum PrefixValidator {
    public static let maxLength = 6

    /// Saved in capitals (NUM-04).
    public static func normalized(_ text: String) -> String {
        text.uppercased()
    }

    /// `otherKindPrefix` is the other document type's prefix, which this one may not equal.
    public static func issue(for text: String, otherKindPrefix: String) -> PrefixIssue? {
        let prefix = normalized(text)
        if prefix.isEmpty { return .empty }
        if prefix.count > maxLength { return .tooLong }
        guard prefix.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else { return .invalidCharacters }
        if prefix == normalized(otherKindPrefix) { return .sameAsOtherKind }
        return nil
    }

    /// The estimate prefix after an Estimate or Quote switch: it follows the word only while the
    /// user has not set their own (TERM-04), and never onto the invoice prefix, which estimates may
    /// not share (NUM-04): then it stays as it was.
    public static func estimatePrefix(
        current: String, isDefault: Bool, term: DocumentTerm, invoicePrefix: String
    ) -> String {
        guard isDefault, normalized(term.defaultPrefix) != normalized(invoicePrefix) else { return current }
        return term.defaultPrefix
    }
}
