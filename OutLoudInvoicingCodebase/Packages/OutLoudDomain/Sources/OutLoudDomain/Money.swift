import Foundation

/// An ISO 4217 currency. The minor-unit count is read once from the system's currency data,
/// so JPY and CLP round to whole units without a table of our own to keep current.
public struct CurrencyCode: Hashable, Sendable {
    public let identifier: String
    public let minorUnits: Int

    public init(identifier: String) {
        let code = identifier.uppercased()
        self.identifier = code
        self.minorUnits = MinorUnitCache.shared.minorUnits(for: code)
    }

    public static let usd = CurrencyCode(identifier: "USD")

    /// The currency a new install starts with (MONEY-03). Falls back to USD when the region has none.
    public static func forRegion(of locale: Locale) -> CurrencyCode {
        CurrencyCode(identifier: locale.currency?.identifier ?? "USD")
    }
}

// Encoded as the bare code so stored data never carries a minor-unit count that could go stale.
extension CurrencyCode: Codable {
    public init(from decoder: Decoder) throws {
        self.init(identifier: try decoder.singleValueContainer().decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(identifier)
    }
}

private final class MinorUnitCache: @unchecked Sendable {
    static let shared = MinorUnitCache()
    private let lock = NSLock()
    private var known: [String: Int] = [:]

    func minorUnits(for code: String) -> Int {
        lock.lock()
        defer { lock.unlock() }
        if let cached = known[code] { return cached }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        let digits = formatter.maximumFractionDigits
        known[code] = digits
        return digits
    }
}

public struct Money: Hashable, Codable, Sendable {
    public var amount: Decimal
    public var currency: CurrencyCode

    public init(amount: Decimal, currency: CurrencyCode) {
        self.amount = amount
        self.currency = currency
    }

    public static func zero(_ currency: CurrencyCode) -> Money {
        Money(amount: 0, currency: currency)
    }

    /// Half up to the currency's minor unit (MONEY-02, TD-02).
    public func rounded() -> Money {
        Money(amount: amount.roundedHalfUp(scale: currency.minorUnits), currency: currency)
    }

    /// The largest line amount or document total the app accepts (LINE-10).
    public static func maximum(in currency: CurrencyCode) -> Money {
        let whole = Decimal(999_999_999)
        let amount = currency.minorUnits == 0 ? whole : whole + Decimal(string: "0.99")!
        return Money(amount: amount, currency: currency)
    }

    public var exceedsMaximum: Bool {
        amount > Money.maximum(in: currency).amount
    }
}

extension Decimal {
    func roundedHalfUp(scale: Int) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, .plain)
        return result
    }

    /// Digits after the decimal point once trailing zeros are dropped.
    var fractionDigitCount: Int {
        var value = self
        NSDecimalCompact(&value)
        return max(0, -value.exponent)
    }
}
