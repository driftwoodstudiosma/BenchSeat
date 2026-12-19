import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Lines (LINE-03 to LINE-11, EDIT-07)")
struct LineTests {
    @Test("Charge-by choices follow the category")
    func choices() {
        #expect(LineUnit.choices(for: .labor) == [.hours, .days, .flat])
        #expect(LineUnit.choices(for: .materials) == [.each, .feet, .squareFeet, .flat])
        #expect(LineUnit.choices(for: .other) == [.each, .flat])
        #expect(!LineUnit.choices(for: .materials).contains(.hours))
        #expect(!LineUnit.choices(for: .materials).contains(.days))
    }

    @Test("A new line is Labor and Hours; Other starts on Flat")
    func defaults() {
        let new = LineValues()
        #expect(new.category == .labor && new.unit == .hours)
        #expect(LineUnit.defaultUnit(for: .materials) == .each)
        #expect(LineUnit.defaultUnit(for: .other) == .flat)
    }

    @Test("Changing the category keeps the unit when offered, and never the numbers")
    func categoryChange() {
        var flat = line("Deck labor", .labor, .flat, qty: "3", price: "500")
        flat.setCategory(.materials)
        #expect(flat.unit == .flat)

        var hourly = line("Deck labor", .labor, .hours, qty: "3", price: "80")
        hourly.setCategory(.materials)
        #expect(hourly.unit == .each)
        #expect(hourly.quantity == 3 && hourly.price == 80)
    }

    @Test("An unusual pair from an older draft or a description is kept and priced")
    func unusualPairIsKept() {
        let odd = line("Lumber", .materials, .hours, qty: "2", price: "40")
        #expect(odd.unit == .hours)
        #expect(odd.amount(in: usd).amount == 80)
    }

    @Test("Flat ignores the quantity but keeps it for switching back")
    func flatKeepsQuantity() {
        var values = line("Install", .labor, .hours, qty: "4", price: "85")
        values.unit = .flat
        #expect(values.amount(in: usd).amount == 85)
        values.unit = .hours
        #expect(values.quantity == 4)
        #expect(values.amount(in: usd).amount == 340)
    }

    @Test("30 × 35 each is $1,050.00")
    func liveAmount() {
        #expect(line("Pavers", .materials, .each, qty: "30", price: "35").amount(in: usd).amount == 1050)
    }

    @Test("A missing quantity or price counts as zero for the live amount")
    func partialEntry() {
        #expect(line(qty: nil, price: "85").amount(in: usd).amount == 0)
        #expect(line(qty: "2", price: nil).amount(in: usd).amount == 0)
    }

    @Test("Add + another keeps category, charge-by and Taxable only")
    func nextLineTemplate() {
        let added = line("Tile", .materials, .squareFeet, qty: "120", price: "4.25", taxable: true)
        let next = added.nextLineTemplate
        #expect(next.category == .materials && next.unit == .squareFeet && next.isTaxable)
        #expect(next.isCompletelyEmpty)
        #expect(!added.isCompletelyEmpty)
    }

    @Test("The keypad bar offers quarters for hours only, halves and ones for every counted unit")
    func quickAmounts() {
        #expect(LineUnit.hours.quickAmounts == [dec("0.25"), dec("0.5"), 1])
        for unit in [LineUnit.days, .each, .feet, .squareFeet] {
            #expect(unit.quickAmounts == [dec("0.5"), 1])
        }
        #expect(LineUnit.flat.quickAmounts.isEmpty)
    }

    @Test(
        "Quantities drop trailing zeros and are never fractions",
        arguments: [("1.50", "1.5"), (".25", "0.25"), ("0.333", "0.333"), ("2", "2"), ("120", "120"), ("3.5", "3.5")])
    func quantityDisplay(input: String, expected: String) {
        #expect(QuantityFormatter.string(dec(input), locale: enUS) == expected)
    }

    @Test("Quantities use the locale's decimal separator")
    func quantityLocale() {
        #expect(QuantityFormatter.string(dec("2.5"), locale: Locale(identifier: "es_ES")) == "2,5")
    }

    @Test("The sample job comes to $820.00")
    func sampleJobTotal() {
        #expect(sampleJob.map { $0.amount(in: usd).amount } == [510, 250, 60])
        #expect(Totals.compute(sampleJob, currency: usd, taxRate: nil).total.amount == 820)
    }
}

@Suite("Paper size (PDF-02)")
struct PaperSizeTests {
    @Test("Letter for the listed regions, A4 everywhere else")
    func region() {
        #expect(PaperSize.forRegion(of: Locale(identifier: "en_US")) == .letter)
        #expect(PaperSize.forRegion(of: Locale(identifier: "es_MX")) == .letter)
        #expect(PaperSize.forRegion(of: Locale(identifier: "en_GB")) == .a4)
        #expect(PaperSize.forRegion(of: Locale(identifier: "de_DE")) == .a4)
        #expect(PaperSize.allCases.map(\.rawValue) == ["letter", "a4"])
    }

    @Test("VAL-01: only a line with no description, quantity or price is completely empty")
    func completelyEmpty() {
        #expect(LineValues().isCompletelyEmpty)
        #expect(LineValues(description: "  ", category: .materials, unit: .squareFeet).isCompletelyEmpty)
        #expect(!LineValues(description: "Treads").isCompletelyEmpty)
        #expect(!LineValues(quantity: 2).isCompletelyEmpty)
        #expect(!LineValues(price: 0).isCompletelyEmpty)
    }

    @Test("PDF-04: a line prints an amount only with a price and, where the unit uses one, a quantity")
    func hasAmount() {
        #expect(LineValues(unit: .hours, quantity: 6, price: 85).hasAmount)
        #expect(LineValues(unit: .hours, quantity: 6, price: 0).hasAmount)
        #expect(!LineValues(unit: .hours, quantity: 6, price: nil).hasAmount)
        #expect(!LineValues(unit: .hours, quantity: nil, price: 85).hasAmount)
        #expect(!LineValues(unit: .hours, quantity: 0, price: 85).hasAmount)
        #expect(LineValues(category: .other, unit: .flat, quantity: nil, price: 60).hasAmount)
        #expect(!LineValues(category: .other, unit: .flat, quantity: nil, price: nil).hasAmount)
    }

    @Test("EDIT-07: the detail keeps what the line has")
    func detailParts() {
        #expect(LineValues(unit: .hours, quantity: 6, price: 85).detailParts == .quantityAndRate(6, 85))
        #expect(LineValues(unit: .hours, quantity: 2, price: nil).detailParts == .quantityOnly(2))
        #expect(LineValues(unit: .hours, quantity: nil, price: 85).detailParts == .rateOnly(85))
        #expect(LineValues(unit: .hours, quantity: 0, price: 85).detailParts == .rateOnly(85))
        #expect(LineValues(unit: .hours).detailParts == .categoryOnly)
        #expect(LineValues(category: .other, unit: .flat, price: nil).detailParts == .flat)
    }

    @Test("Unfinished lines count as 0 in the totals")
    func unfinishedTotals() {
        let lines = [
            LineValues(unit: .hours, quantity: 6, price: 85), LineValues(unit: .hours, quantity: 2, price: nil),
            LineValues(unit: .hours, quantity: nil, price: 85),
        ]
        #expect(Totals.compute(lines, currency: .usd, taxRate: nil).total.amount == 510)
    }
}
