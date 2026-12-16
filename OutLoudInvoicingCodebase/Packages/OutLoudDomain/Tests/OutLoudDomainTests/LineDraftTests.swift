import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Line drafts (LINE-03, LINE-04, LINE-07, LINE-10, EDIT-15, TAX-03)")
struct LineDraftTests {
    private let us = Locale(identifier: "en_US")
    private let spain = Locale(identifier: "es_ES")
    private let yen = CurrencyCode(identifier: "JPY")

    @Test("A stored line opens with its numbers as money and quantity read, and closes unchanged")
    func roundTrip() {
        let line = LineValues(
            description: "Pressure-treated treads", category: .materials, unit: .each, quantity: 4,
            price: Decimal(string: "62.5"), isTaxable: true)
        let draft = LineDraft(line, currency: .usd, locale: us)
        #expect(draft.quantityText == "4" && draft.priceText == "62.50")
        #expect(draft.values(currency: .usd, locale: us) == line)
    }

    @Test("Scenario A: 3.5 hours at 80 is $280.00")
    func typedLine() {
        var draft = LineDraft(LineValues(), currency: .usd, locale: us)
        draft.description = "Cabinet install"
        draft.quantityText = "3.5"
        draft.priceText = "80"
        #expect(draft.values(currency: .usd, locale: us).amount(in: .usd).amount == 280)
    }

    @Test("Pasting $1,500.00 into Price stores 1500; 2,5 hours in Spain is 2.5")
    func pastedAndLocalized() {
        var draft = LineDraft(LineValues(), currency: .usd, locale: us)
        draft.priceText = "$1,500.00"
        #expect(draft.values(currency: .usd, locale: us).price == 1500)

        var spanish = LineDraft(LineValues(), currency: CurrencyCode(identifier: "EUR"), locale: spain)
        spanish.quantityText = "2,5"
        #expect(
            spanish.values(currency: CurrencyCode(identifier: "EUR"), locale: spain).quantity == Decimal(string: "2.5"))
    }

    @Test("Empty number fields are missing values, not zero")
    func emptyFields() {
        let values = LineDraft(LineValues(), currency: .usd, locale: us).values(currency: .usd, locale: us)
        #expect(values.quantity == nil && values.price == nil)
    }

    @Test("With Hours at 2, +½ makes it 2.5; an empty field counts as 0")
    func quickAmounts() {
        var draft = LineDraft(LineValues(quantity: 2), currency: .usd, locale: us)
        draft.addToQuantity(Decimal(string: "0.5")!, locale: us)
        #expect(draft.quantityText == "2.5")
        var empty = LineDraft(LineValues(), currency: .usd, locale: us)
        empty.addToQuantity(Decimal(string: "0.25")!, locale: us)
        #expect(empty.quantityText == "0.25")
    }

    @Test("Hours to Materials becomes Each and taxable; Flat is kept; the numbers never change")
    func categoryChange() {
        var hourly = LineDraft(LineValues(quantity: 3, price: 80), currency: .usd, locale: us)
        hourly.setCategory(.materials, taxableByDefault: [.materials])
        #expect(hourly.unit == .each && hourly.isTaxable && hourly.quantityText == "3" && hourly.priceText == "80.00")

        var flat = LineDraft(LineValues(unit: .flat, price: 500), currency: .usd, locale: us)
        flat.setCategory(.materials, taxableByDefault: [.materials])
        #expect(flat.unit == .flat)
        flat.setCategory(.other, taxableByDefault: [.materials])
        #expect(flat.unit == .flat && !flat.isTaxable)
    }

    @Test("Switching to Flat and back shows the old quantity")
    func flatKeepsQuantity() {
        var draft = LineDraft(LineValues(quantity: 6, price: 85), currency: .usd, locale: us)
        draft.unit = .flat
        #expect(draft.values(currency: .usd, locale: us).amount(in: .usd).amount == 85)
        draft.unit = .hours
        #expect(draft.quantityText == "6")
    }

    @Test("Number fields take digits and one separator only", arguments: ["", ".", "2.", "2.5", "0.333", "1,500"])
    func acceptedText(text: String) {
        #expect(LineDraft.accepts(quantity: text, locale: us))
    }

    @Test(
        "Letters, a minus sign, a fourth decimal and a tenth digit are refused",
        arguments: ["2a", "-2", "0.3333", "1234567890"])
    func refusedText(text: String) {
        #expect(!LineDraft.accepts(quantity: text, locale: us))
    }

    @Test("A currency with no minor unit takes whole prices only, and shows them whole")
    func wholePrices() {
        #expect(LineDraft.accepts(price: "1500", currency: yen, locale: us))
        #expect(!LineDraft.accepts(price: "1500.5", currency: yen, locale: us))
        #expect(!LineDraft.accepts(price: ".", currency: yen, locale: us))
        #expect(LineDraft(LineValues(price: 1500), currency: yen, locale: us).priceText == "1500")
    }

    @Test("A form with nothing typed needs no discard question")
    func noContent() {
        var draft = LineDraft(LineValues(category: .materials, unit: .squareFeet), currency: .usd, locale: us)
        #expect(draft.isCompletelyEmpty)
        draft.priceText = "4"
        #expect(!draft.isCompletelyEmpty)
    }
}
