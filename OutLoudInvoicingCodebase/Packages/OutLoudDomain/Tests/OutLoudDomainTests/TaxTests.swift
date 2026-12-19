import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Totals and tax (TAX-01 to TAX-05, EDIT-11)")
struct TaxTests {
    let settings = TaxSettings(isEnabled: true, rate: dec("6.625"), label: "Sales tax", taxableByDefault: [.materials])

    @Test("A taxable base of $500.00 at 6.625% is $33.13")
    func workedExample() {
        let totals = Totals.compute(
            [line("Lumber", .materials, .flat, qty: nil, price: "500", taxable: true)], currency: usd,
            taxRate: dec("6.625"))
        #expect(totals.tax?.amount == dec("33.13"))
        #expect(totals.total.amount == dec("533.13"))
    }

    @Test("Only taxable lines are taxed")
    func mixedLines() {
        let totals = Totals.compute(sampleJob, currency: usd, taxRate: dec("6.625"))
        #expect(totals.subtotal.amount == 820)
        #expect(totals.taxableBase.amount == 310)
        #expect(totals.tax?.amount == dec("20.54"))
        #expect(totals.total.amount == dec("840.54"))
    }

    @Test("Tax is rounded once on the base, not per line")
    func roundedOnce() {
        let lines = (0..<3).map { _ in line("Bracket", .materials, .each, qty: "1", price: "0.10", taxable: true) }
        // Per line, 0.10 at 5% is 0.005, which would round to 0.01 three times.
        #expect(Totals.compute(lines, currency: usd, taxRate: 5).tax?.amount == dec("0.02"))
    }

    @Test("With tax off there is no tax figure and the total is the subtotal")
    func taxOff() {
        let totals = Totals.compute(sampleJob, currency: usd, taxRate: nil)
        #expect(totals.tax == nil)
        #expect(totals.total == totals.subtotal)
    }

    @Test("Tax on with nothing taxable shows a zero tax line")
    func nothingTaxable() {
        let totals = Totals.compute([line(qty: "2", price: "85")], currency: usd, taxRate: 7)
        #expect(totals.tax?.amount == 0)
        #expect(totals.total.amount == 170)
    }

    @Test("Turning tax off removes it from a draft and turning it on restores it")
    func switchingTax() {
        let draft = [line("Lumber", .materials, .flat, qty: nil, price: "500", taxable: true)]
        var current = settings
        #expect(Totals.compute(draft, currency: usd, taxRate: current.rateForDrafts).tax?.amount == dec("33.13"))
        current.isEnabled = false
        #expect(Totals.compute(draft, currency: usd, taxRate: current.rateForDrafts).tax == nil)
        current.isEnabled = true
        #expect(Totals.compute(draft, currency: usd, taxRate: current.rateForDrafts).tax?.amount == dec("33.13"))
    }

    @Test("Tax switched on with no rate does not apply: no rate, no label, no 0% row (M2)")
    func onWithNoRate() {
        var settings = TaxSettings.initial(label: "Sales tax")
        settings.isEnabled = true
        #expect(!settings.applies && settings.rateForDrafts == nil && settings.labelForDrafts == nil)
        #expect(Totals.compute(sampleJob, currency: usd, taxRate: settings.rateForDrafts).tax == nil)
        settings.rate = dec("6")
        #expect(settings.applies && settings.rateForDrafts == 6 && settings.labelForDrafts == "Sales tax")
        settings.isEnabled = false
        #expect(!settings.applies && settings.labelForDrafts == nil)
    }

    @Test("A rate change moves a draft; a captured rate does not move")
    func rateChange() {
        let lines = [line("Lumber", .materials, .flat, qty: nil, price: "500", taxable: true)]
        var current = settings
        let capturedAtFinalize = current.rate
        current.rate = 7
        #expect(Totals.compute(lines, currency: usd, taxRate: current.rateForDrafts).tax?.amount == 35)
        #expect(Totals.compute(lines, currency: usd, taxRate: capturedAtFinalize).tax?.amount == dec("33.13"))
    }

    @Test("A fresh install has tax off; once on, materials default to taxable")
    func defaults() {
        var fresh = TaxSettings.initial(label: "Sales tax")
        #expect(!fresh.isEnabled && fresh.rateForDrafts == nil)
        #expect(!fresh.isTaxableByDefault(.materials))
        fresh.isEnabled = true
        #expect(fresh.isTaxableByDefault(.materials))
        #expect(!fresh.isTaxableByDefault(.labor))
    }

    @Test("The version-draft sample: $800.00 taxable plus $627.00 at 6.625% is $1,480.00")
    func versionDraftSample() {
        let lines = [
            line("Water heater, 50 gal", .materials, .flat, qty: nil, price: "800", taxable: true),
            line("Install", .labor, .flat, qty: nil, price: "627"),
        ]
        let totals = Totals.compute(lines, currency: usd, taxRate: dec("6.625"))
        #expect(totals.tax?.amount == 53)
        #expect(totals.total.amount == 1480)
    }
}
