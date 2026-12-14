import Foundation

/// Converts between what a number field holds and a Decimal (LINE-10). Fields keep their own
/// text while the user types, so "2." survives a redraw; this only reads it.
public enum DecimalInput {
    public static let maxIntegerDigits = 9
    public static let maxFractionDigits = 3

    /// Accepts the locale's decimal separator; ignores grouping separators, currency symbols and
    /// spaces; rejects negatives and anything else. Pass `fractionDigits: 0` for a price in a
    /// currency with no minor unit, where a decimal separator is not accepted (MONEY-03).
    public static func parse(_ text: String, locale: Locale, fractionDigits: Int = maxFractionDigits) -> Decimal? {
        let decimalSeparator = locale.decimalSeparator ?? "."
        let ignored = ignoredStrings(for: locale, decimalSeparator: decimalSeparator)

        var cleaned = text
        for string in ignored { cleaned = cleaned.replacingOccurrences(of: string, with: "") }
        cleaned = String(
            cleaned.unicodeScalars.filter {
                !$0.properties.isWhitespace && $0.properties.generalCategory != .currencySymbol
            }.map(Character.init))

        let parts = cleaned.components(separatedBy: decimalSeparator)
        guard parts.count <= 2 else { return nil }
        let whole = parts[0]
        let fraction = parts.count == 2 ? parts[1] : ""
        guard parts.count == 1 || fractionDigits > 0 else { return nil }
        guard !(whole.isEmpty && fraction.isEmpty) else { return nil }
        guard whole.allSatisfy(\.isASCIIDigit), fraction.allSatisfy(\.isASCIIDigit) else { return nil }
        guard significantDigits(whole) <= maxIntegerDigits, fraction.count <= fractionDigits else { return nil }

        return Decimal(string: "\(whole.isEmpty ? "0" : whole).\(fraction.isEmpty ? "0" : fraction)", locale: posix)
    }

    /// Field text for a stored value: the locale's separator, no grouping, no trailing zeros.
    public static func format(_ value: Decimal?, locale: Locale) -> String {
        guard let value else { return "" }
        return value.formatted(
            .number.precision(.fractionLength(0...maxFractionDigits)).grouping(.never).locale(locale))
    }

    private static let posix = Locale(identifier: "en_US_POSIX")

    private static func ignoredStrings(for locale: Locale, decimalSeparator: String) -> [String] {
        var strings: [String] = []
        if let grouping = locale.groupingSeparator, grouping != decimalSeparator { strings.append(grouping) }
        // Multi-letter symbols such as "MX$" or "CHF" are not caught by the currency-symbol category.
        if let symbol = locale.currencySymbol, !symbol.contains(decimalSeparator) { strings.append(symbol) }
        return strings
    }

    private static func significantDigits(_ whole: String) -> Int {
        whole.drop { $0 == "0" }.count
    }
}

extension Character {
    fileprivate var isASCIIDigit: Bool { isASCII && isNumber }
}
