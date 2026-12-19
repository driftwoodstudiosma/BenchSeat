import Foundation

public enum LineCategory: String, Codable, CaseIterable, Sendable {
    case labor, materials, other
}

public enum LineUnit: String, Codable, CaseIterable, Sendable {
    case hours, days, each, feet, squareFeet, flat

    public var usesQuantity: Bool { self != .flat }

    /// Charge-by choices offered for a category, in display order (LINE-11).
    public static func choices(for category: LineCategory) -> [LineUnit] {
        switch category {
        case .labor: [.hours, .days, .flat]
        case .materials: [.each, .feet, .squareFeet, .flat]
        case .other: [.each, .flat]
        }
    }

    public static func defaultUnit(for category: LineCategory) -> LineUnit {
        switch category {
        case .labor: .hours
        case .materials: .each
        case .other: .flat
        }
    }

    /// Keeps the unit when the new category offers it, otherwise the category's default (LINE-04).
    public func adjusted(for category: LineCategory) -> LineUnit {
        Self.choices(for: category).contains(self) ? self : Self.defaultUnit(for: category)
    }

    /// Amounts the keypad bar adds while a quantity is typed (LINE-03). Only hours are counted
    /// in quarters; Flat has no quantity, so it has none.
    public var quickAmounts: [Decimal] {
        switch self {
        case .hours: [Decimal(string: "0.25")!, Decimal(string: "0.5")!, 1]
        case .days, .each, .feet, .squareFeet: [Decimal(string: "0.5")!, 1]
        case .flat: []
        }
    }
}

/// One line's content. Shared by the editor draft, the stored model, the layout engine and
/// Describe the job, so there is one set of rules for what a line is worth.
public struct LineValues: Hashable, Codable, Sendable {
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    /// Kept when the unit is flat, so switching back shows the number again (LINE-03).
    public var quantity: Decimal?
    public var price: Decimal?
    public var isTaxable: Bool

    public init(
        description: String = "",
        category: LineCategory = .labor,
        unit: LineUnit = .hours,
        quantity: Decimal? = nil,
        price: Decimal? = nil,
        isTaxable: Bool = false
    ) {
        self.description = description
        self.category = category
        self.unit = unit
        self.quantity = quantity
        self.price = price
        self.isTaxable = isTaxable
    }

    public func amount(in currency: CurrencyCode) -> Money {
        let quantity = unit.usesQuantity ? (self.quantity ?? 0) : 1
        return Money(amount: quantity * (price ?? 0), currency: currency).rounded()
    }

    /// Changing the category never changes the numbers, only the unit when it must (LINE-04).
    public mutating func setCategory(_ newCategory: LineCategory) {
        category = newCategory
        unit = unit.adjusted(for: newCategory)
    }

    /// The row + Another Line starts: same category, charge-by and Taxable, nothing else (LINE-07).
    public var nextLineTemplate: LineValues {
        LineValues(category: category, unit: unit, isTaxable: isTaxable)
    }

    /// No description, quantity or price: a new row like this is dropped, never saved (LINE-08,
    /// VAL-01). A category or charge-by alone is not content.
    public var isCompletelyEmpty: Bool {
        description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && quantity == nil && price == nil
    }

    /// Whether the amount column prints a figure. A line with no price, or with no quantity
    /// where its unit uses one, prints a blank and counts as 0 (PDF-04). A typed 0 is a price.
    public var hasAmount: Bool {
        guard price != nil else { return false }
        return !unit.usesQuantity || (quantity ?? 0) > 0
    }

    /// What the line's detail can say, so the page, Preview and the PDF agree (EDIT-07, ENG-03).
    public var detailParts: LineDetailParts {
        guard unit.usesQuantity else { return .flat }
        let hasQuantity = (quantity ?? 0) > 0
        switch (hasQuantity, price) {
        case (true, let price?): return .quantityAndRate(quantity ?? 0, price)
        case (true, nil): return .quantityOnly(quantity ?? 0)
        case (false, let price?): return .rateOnly(price)
        case (false, nil): return .categoryOnly
        }
    }
}

/// The detail under a line's description: Labor · 6 hr × $85.00, or what is left of it when
/// the quantity or price is missing (Labor · 2 hr, Labor · $85.00 per hr, Labor).
public enum LineDetailParts: Equatable, Sendable {
    case flat
    case quantityAndRate(Decimal, Decimal)
    case quantityOnly(Decimal)
    case rateOnly(Decimal)
    case categoryOnly
}

/// Quantities as they read on the page and the PDF: decimals in the locale's style, trailing
/// zeros dropped, never fractions (EDIT-07). 1.50 reads 1.5 and .25 reads 0.25.
public enum QuantityFormatter {
    public static func string(_ quantity: Decimal, locale: Locale) -> String {
        quantity.formatted(.number.precision(.fractionLength(0...3)).locale(locale))
    }
}
