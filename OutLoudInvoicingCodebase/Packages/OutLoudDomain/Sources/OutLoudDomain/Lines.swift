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

    /// Amounts the keypad bar adds while a quantity is typed (EDIT-15). Empty for other units.
    public var quickAmounts: [Decimal] {
        switch self {
        case .hours: [Decimal(string: "0.25")!, Decimal(string: "0.5")!, 1]
        case .days: [Decimal(string: "0.5")!, 1]
        case .each, .feet, .squareFeet, .flat: []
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

    /// The form Add + another leaves behind: same category, charge-by and Taxable, nothing else (LINE-07).
    public var nextLineTemplate: LineValues {
        LineValues(category: category, unit: unit, isTaxable: isTaxable)
    }

    /// True when nothing has been entered, so a cancelled new line needs no discard question (LINE-08).
    public var hasNoContent: Bool {
        description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && quantity == nil && price == nil
    }
}

/// Quantities as they read on the page and the PDF: decimals in the locale's style, trailing
/// zeros dropped, never fractions (EDIT-07). 1.50 reads 1.5 and .25 reads 0.25.
public enum QuantityFormatter {
    public static func string(_ quantity: Decimal, locale: Locale) -> String {
        quantity.formatted(.number.precision(.fractionLength(0...3)).locale(locale))
    }
}
