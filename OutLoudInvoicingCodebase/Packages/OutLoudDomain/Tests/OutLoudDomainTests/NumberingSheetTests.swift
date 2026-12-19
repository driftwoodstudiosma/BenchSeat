import Foundation
import Testing

@testable import OutLoudDomain

@Suite("The numbering sheet (NUM-03, NUM-04, NUM-07)")
struct NumberingSheetTests {
    /// INV-0001 to INV-0043 used, Next Number 44, estimates on EST and once on QUO.
    let sheet = NumberingSheet(
        savedPrefix: "INV", savedNext: 44,
        facts: NumberingFacts(otherKindPrefix: "EST", otherKindUsed: ["EST", "QUO"], used: ["INV": Set(1...43)]))

    @Test("Unchanged values: nothing to save, no message, no note")
    func unchanged() {
        for text in ["44", "0044", "00044"] {
            let result = sheet.evaluate(prefixText: "INV", nextText: text)
            #expect(!result.hasChanges && !result.canSave)
            #expect(result.prefixIssue == nil && result.nextIssue == nil && result.note == nil)
            #expect(result.preview.display == "INV-0044" && !result.previewIsSaved)
        }
    }

    @Test("A used number is not accepted, and the next free one is offered (N5)")
    func usedNumber() {
        let result = sheet.evaluate(prefixText: "INV", nextText: "12")
        #expect(result.nextIssue == .used(DocumentNumber(prefix: "INV", value: 12), nextFree: 44))
        #expect(!result.canSave && result.previewIsSaved && result.preview.display == "INV-0044")
        #expect(result.note == nil)
    }

    @Test("Empty and zero (N1, N2)")
    func empty() {
        for text in ["", "0", "0000"] {
            let result = sheet.evaluate(prefixText: "INV", nextText: text)
            #expect(result.nextIssue == .empty && !result.canSave)
        }
    }

    @Test("A free lower number is saved, with the lower-than note (N6, L6)")
    func lower() {
        let gap = NumberingSheet(
            savedPrefix: "INV", savedNext: 121,
            facts: NumberingFacts(otherKindPrefix: "EST", used: ["INV": Set(100...120)]))
        let result = gap.evaluate(prefixText: "INV", nextText: "50")
        #expect(result.canSave && result.accepted == .init(prefix: "INV", next: 50))
        #expect(result.note == .lowerThan(DocumentNumber(prefix: "INV", value: 120)))
        #expect(result.preview.display == "INV-0050")
    }

    @Test("A jump shows how many numbers it skips, one included (N16)")
    func skips() {
        #expect(sheet.evaluate(prefixText: "INV", nextText: "431").note == .skips(387))
        #expect(sheet.evaluate(prefixText: "INV", nextText: "45").note == .skips(1))
    }

    @Test("A changed prefix with an unchanged number: FAC-0044 follows, no note (P11)")
    func prefixOnly() {
        let result = sheet.evaluate(prefixText: "fac", nextText: "0044")
        #expect(result.canSave && result.accepted == .init(prefix: "FAC", next: 44))
        #expect(result.preview.display == "FAC-0044" && result.note == nil)
    }

    @Test("A new prefix can start at 0001 although INV-0001 exists (P19)")
    func newPrefixFromOne() {
        let result = sheet.evaluate(prefixText: "FAC", nextText: "1")
        #expect(result.canSave && result.preview.display == "FAC-0001" && result.note == nil)
    }

    @Test("Back to a prefix this type used before: accepted, its used numbers are skipped (P13)")
    func earlierPrefix() {
        let moved = NumberingSheet(
            savedPrefix: "FAC", savedNext: 10,
            facts: NumberingFacts(otherKindPrefix: "EST", used: ["INV": Set(1...43), "FAC": Set(1...9)]))
        let result = moved.evaluate(prefixText: "INV", nextText: "10")
        #expect(result.canSave && result.preview.display == "INV-0044")
    }

    @Test("Refused prefixes: the other type's now, and one it used before (P8, P12)")
    func prefixRefused() {
        #expect(sheet.evaluate(prefixText: "est", nextText: "44").prefixIssue == .sameAsOtherKind)
        #expect(sheet.evaluate(prefixText: "QUO", nextText: "44").prefixIssue == .usedByOtherKind)
        #expect(sheet.evaluate(prefixText: "", nextText: "44").prefixIssue == .empty)
        #expect(!sheet.evaluate(prefixText: "QUO", nextText: "44").canSave)
    }

    @Test("Each field has its own message: a good number never clears a refused prefix (S10)")
    func separateMessages() {
        let result = sheet.evaluate(prefixText: "EST", nextText: "12")
        #expect(result.prefixIssue == .sameAsOtherKind)
        #expect(result.nextIssue == nil, "12 is free under EST")
        let both = sheet.evaluate(prefixText: "", nextText: "0")
        #expect(both.prefixIssue == .empty && both.nextIssue == .empty)
    }

    @Test("An old saved value the rules now refuse does not block the other field (S12)")
    func oldValues() {
        let old = NumberingSheet(
            savedPrefix: "66666", savedNext: 88_888_888, facts: NumberingFacts(otherKindPrefix: "EST"))
        let lowered = old.evaluate(prefixText: "66666", nextText: "44")
        #expect(lowered.canSave && lowered.prefixIssue == nil)
        let renamed = old.evaluate(prefixText: "INV", nextText: "88888888")
        #expect(renamed.canSave && renamed.nextIssue == nil)
    }

    @Test("Raise, then lower again: no note once it is back (L1)")
    func backAgain() {
        #expect(sheet.evaluate(prefixText: "INV", nextText: "44").note == nil)
    }

    @Test("The saved preview is the true next number: used numbers are stepped over")
    func savedPreview() {
        let behind = NumberingSheet(
            savedPrefix: "INV", savedNext: 100,
            facts: NumberingFacts(otherKindPrefix: "EST", used: ["INV": Set(100...120)]))
        #expect(behind.savedPreview.display == "INV-0121")
        #expect(behind.evaluate(prefixText: "INV", nextText: "100").preview.display == "INV-0121")
    }
}
