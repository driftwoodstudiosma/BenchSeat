import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Validation (VAL-01 to VAL-03, LINE-10)")
struct ValidationTests {
    @Test("A valid line has no issues")
    func valid() {
        #expect(LineValidator.issues(for: line(qty: "6", price: "85"), currency: usd).isEmpty)
    }

    @Test("A price of 0 is valid; hours of 0 are not")
    func zeroes() {
        #expect(LineValidator.issues(for: line(qty: "1", price: "0"), currency: usd).isEmpty)
        #expect(LineValidator.issues(for: line(qty: "0", price: "85"), currency: usd) == [.quantityNotPositive])
        #expect(LineValidator.issues(for: line(qty: nil, price: "85"), currency: usd) == [.quantityNotPositive])
    }

    @Test("Flat needs no quantity")
    func flat() {
        #expect(LineValidator.issues(for: line("Permit", .other, .flat, qty: nil, price: "75"), currency: usd).isEmpty)
    }

    @Test("Missing description and price are separate issues, in a fixed order")
    func missing() {
        let empty = LineValues()
        #expect(
            LineValidator.issues(for: empty, currency: usd) == [
                .missingDescription, .missingPrice, .quantityNotPositive,
            ])
        #expect(LineValidator.issues(for: line("   ", qty: "1", price: "1"), currency: usd) == [.missingDescription])
    }

    @Test("A negative price, or a fraction in a whole-unit currency, is invalid")
    func invalidPrice() {
        #expect(LineValidator.issues(for: line(qty: "1", price: "-5"), currency: usd).contains(.invalidPrice))
        let clp = CurrencyCode(identifier: "CLP")
        #expect(LineValidator.issues(for: line(qty: "1", price: "10.5"), currency: clp) == [.invalidPrice])
        #expect(LineValidator.issues(for: line(qty: "1", price: "10.0"), currency: clp).isEmpty)
        #expect(LineValidator.issues(for: line(qty: "1", price: "62.505"), currency: usd).isEmpty)
    }

    @Test("999,999 × 99,999 is too large")
    func tooLarge() {
        let big = line("Steel", .materials, .each, qty: "999999", price: "99999")
        #expect(LineValidator.issues(for: big, currency: usd) == [.amountTooLarge])
    }

    @Test("A document needs at least one line and nothing else")
    func noLines() {
        let issues = LineValidator.documentIssues([], currency: usd, taxRate: nil)
        #expect(issues.hasNoLines && !issues.isEmpty)
        #expect(LineValidator.documentIssues(sampleJob, currency: usd, taxRate: nil).isEmpty)
    }

    @Test("VAL-01: unfinished lines never block; they are listed by position")
    func unfinishedNeverBlocks() {
        let lines = [
            line(qty: "6", price: "85"), line(qty: "0", price: "85"), line(qty: "1", price: nil),
            line("", .materials, .flat, qty: nil, price: "60"),
        ]
        let issues = LineValidator.documentIssues(lines, currency: usd, taxRate: nil)
        #expect(issues.isEmpty)
        #expect(issues.lines.isEmpty && issues.firstProblemLine == nil)
        #expect(issues.unfinishedLines == [1, 2, 3])
    }

    @Test("VAL-02: only an amount too large blocks, and the first such line is named")
    func blockingPositions() {
        let big = line("Steel", .materials, .each, qty: "999999", price: "99999")
        let lines = [line(qty: "6", price: "85"), line(qty: "1", price: nil), big]
        let issues = LineValidator.documentIssues(lines, currency: usd, taxRate: nil)
        #expect(issues.lines == [2: [.amountTooLarge]])
        #expect(issues.firstProblemLine == 2 && !issues.isEmpty)
        #expect(issues.unfinishedLines == [1])
    }

    @Test(
        "Which issues block",
        arguments: [
            (ValidationIssue.missingDescription, false), (.missingPrice, false), (.quantityNotPositive, false),
            (.invalidPrice, true), (.amountTooLarge, true),
        ])
    func blocks(issue: ValidationIssue, blocks: Bool) {
        #expect(issue.blocks == blocks)
    }

    @Test("A total over the limit is reported even when every line is under it")
    func totalTooLarge() {
        let lines = [
            line("Phase 1", .other, .flat, qty: nil, price: "600000000"),
            line("Phase 2", .other, .flat, qty: nil, price: "600000000"),
        ]
        let issues = LineValidator.documentIssues(lines, currency: usd, taxRate: nil)
        #expect(issues.lines.isEmpty && issues.totalTooLarge && !issues.isEmpty)
    }
}
