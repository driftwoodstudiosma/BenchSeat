import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Decimal input (LINE-10)")
struct DecimalInputTests {
    let esES = Locale(identifier: "es_ES")

    @Test(
        "Plain and pasted numbers in en_US",
        arguments: [
            ("30", "30"), ("62.50", "62.5"), ("$1,500.00", "1500"), (" 1 500 ", "1500"), ("0", "0"), (".25", "0.25"),
            ("2.", "2"), ("0.333", "0.333"), ("007", "7"), ("999999999.999", "999999999.999"),
        ])
    func accepted(text: String, expected: String) {
        #expect(DecimalInput.parse(text, locale: enUS) == dec(expected))
    }

    @Test(
        "Rejected text",
        arguments: ["", " ", ".", "-5", "5-", "−5", "abc", "1.2.3", "1e5", "1234567890", "1.2345", "$", "1/2"])
    func rejected(text: String) {
        #expect(DecimalInput.parse(text, locale: enUS) == nil)
    }

    @Test(
        "A grouping separator counts only before exactly three digits: 1,5 is refused, never read as 15",
        arguments: ["1,5", "1,50", "1,2345", ",500", "1,", "12,34,567", "1,234,5"])
    func misplacedGrouping(text: String) {
        #expect(DecimalInput.parse(text, locale: enUS) == nil)
    }

    @Test(
        "Grouping where it groups still reads",
        arguments: [("1,234", "1234"), ("1,234.5", "1234.5"), ("12,345,678", "12345678")])
    func grouping(text: String, expected: String) {
        #expect(DecimalInput.parse(text, locale: enUS) == dec(expected))
    }

    @Test("Where the comma is the decimal separator the roles are swapped: 1.5 is refused, 1,5 is one and a half")
    func swappedRoles() {
        let deDE = Locale(identifier: "de_DE")
        #expect(DecimalInput.parse("1,5", locale: deDE) == dec("1.5"))
        #expect(DecimalInput.parse("1.5", locale: deDE) == nil)
        #expect(DecimalInput.parse("1.234", locale: deDE) == 1234)
        #expect(DecimalInput.parse("1.234,5", locale: deDE) == dec("1234.5"))
        #expect(DecimalInput.parse("1,234.5", locale: deDE) == nil)
    }

    @Test("Digits in other scripts read as their values in every number field")
    func otherScripts() {
        #expect(DecimalInput.parse("١٢", locale: enUS) == 12)
        #expect(DecimalInput.parse("６２.５０", locale: enUS) == dec("62.5"))
        #expect(DecimalInput.parse("१५", locale: enUS) == 15)
    }

    @Test("The decimal separator comes from the locale")
    func commaDecimal() {
        #expect(DecimalInput.parse("2,5", locale: esES) == dec("2.5"))
        #expect(DecimalInput.parse("1.500,00 €", locale: esES) == 1500)
        #expect(DecimalInput.parse("2,", locale: esES) == 2)
    }

    @Test("Mexico writes decimals with a point, so a comma there is grouping")
    func mexico() {
        let esMX = Locale(identifier: "es_MX")
        #expect(DecimalInput.parse("2.5", locale: esMX) == dec("2.5"))
        #expect(DecimalInput.parse("$1,500.00", locale: esMX) == 1500)
    }

    @Test("A multi-letter currency symbol is ignored")
    func letterSymbol() {
        #expect(DecimalInput.parse("CHF 1'500.00", locale: Locale(identifier: "de_CH")) == 1500)
    }

    @Test("A currency with no minor unit takes whole numbers only")
    func wholeNumbersOnly() {
        #expect(DecimalInput.parse("1500", locale: enUS, fractionDigits: 0) == 1500)
        #expect(DecimalInput.parse("1500.5", locale: enUS, fractionDigits: 0) == nil)
        #expect(DecimalInput.parse("1500.", locale: enUS, fractionDigits: 0) == nil)
    }

    @Test("Field text has the locale's separator, no grouping and no trailing zeros")
    func format() {
        #expect(DecimalInput.format(dec("1500.50"), locale: enUS) == "1500.5")
        #expect(DecimalInput.format(dec("2.5"), locale: esES) == "2,5")
        #expect(DecimalInput.format(dec("0.333"), locale: enUS) == "0.333")
        #expect(DecimalInput.format(nil, locale: enUS) == "")
    }

    @Test("Formatting and parsing round-trip", arguments: ["0", "0.25", "62.5", "1500", "999999999.999"])
    func roundTrip(value: String) {
        for locale in [enUS, esES] {
            #expect(DecimalInput.parse(DecimalInput.format(dec(value), locale: locale), locale: locale) == dec(value))
        }
    }
}
