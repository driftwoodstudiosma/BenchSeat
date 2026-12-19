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

/// A number whose last document was removed for good. It stays used, so it is never issued
/// again (NUM-06). Kept with the synced settings.
public struct RetiredNumber: Hashable, Codable, Sendable {
    public var kind: DocumentKind
    public var prefix: String
    public var value: Int

    public init(kind: DocumentKind, prefix: String, value: Int) {
        self.kind = kind
        self.prefix = prefix
        self.value = value
    }
}

/// TD-03: the number is taken on the device that finalizes. Nothing renumbers afterwards.
public enum NumberAllocator {
    public static let maxNextNumberDigits = 7

    /// The number a finalize takes (NUM-02): the first at or above `start` that is not in `used`,
    /// the numbers this type already used with the prefix. Next Number is a setting, never a limit.
    public static func firstUnused(from start: Int, used: Set<Int>) -> Int {
        var candidate = max(start, 1)
        while used.contains(candidate) { candidate += 1 }
        return candidate
    }

    public static func padded(_ value: Int) -> String {
        let digits = String(value)
        return String(repeating: "0", count: max(0, 4 - digits.count)) + digits
    }

    /// How many digits Next Number takes: seven, or the saved value's own length when counting has
    /// already carried it past that, so it can still be edited (NUM-03).
    public static func digitLimit(saved: Int?) -> Int {
        max(maxNextNumberDigits, saved.map { String($0).count } ?? 0)
    }

    /// What the Next Number field keeps of typed or pasted text: its digits, in any script, up to
    /// the limit. `overflowed` is true when a digit did not fit.
    public static func typedNextNumber(_ text: String, saved: Int? = nil) -> (text: String, overflowed: Bool) {
        let digits = DigitInput.digitsOnly(text)
        let limit = digitLimit(saved: saved)
        return (String(digits.prefix(limit)), digits.count > limit)
    }

    /// Reads the Next Number field: digits only, at least 1, leading zeros ignored (NUM-03).
    public static func parseNextNumber(_ text: String, saved: Int? = nil) -> Int? {
        let digits = DigitInput.western(text)
        guard !digits.isEmpty, digits.count <= digitLimit(saved: saved),
            digits.allSatisfy({ $0.isASCII && $0.isNumber })
        else { return nil }
        guard let value = Int(digits), value >= 1 else { return nil }
        return value
    }
}

public enum PrefixIssue: Equatable, Sendable {
    case empty, tooLong, invalidCharacters, sameAsOtherKind
    /// Only digits and longer than four: it would read as part of the number.
    case digitsTooLong
    /// DRAFT, VOID or PAID, which the app prints on documents itself.
    case reserved
    /// The other document type finalized a document with it, so the two would share printed numbers.
    case usedByOtherKind
}

public enum PrefixValidator {
    public static let maxLength = 6
    public static let maxDigitsOnlyLength = 4
    public static let reserved: Set<String> = ["DRAFT", "VOID", "PAID"]

    /// Saved in capitals (NUM-04).
    public static func normalized(_ text: String) -> String {
        text.uppercased()
    }

    /// What the Prefix field keeps of typed, pasted or dictated text: capitals, A to Z and 0 to 9,
    /// six characters. Anything else never goes in (NUM-04).
    public static func typed(_ text: String) -> String {
        String(normalized(text).filter(isAllowed).prefix(maxLength))
    }

    /// `otherKindPrefix` is the other document type's prefix now, and `otherKindUsed` every prefix
    /// it has finalized a document with; this type may use none of them.
    public static func issue(
        for text: String, otherKindPrefix: String, otherKindUsed: Set<String> = []
    ) -> PrefixIssue? {
        let prefix = normalized(text)
        if prefix.isEmpty { return .empty }
        if prefix.count > maxLength { return .tooLong }
        guard prefix.allSatisfy(isAllowed) else { return .invalidCharacters }
        if prefix.allSatisfy(\.isNumber), prefix.count > maxDigitsOnlyLength { return .digitsTooLong }
        if reserved.contains(prefix) { return .reserved }
        if prefix == normalized(otherKindPrefix) { return .sameAsOtherKind }
        if otherKindUsed.contains(where: { normalized($0) == prefix }) { return .usedByOtherKind }
        return nil
    }

    /// The estimate prefix after an Estimate or Quote switch: it follows the word only while the
    /// user has not set their own (TERM-04), and never onto the invoice prefix or one invoices
    /// have used before, which estimates may not share (NUM-04): then it stays as it was.
    public static func estimatePrefix(
        current: String, isDefault: Bool, term: DocumentTerm, invoicePrefix: String, invoiceUsed: Set<String> = []
    ) -> String {
        let wanted = normalized(term.defaultPrefix)
        guard isDefault, wanted != normalized(invoicePrefix),
            !invoiceUsed.contains(where: { normalized($0) == wanted })
        else { return current }
        return term.defaultPrefix
    }

    private static func isAllowed(_ character: Character) -> Bool {
        character.isASCII && (character.isLetter || character.isNumber)
    }
}
