import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Money (MONEY-01 to MONEY-03)")
struct MoneyTests {
    @Test("Decimal sums give exact cents")
    func exactArithmetic() {
        #expect(dec("0.1") + dec("0.2") == dec("0.3"))
        let lines = [line(qty: "1", price: "0.1"), line(qty: "1", price: "0.2")]
        #expect(Totals.compute(lines, currency: usd, taxRate: nil).total.amount == dec("0.30"))
    }

    @Test(
        "Half cents round up", arguments: [("1.005", "1.01"), ("1.004", "1.00"), ("2.675", "2.68"), ("0.125", "0.13")])
    func halfUp(input: String, expected: String) {
        #expect(Money(amount: dec(input), currency: usd).rounded().amount == dec(expected))
    }

    @Test("Two lines of 1 × 1.005 are $1.01 each and $2.02 together")
    func lineRoundingBeforeSum() {
        let lines = [line(qty: "1", price: "1.005"), line(qty: "1", price: "1.005")]
        #expect(lines.map { $0.amount(in: usd).amount } == [dec("1.01"), dec("1.01")])
        #expect(Totals.compute(lines, currency: usd, taxRate: nil).subtotal.amount == dec("2.02"))
    }

    @Test("A zero price is a zero amount")
    func zeroPrice() {
        #expect(line(qty: "3", price: "0").amount(in: usd).amount == 0)
    }

    @Test("Currencies with no minor unit round to whole units")
    func zeroDecimalCurrencies() {
        let jpy = CurrencyCode(identifier: "JPY")
        #expect(jpy.minorUnits == 0)
        #expect(CurrencyCode(identifier: "CLP").minorUnits == 0)
        #expect(CurrencyCode(identifier: "MXN").minorUnits == 2)
        #expect(usd.minorUnits == 2)
        #expect(line(qty: "1.5", price: "333").amount(in: jpy).amount == 500)
    }

    @Test("The limit is 999,999,999.99, or 999,999,999 with no minor unit")
    func maximum() {
        #expect(Money.maximum(in: usd).amount == dec("999999999.99"))
        #expect(Money.maximum(in: CurrencyCode(identifier: "JPY")).amount == dec("999999999"))
        #expect(!Money(amount: dec("999999999.99"), currency: usd).exceedsMaximum)
        #expect(Money(amount: dec("1000000000"), currency: usd).exceedsMaximum)
    }

    @Test("A currency code is stored as its bare code and compares without case")
    func codable() throws {
        let data = try JSONEncoder().encode(Money(amount: dec("820"), currency: usd))
        #expect(String(decoding: data, as: UTF8.self).contains("\"currency\":\"USD\""))
        #expect(try JSONDecoder().decode(Money.self, from: data) == Money(amount: 820, currency: usd))
        #expect(CurrencyCode(identifier: "usd") == usd)
    }

    @Test("The starting currency comes from the region")
    func regionCurrency() {
        #expect(CurrencyCode.forRegion(of: enUS) == usd)
        #expect(CurrencyCode.forRegion(of: Locale(identifier: "es_MX")).identifier == "MXN")
    }
}
