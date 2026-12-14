import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Customer phone and email (EDIT-04)")
struct ContactTests {
    @Test(
        "A US number is shaped as it is typed",
        arguments: [
            ("5", "5"), ("515", "515"), ("5155", "(515) 5"), ("515555", "(515) 555"),
            ("5155550", "(515) 555-0"), ("5155550163", "(515) 555-0163"),
            ("(515) 555-016", "(515) 555-016"), ("15155550163", "1 (515) 555-0163"), ("", ""),
        ])
    func shapesUSNumbers(typed: String, shown: String) {
        #expect(PhoneFormatter.format(typed, region: "US") == shown)
    }

    @Test("Deleting a digit reshapes what is left")
    func deleting() {
        #expect(PhoneFormatter.format("(515) 555-", region: "US") == "(515) 555")
        #expect(PhoneFormatter.format("(515) ", region: "US") == "515")
    }

    @Test(
        "Anything else is kept as typed",
        arguments: ["+44 20 7946 0000", "515-555-0163 ext 4", "51555501634", "0155550163", "call after 5"])
    func keepsOtherText(typed: String) {
        #expect(PhoneFormatter.format(typed, region: "US") == typed)
    }

    @Test("A region outside the North American plan is not reshaped")
    func otherRegions() {
        #expect(PhoneFormatter.format("5155550163", region: "MX") == "5155550163")
        #expect(PhoneFormatter.format("5155550163", region: nil) == "5155550163")
        #expect(PhoneFormatter.format("5155550163", region: "CA") == "(515) 555-0163")
    }

    @Test(
        "An email needs an @ and a dot after it",
        arguments: ["rosa", "rosa@", "rosa@example", "@example.com", "rosa@example."])
    func doubtfulEmails(text: String) {
        #expect(!EmailCheck.looksValid(text))
    }

    @Test("A blank email and an ordinary one raise nothing", arguments: ["", "  ", "rosa@kettering.example"])
    func fineEmails(text: String) {
        #expect(EmailCheck.looksValid(text))
    }
}
