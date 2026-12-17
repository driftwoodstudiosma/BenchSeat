import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Numbering (NUM-01 to NUM-06, TERM-04)")
struct NumberingTests {
    @Test("The first numbers are EST-0001 and INV-0001")
    func first() {
        let value = NumberAllocator.next(highestUsed: 0, configuredNext: 1)
        #expect(DocumentNumber(prefix: "EST", value: value).display == "EST-0001")
        #expect(DocumentNumber(prefix: "INV", value: value).display == "INV-0001")
    }

    @Test("Numbers pad to four digits and grow past 9999")
    func padding() {
        #expect(DocumentNumber(prefix: "INV", value: 42).display == "INV-0042")
        #expect(DocumentNumber(prefix: "INV", value: 9999).display == "INV-9999")
        #expect(DocumentNumber(prefix: "INV", value: 10000).display == "INV-10000")
        #expect(NumberAllocator.padded(215) == "0215")
    }

    @Test("The original has no label; later versions show v2, v3")
    func versions() {
        #expect(DocumentNumber(prefix: "INV", value: 42, version: 1).display == "INV-0042")
        #expect(DocumentNumber(prefix: "INV", value: 42, version: 2).display == "INV-0042 v2")
        #expect(DocumentNumber(prefix: "INV", value: 42, version: 3).base == "INV-0042")
    }

    @Test("Two finalizes in a row are consecutive")
    func consecutive() {
        let first = NumberAllocator.next(highestUsed: 41, configuredNext: 42)
        let second = NumberAllocator.next(highestUsed: first, configuredNext: first + 1)
        #expect(first == 42 && second == 43)
    }

    @Test("A configured next number is used when higher: 215 gives INV-0215")
    func configured() {
        #expect(NumberAllocator.next(highestUsed: 41, configuredNext: 215) == 215)
    }

    @Test("A number is never reused: with 19 used and purged, the next is 20 whatever is configured")
    func neverReused() {
        #expect(NumberAllocator.next(highestUsed: 19, configuredNext: 1) == 20)
        #expect(NumberAllocator.lowestAllowedNext(highestUsed: 19) == 20)
    }

    @Test("Two devices' highest numbers merge by maximum")
    func merge() {
        #expect(NumberAllocator.mergedHighestUsed(42, 37) == 42)
        #expect(NumberAllocator.mergedHighestUsed(37, 42) == 42)
    }

    @Test(
        "Next number takes 1 to 9 digits and nothing else",
        arguments: [("215", 215), ("0043", 43), ("999999999", 999_999_999)])
    func nextNumberAccepted(text: String, expected: Int) {
        #expect(NumberAllocator.parseNextNumber(text) == expected)
    }

    @Test(
        "Next number refuses letters, zero, signs and 10 digits",
        arguments: ["", "0", "12a", "-5", "1.5", "1234567890", " 12"])
    func nextNumberRefused(text: String) {
        #expect(NumberAllocator.parseNextNumber(text) == nil)
    }

    @Test("A prefix is saved in capitals")
    func prefixCapitals() {
        #expect(PrefixValidator.normalized("fac") == "FAC")
        #expect(PrefixValidator.issue(for: "fac", otherKindPrefix: "EST") == nil)
        #expect(PrefixValidator.issue(for: "A1", otherKindPrefix: "EST") == nil)
    }

    @Test(
        "Refused prefixes",
        arguments: [
            ("", PrefixIssue.empty), ("ABCDEFG", .tooLong), ("IN V", .invalidCharacters), ("IN-V", .invalidCharacters),
            ("FÁC", .invalidCharacters), ("est", .sameAsOtherKind),
        ])
    func prefixRefused(text: String, issue: PrefixIssue) {
        #expect(PrefixValidator.issue(for: text, otherKindPrefix: "EST") == issue)
    }

    @Test("The default prefix follows Estimate or Quote; a prefix the user set is kept")
    func termPrefix() {
        #expect(DocumentTerm.estimate.defaultPrefix == "EST")
        #expect(DocumentTerm.quote.defaultPrefix == "QUO")
        #expect(
            PrefixValidator.estimatePrefix(current: "EST", isDefault: true, term: .quote, invoicePrefix: "INV") == "QUO"
        )
        #expect(
            PrefixValidator.estimatePrefix(current: "COT", isDefault: false, term: .quote, invoicePrefix: "INV")
                == "COT")
    }

    @Test("A switch never moves the estimate prefix onto the invoice prefix (NUM-04)")
    func termPrefixNeverClashes() {
        #expect(
            PrefixValidator.estimatePrefix(current: "EST", isDefault: true, term: .quote, invoicePrefix: "QUO") == "EST"
        )
        #expect(
            PrefixValidator.estimatePrefix(current: "QUO", isDefault: true, term: .estimate, invoicePrefix: "est")
                == "QUO")
    }

    @Test("One sequence across a switch: EST-0019, then QUO-0020, then EST-0023 after QUO-0022")
    func oneSequence() {
        let afterSwitch = NumberAllocator.next(highestUsed: 19, configuredNext: 20)
        #expect(DocumentNumber(prefix: DocumentTerm.quote.defaultPrefix, value: afterSwitch).display == "QUO-0020")
        let afterSwitchBack = NumberAllocator.next(highestUsed: 22, configuredNext: 23)
        #expect(
            DocumentNumber(prefix: DocumentTerm.estimate.defaultPrefix, value: afterSwitchBack).display == "EST-0023")
    }
}
