import Foundation

/// The estimate an invoice draft was started from, as the customer accepted it.
public struct SourceEstimateFacts: Equatable, Sendable {
    public var number: String
    public var total: Money
    public var taxRate: Decimal?
    public var taxLabel: String?
    public var lines: [LineValues]

    public init(number: String, total: Money, taxRate: Decimal?, taxLabel: String?, lines: [LineValues]) {
        self.number = number
        self.total = total
        self.taxRate = taxRate
        self.taxLabel = taxLabel
        self.lines = lines
    }
}

/// Set when an invoice draft would be taxed differently from the estimate it came from, because
/// the tax setting changed in between: the invoice would total differently from what the
/// customer accepted. The default stays the current setting; the offer is the estimate's tax.
public struct SourceTaxOffer: Equatable, Sendable {
    public enum Action: Equatable, Sendable {
        /// Both are taxed: use the estimate's rate.
        case useRate(Decimal)
        /// The estimate had no tax.
        case removeTax
        /// The estimate was taxed and the setting is now off.
        case addTax(label: String, rate: Decimal)
    }

    public var estimate: SourceEstimateFacts
    public var currentRate: Decimal?
    public var currentLabel: String?
    public var action: Action

    /// nil when the tax agrees, or when the draft's lines are no longer the estimate's, since the
    /// totals then no longer correspond and there is nothing to match.
    public init?(estimate: SourceEstimateFacts, draftLines: [LineValues], currentRate: Decimal?, currentLabel: String?)
    {
        guard draftLines == estimate.lines else { return nil }
        switch (estimate.taxRate, currentRate) {
        case (nil, nil): return nil
        case (let was?, let now?):
            guard was != now || (estimate.taxLabel ?? "") != (currentLabel ?? "") else { return nil }
            action = .useRate(was)
        case (nil, _?): action = .removeTax
        case (let was?, nil): action = .addTax(label: estimate.taxLabel ?? "", rate: was)
        }
        self.estimate = estimate
        self.currentRate = currentRate
        self.currentLabel = currentLabel
    }
}
