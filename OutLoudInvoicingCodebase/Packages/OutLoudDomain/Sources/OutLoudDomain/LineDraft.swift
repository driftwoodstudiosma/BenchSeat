import Foundation

/// A line while it is in a sheet: the number fields hold the text as typed, so "2." or a pasted
/// "$1,500.00" stays on screen, and the stored line is written once, when the sheet closes, the user switches rows or taps
/// + Another Line (EDIT-13, LINE-10).
public struct LineDraft: Hashable, Sendable {
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    public var quantityText: String
    public var priceText: String
    public var isTaxable: Bool

    public init(_ values: LineValues, currency: CurrencyCode, locale: Locale) {
        description = values.description
        category = values.category
        unit = values.unit
        quantityText = DecimalInput.format(values.quantity, locale: locale)
        priceText = Self.priceText(values.price, currency: currency, locale: locale)
        isTaxable = values.isTaxable
    }

    public func values(currency: CurrencyCode, locale: Locale) -> LineValues {
        LineValues(
            description: description, category: category, unit: unit,
            quantity: DecimalInput.parse(quantityText, locale: locale),
            price: DecimalInput.parse(priceText, locale: locale, fractionDigits: Self.priceDigits(currency)),
            isTaxable: isTaxable)
    }

    /// The keypad bar's +¼, +½ and +1: an empty field counts as 0 (LINE-03).
    public mutating func addToQuantity(_ amount: Decimal, locale: Locale) {
        let current = DecimalInput.parse(quantityText, locale: locale) ?? 0
        quantityText = DecimalInput.format(current + amount, locale: locale)
    }

    /// Changing the category keeps the numbers, moves the charge-by choice only when it must
    /// (LINE-04), and starts Taxable from the category's default (TAX-03).
    public mutating func setCategory(_ newCategory: LineCategory, taxableByDefault: Set<LineCategory>) {
        guard newCategory != category else { return }
        category = newCategory
        unit = unit.adjusted(for: newCategory)
        isTaxable = taxableByDefault.contains(newCategory)
    }

    /// Nothing typed: the new row goes when the sheet closes, with no question (LINE-08).
    public var isCompletelyEmpty: Bool {
        description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && quantityText.isEmpty
            && priceText.isEmpty
    }

    /// Whether a number field may hold this text: empty, a lone decimal separator on the way
    /// to a number, or anything DecimalInput reads. Keeps letters, minus signs and a tenth digit out.
    public static func accepts(quantity text: String, locale: Locale) -> Bool {
        accepts(text, locale: locale, fractionDigits: DecimalInput.maxFractionDigits)
    }

    public static func accepts(price text: String, currency: CurrencyCode, locale: Locale) -> Bool {
        accepts(text, locale: locale, fractionDigits: priceDigits(currency))
    }

    private static func accepts(_ text: String, locale: Locale, fractionDigits: Int) -> Bool {
        if text.isEmpty { return true }
        if fractionDigits > 0, text == (locale.decimalSeparator ?? ".") { return true }
        return DecimalInput.parse(text, locale: locale, fractionDigits: fractionDigits) != nil
    }

    /// A currency with no minor unit takes whole prices only (LINE-10).
    private static func priceDigits(_ currency: CurrencyCode) -> Int {
        currency.minorUnits == 0 ? 0 : DecimalInput.maxFractionDigits
    }

    /// 62.5 reads 62.50 in the field, as money does; a third decimal is kept when there is one.
    private static func priceText(_ price: Decimal?, currency: CurrencyCode, locale: Locale) -> String {
        guard let price else { return "" }
        let shown = min(currency.minorUnits, DecimalInput.maxFractionDigits)
        return price.formatted(
            .number.precision(.fractionLength(shown...DecimalInput.maxFractionDigits)).grouping(.never).locale(locale))
    }
}

extension ValidationIssue {
    /// The field of the line sheet an issue belongs under (VAL-02).
    public enum Field: Sendable { case description, quantity, price }

    public var field: Field {
        switch self {
        case .missingDescription: .description
        case .quantityNotPositive: .quantity
        case .missingPrice, .invalidPrice, .amountTooLarge: .price
        }
    }
}
