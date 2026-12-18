import Foundation
import Testing

@testable import OutLoudDomain

@Suite("A complete line and the smart Next (LINE-02, LINE-07, VAL-04)")
struct LineCompletenessTests {
    private let us = Locale(identifier: "en_US")

    private func draft(
        _ description: String = "", unit: LineUnit = .hours, quantity: String = "", price: String = ""
    ) -> LineDraft {
        var draft = LineDraft(
            LineValues(
                category: unit == .each || unit == .feet || unit == .squareFeet ? .materials : .labor, unit: unit),
            currency: .usd, locale: us)
        draft.description = description
        draft.quantityText = quantity
        draft.priceText = price
        return draft
    }

    private func next(_ draft: LineDraft, after field: ValidationIssue.Field?) -> ValidationIssue.Field? {
        draft.nextEmptyField(after: field, currency: .usd, locale: us)
    }

    @Test("No description is never complete")
    func needsDescription() {
        #expect(!draft(quantity: "2", price: "85").isComplete(currency: .usd, locale: us))
        #expect(!draft("   ", quantity: "2", price: "85").isComplete(currency: .usd, locale: us))
    }

    @Test(
        "A unit with a quantity needs one above 0",
        arguments: [LineUnit.hours, .days, .each, .feet, .squareFeet])
    func needsQuantity(unit: LineUnit) {
        #expect(!draft("Back stair repair", unit: unit, price: "85").isComplete(currency: .usd, locale: us))
        #expect(
            !draft("Back stair repair", unit: unit, quantity: "0", price: "85").isComplete(currency: .usd, locale: us))
        #expect(
            draft("Back stair repair", unit: unit, quantity: "2", price: "85").isComplete(currency: .usd, locale: us))
    }

    @Test("Flat needs only a description and an amount; a price of 0 counts")
    func flatAndFree() {
        #expect(draft("Haul away", unit: .flat, price: "40").isComplete(currency: .usd, locale: us))
        #expect(draft("Estimate visit", quantity: "1", price: "0").isComplete(currency: .usd, locale: us))
        #expect(!draft("Haul away", unit: .flat).isComplete(currency: .usd, locale: us))
    }

    @Test("Complete exactly when the page shows no Needs… note")
    func agreesWithTheNote() {
        let cases = [
            draft(), draft("Stair treads"), draft(quantity: "2"), draft(price: "85"),
            draft("Stair treads", quantity: "2"), draft("Stair treads", price: "85"),
            draft(quantity: "2", price: "85"), draft("Stair treads", quantity: "2", price: "85"),
            draft("Stair treads", unit: .flat, price: "85"), draft("Stair treads", quantity: "0", price: "85"),
        ]
        for line in cases {
            let values = line.values(currency: .usd, locale: us)
            let unfinished = LineValidator.issues(for: values, currency: .usd).contains { !$0.blocks }
            #expect(line.isComplete(currency: .usd, locale: us) == !unfinished)
        }
    }

    @Test("From the price with the description and hours empty, Next goes to the description")
    func wrapsToDescription() {
        #expect(next(draft(price: "85"), after: .price) == .description)
        #expect(next(draft(price: "85"), after: .description) == .quantity)
    }

    @Test("From the price with only the hours empty, Next goes to the hours")
    func skipsFilledDescription() {
        #expect(next(draft("Stair treads", price: "85"), after: .price) == .quantity)
    }

    @Test("From the description with only the price empty, Next goes to the price")
    func skipsFilledQuantity() {
        #expect(next(draft("Stair treads", quantity: "2"), after: .description) == .price)
    }

    @Test("Flat never sends Next to the quantity")
    func flatSkipsQuantity() {
        #expect(next(draft(unit: .flat), after: .description) == .price)
        #expect(next(draft(unit: .flat), after: .price) == .description)
    }

    @Test("No Next when the focused field is the only gap, or the line is complete")
    func noNext() {
        #expect(next(draft("Stair treads", quantity: "2"), after: .price) == nil)
        #expect(next(draft("Stair treads", quantity: "2", price: "85"), after: .description) == nil)
        #expect(next(draft("Stair treads", quantity: "2", price: "85"), after: nil) == nil)
    }

    @Test("With nothing focused, Next starts at the description")
    func fromNothing() {
        #expect(next(draft(), after: nil) == .description)
        #expect(next(draft("Stair treads"), after: nil) == .quantity)
    }
}
