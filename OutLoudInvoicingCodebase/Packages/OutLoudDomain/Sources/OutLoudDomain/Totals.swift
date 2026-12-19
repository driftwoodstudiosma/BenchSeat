import Foundation

public struct TaxSettings: Hashable, Codable, Sendable {
    public var isEnabled: Bool
    /// Percent, up to 3 decimals: 6.625 means 6.625% (TAX-02).
    public var rate: Decimal
    public var label: String
    public var taxableByDefault: Set<LineCategory>

    public init(isEnabled: Bool, rate: Decimal, label: String, taxableByDefault: Set<LineCategory>) {
        self.isEnabled = isEnabled
        self.rate = rate
        self.label = label
        self.taxableByDefault = taxableByDefault
    }

    /// A fresh install: off, no rate suggested (TAX-01, TAX-06), materials taxable once it is on (TAX-03).
    public static func initial(label: String) -> TaxSettings {
        TaxSettings(isEnabled: false, rate: 0, label: label, taxableByDefault: [.materials])
    }

    /// Tax applies only when it is switched on and has a rate above 0: switched on with no rate
    /// yet, documents carry no tax row, never a row of 0% (TAX-01).
    public var applies: Bool { isEnabled && rate > 0 }

    /// The rate a draft computes with: nil while tax does not apply, which is how turning tax off
    /// removes it from every draft without rewriting any of them (TAX-01).
    public var rateForDrafts: Decimal? { applies ? rate : nil }

    /// The label a draft prints, with the same rule as its rate.
    public var labelForDrafts: String? { applies ? label : nil }

    public func isTaxableByDefault(_ category: LineCategory) -> Bool {
        isEnabled && taxableByDefault.contains(category)
    }
}

public struct Totals: Equatable, Sendable {
    public let subtotal: Money
    public let taxableBase: Money
    /// nil when tax does not apply, so Subtotal and Tax rows are left out (EDIT-11).
    public let tax: Money?
    public let total: Money

    public static func compute(_ lines: [LineValues], currency: CurrencyCode, taxRate: Decimal?) -> Totals {
        let amounts = lines.map { $0.amount(in: currency).amount }
        let subtotal = amounts.reduce(Decimal(0), +)
        guard let taxRate else {
            let sum = Money(amount: subtotal, currency: currency)
            return Totals(subtotal: sum, taxableBase: .zero(currency), tax: nil, total: sum)
        }
        let base = zip(lines, amounts).filter { $0.0.isTaxable }.reduce(Decimal(0)) { $0 + $1.1 }
        // Rounded once on the whole base, not per line (TAX-04).
        let tax = Money(amount: base * taxRate / 100, currency: currency).rounded()
        return Totals(
            subtotal: Money(amount: subtotal, currency: currency),
            taxableBase: Money(amount: base, currency: currency),
            tax: tax,
            total: Money(amount: subtotal + tax.amount, currency: currency)
        )
    }
}
