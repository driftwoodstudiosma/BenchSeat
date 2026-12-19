import Foundation

/// The most text each field holds, counted in characters as the user sees them, never bytes.
/// A field stops taking text at its limit, and the store cuts text that arrives another way
/// (a duplicate, Describe the Job, sync) to the same length, so no route is longer than another.
public enum TextLimit {
    /// Customer name, job name and business name.
    public static let name = 100
    /// A customer's or the business's address.
    public static let address = 250
    public static let lineDescription = 500
    public static let notes = 4000
    public static let paymentInstructions = 1000
    /// Phone, email and website.
    public static let contact = 100
    public static let idLabel = 16
    public static let idNumber = 40
    public static let taxLabel = 24
}

public enum TextRules {
    public static func limited(_ text: String, to limit: Int) -> String {
        text.count > limit ? String(text.prefix(limit)) : text
    }

    /// A one-line field as it is saved: a pasted line break or tab becomes a single space, so a
    /// name never breaks a list row or a file name in two.
    public static func oneLine(_ text: String, limit: Int) -> String {
        let joined =
            text.contains(where: isBreak)
            ? text.split(whereSeparator: isBreak).joined(separator: " ") : text
        return limited(joined, to: limit)
    }

    /// A field of several lines as it is saved: no blank lines or spaces before or after it.
    /// Done at save, never while typing, so the cursor is not moved.
    public static func block(_ text: String, limit: Int) -> String {
        limited(text.trimmingCharacters(in: .whitespacesAndNewlines), to: limit)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func isBreak(_ character: Character) -> Bool {
        character.isNewline || character == "\t"
    }
}

/// A unit price as it is written beside an amount (EDIT-07, PDF-04): the currency's own decimals
/// at least, and as many as were typed, up to three, so 100 ft at $0.125 multiplies out to the
/// amount printed next to it. Amounts and totals keep the currency's decimals.
public enum RateFormatter {
    public static func string(_ price: Decimal, currency: CurrencyCode, locale: Locale) -> String {
        let least = currency.minorUnits
        let most = max(least, min(DecimalInput.maxFractionDigits, price.fractionDigitCount))
        return price.formatted(
            .currency(code: currency.identifier).precision(.fractionLength(least...most)).locale(locale))
    }
}
