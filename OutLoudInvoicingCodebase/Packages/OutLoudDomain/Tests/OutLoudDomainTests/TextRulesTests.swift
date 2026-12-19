import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Text limits and clean-up at save")
struct TextRulesTests {
    @Test("The limits, in characters")
    func limits() {
        #expect(TextLimit.name == 100 && TextLimit.address == 250 && TextLimit.lineDescription == 500)
        #expect(TextLimit.notes == 4000 && TextLimit.paymentInstructions == 1000 && TextLimit.contact == 100)
        #expect(TextLimit.idLabel == 16 && TextLimit.idNumber == 40 && TextLimit.taxLabel == 24)
    }

    @Test("Text is cut by characters as the user sees them, not bytes")
    func characters() {
        #expect(TextRules.limited("Rosa Kettering", to: 4) == "Rosa")
        #expect(TextRules.limited("José", to: 4) == "José")
        // A family emoji is one character of many bytes; it is kept whole or not at all.
        #expect(TextRules.limited("ab👨‍👩‍👧‍👦cd", to: 3) == "ab👨‍👩‍👧‍👦")
        #expect(TextRules.limited("Jose\u{301}", to: 4) == "Jose\u{301}")
        #expect(TextRules.limited("short", to: 100) == "short")
    }

    @Test("A one-line field: line breaks and tabs become a single space")
    func oneLine() {
        #expect(TextRules.oneLine("Rosa\nKettering", limit: 100) == "Rosa Kettering")
        #expect(TextRules.oneLine("Rosa\r\n\tKettering", limit: 100) == "Rosa Kettering")
        #expect(TextRules.oneLine("Back stair repair", limit: 100) == "Back stair repair")
        #expect(TextRules.oneLine("Rosa  Kettering ", limit: 100) == "Rosa  Kettering ")
        #expect(TextRules.oneLine("Rosa\nKettering", limit: 6) == "Rosa K")
    }

    @Test("A field of several lines: blank lines and spaces around it go, the ones inside stay")
    func block() {
        #expect(
            TextRules.block("\n\n  Use the side gate.\n\nRing twice. \n\n", limit: 4000)
                == "Use the side gate.\n\nRing twice.")
        #expect(TextRules.block("   ", limit: 4000) == "")
        #expect(TextRules.block("abc def", limit: 4) == "abc")
    }

    @Test("A rate shows the decimals that were typed, up to three: $0.125 per ft (M1)")
    func rate() {
        #expect(RateFormatter.string(dec("0.125"), currency: usd, locale: enUS) == "$0.125")
        #expect(RateFormatter.string(dec("85"), currency: usd, locale: enUS) == "$85.00")
        #expect(RateFormatter.string(dec("62.5"), currency: usd, locale: enUS) == "$62.50")
        #expect(RateFormatter.string(dec("1234.5"), currency: usd, locale: enUS) == "$1,234.50")
        #expect(RateFormatter.string(dec("1500"), currency: CurrencyCode(identifier: "JPY"), locale: enUS) == "¥1,500")
    }

    @Test("The rate and the amount beside it multiply out: 100 ft at $0.125 is $12.50")
    func rateAndAmountAgree() {
        let line = line("Baseboard", .materials, .feet, qty: "100", price: "0.125")
        #expect(line.amount(in: usd).amount == dec("12.5"))
        #expect(RateFormatter.string(dec("0.125"), currency: usd, locale: enUS) == "$0.125")
    }
}
