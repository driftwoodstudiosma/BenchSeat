import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Numbering (NUM-01 to NUM-06, TERM-04)")
struct NumberingTests {
    @Test("The first numbers are EST-0001 and INV-0001")
    func first() {
        let value = NumberAllocator.firstUnused(from: 1, used: [])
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

    @Test("The first unused number at or above the setting; used numbers are stepped over (NUM-02)")
    func firstUnused() {
        let run = Set(100...120)
        #expect(NumberAllocator.firstUnused(from: 99, used: run) == 99)
        #expect(NumberAllocator.firstUnused(from: 100, used: run) == 121)
        #expect(NumberAllocator.firstUnused(from: 110, used: run) == 121)
        #expect(NumberAllocator.firstUnused(from: 215, used: run) == 215)
        #expect(NumberAllocator.firstUnused(from: 0, used: []) == 1)
    }

    @Test("Next Number is not a limit: it goes below numbers already used (NUM-06)")
    func lowerIsFree() {
        #expect(NumberAllocator.firstUnused(from: 43, used: [500]) == 43)
        #expect(NumberAllocator.firstUnused(from: 19, used: [19]) == 20)
    }

    @Test(
        "Next Number takes 1 to 7 digits in any script, leading zeros ignored",
        arguments: [
            ("215", 215), ("0043", 43), ("0011", 11), ("9999999", 9_999_999), ("٤٣", 43), ("４３", 43),
        ])
    func nextNumberAccepted(text: String, expected: Int) {
        #expect(NumberAllocator.parseNextNumber(text) == expected)
    }

    @Test(
        "Next Number refuses empty, zero, letters, signs and an eighth digit",
        arguments: ["", "0", "0000", "12a", "-5", "1.5", "12345678", " 12", "INV-0043", "1,234"])
    func nextNumberRefused(text: String) {
        #expect(NumberAllocator.parseNextNumber(text) == nil)
    }

    @Test("A saved value longer than 7 digits can still be edited: the limit is its own length")
    func longSavedValue() {
        #expect(NumberAllocator.digitLimit(saved: 555_555_555) == 9)
        #expect(NumberAllocator.parseNextNumber("555555556", saved: 555_555_555) == 555_555_556)
        #expect(NumberAllocator.parseNextNumber("5555555567", saved: 555_555_555) == nil)
        #expect(NumberAllocator.typedNextNumber("123456789", saved: 555_555_555).overflowed == false)
    }

    @Test("The field keeps only digits of what is typed or pasted, and says when one did not fit")
    func typedNextNumber() {
        #expect(NumberAllocator.typedNextNumber("INV-0043").text == "0043")
        #expect(NumberAllocator.typedNextNumber("1,234").text == "1234")
        #expect(NumberAllocator.typedNextNumber("-12a").text == "12")
        #expect(NumberAllocator.typedNextNumber("٤٣").text == "43")
        let eight = NumberAllocator.typedNextNumber("12345678")
        #expect(eight.text == "1234567" && eight.overflowed)
        #expect(NumberAllocator.typedNextNumber("1234567").overflowed == false)
    }

    @Test("Digits in other scripts read as 0 to 9 in every number field")
    func digitScripts() {
        #expect(DigitInput.western("١٢٫٥") == "12٫5")
        #expect(DigitInput.western("１２.５") == "12.5")
        #expect(DigitInput.western("12 ft") == "12 ft")
        #expect(DigitInput.digitsOnly("½ ٣ x") == "3")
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
            ("FÁC", .invalidCharacters), ("F🙂", .invalidCharacters), ("est", .sameAsOtherKind),
            ("66666", .digitsTooLong), ("draft", .reserved), ("VOID", .reserved), ("Paid", .reserved),
            ("quo", .usedByOtherKind),
        ])
    func prefixRefused(text: String, issue: PrefixIssue) {
        #expect(PrefixValidator.issue(for: text, otherKindPrefix: "EST", otherKindUsed: ["QUO"]) == issue)
    }

    @Test("Accepted prefixes: a year, a prefix ending in a digit, one this type used before")
    func prefixAccepted() {
        for text in ["2026", "INV2", "FAC", "A"] {
            #expect(PrefixValidator.issue(for: text, otherKindPrefix: "EST", otherKindUsed: ["QUO"]) == nil)
        }
    }

    @Test("The Prefix field filters as typed: capitals, letters and digits, six characters")
    func prefixTyped() {
        #expect(PrefixValidator.typed("fac") == "FAC")
        #expect(PrefixValidator.typed("in-v 2/.#") == "INV2")
        #expect(PrefixValidator.typed("abcdefgh") == "ABCDEF")
        #expect(PrefixValidator.typed("fác🙂\nx") == "FCX")
        #expect(PrefixValidator.typed("счет") == "")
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

    @Test("A switch never moves the estimate prefix onto one invoices used before (TERM-04)")
    func termPrefixNeverOntoUsed() {
        #expect(
            PrefixValidator.estimatePrefix(
                current: "EST", isDefault: true, term: .quote, invoicePrefix: "INV", invoiceUsed: ["QUO"]) == "EST")
    }

    @Test("One sequence across a switch: EST-0019, then QUO-0020, because a switch leaves Next Number alone")
    func oneSequence() {
        let afterSwitch = NumberAllocator.firstUnused(from: 20, used: [])
        #expect(DocumentNumber(prefix: DocumentTerm.quote.defaultPrefix, value: afterSwitch).display == "QUO-0020")
    }
}
