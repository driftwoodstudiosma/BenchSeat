import Foundation
import OutLoudDomain
import Testing

@testable import OutLoudPersistence

@Suite("Settings and the company profile")
struct ProfileEditingTests {
    private let today = day(2026, 12, 12)

    @Test("PROF-02: fields are trimmed, and an emptied ID label returns to its default")
    func fields() async throws {
        let h = try Harness()
        var fields = ProfileFields(try h.profile())
        fields.name = "  Brindle Falls Woodworks "
        fields.idLabel1 = " "
        fields.idNumber1 = "104-2231"
        fields.idLabel2 = "RFC"
        try await h.store.updateProfile(.fields(fields), now: today, profileDefaults: h.defaults)

        let profile = try h.profile()
        #expect(profile.name == "Brindle Falls Woodworks")
        #expect(profile.idLabel1 == "Lic.")
        #expect(profile.idLabel2 == "RFC")
        #expect(profile.editedAt == today)
    }

    @Test("SET-01: a screen that loaded earlier writes back only what was typed on it")
    func mergingKeepsOthersChanges() {
        var baseline = ProfileFields()
        baseline.name = "Brindle Falls Woodworks"
        baseline.phone = "555-0142"
        var typed = baseline
        typed.phone = "555-0199"
        var live = baseline
        live.name = "Brindle Falls Woodworks LLC"
        let merged = live.merging(typed, since: baseline)
        #expect(merged.name == "Brindle Falls Woodworks LLC")
        #expect(merged.phone == "555-0199")
    }

    @Test("SET-01: a refresh keeps typed fields and trailing spaces, and takes others' changes")
    func refreshKeepsTyping() {
        var baseline = ProfileFields()
        baseline.name = "Brindle"
        var mine = baseline
        mine.name = "Brindle "
        baseline = mine
        var live = ProfileFields().normalized
        live.name = "Brindle"
        live.email = "rosa@brindlefalls.example"
        let refreshed = mine.refreshed(from: live, since: baseline)
        #expect(refreshed.name == "Brindle ")
        #expect(refreshed.email == "rosa@brindlefalls.example")
        #expect(mine.merging(refreshed, since: mine).normalized == live)
    }

    @Test("PROF-05: a logo is stored with its shape and removed with nil")
    func logo() async throws {
        let h = try Harness()
        try await h.store.updateProfile(.logo(Data("png".utf8), isWide: true), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().logoData == Data("png".utf8))
        #expect(try h.profile().logoShapeRaw == "wide")
        // Remove Logo keeps these for its Undo.
        #expect(try await h.store.logo(profileDefaults: h.defaults) == StoredLogo(data: Data("png".utf8), isWide: true))
        try await h.store.updateProfile(.logo(nil, isWide: false), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().logoData == nil)
        #expect(try await h.store.logo(profileDefaults: h.defaults) == nil)
    }

    @Test("Scenario F, TAX-01, TAX-05: the rate reaches drafts' stored amounts and never a finished invoice")
    func taxFollowsTheSetting() async throws {
        let h = try Harness()
        let lines = [
            line("Labor", .labor, .hours, qty: "3.5", price: "80"),
            line("Materials", .materials, .flat, qty: nil, price: "500", taxable: true),
        ]
        var tax = TaxSettings(isEnabled: true, rate: dec("6.625"), label: "Sales tax", taxableByDefault: [.materials])
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        let finished = try await h.seedFinalized(.invoice, lines: lines)
        let draft = try h.seedDraft(.invoice, lines: lines)
        #expect(try h.document(draft).totalAmount == dec("813.13"))

        tax.rate = 7
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        #expect(try h.document(draft).totalAmount == dec("815.00"))
        #expect(try h.document(finished).totalAmount == dec("813.13"))

        tax.isEnabled = false
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        #expect(try h.document(draft).totalAmount == dec("780.00"))
        #expect(try h.document(finished).totalAmount == dec("813.13"))

        tax.isEnabled = true
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        #expect(try h.document(draft).totalAmount == dec("815.00"))
    }

    func save(_ h: Harness, _ kind: DocumentKind, _ prefix: String, _ next: String) async throws
        -> NumberingSaveOutcome
    {
        try await h.store.saveNumbering(
            for: kind, prefixText: prefix, nextText: next, now: today, profileDefaults: h.defaults)
    }

    @Test("NUM-03, NUM-07: one save writes both fields and the edit time, and returns the true next number")
    func numberingSave() async throws {
        let h = try Harness()
        #expect(try await save(h, .invoice, "fac", "215") == .saved(DocumentNumber(prefix: "FAC", value: 215)))
        let profile = try h.profile()
        #expect(profile.invoicePrefix == "FAC" && profile.nextInvoiceNumber == 215)
        #expect(profile.nextInvoiceNumberEditedAt == today && profile.editedAt == today)
        #expect(profile.nextEstimateNumberEditedAt == nil)
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "FAC-0215")
    }

    @Test("NUM-03: the typed value is never replaced: 42 is refused with the next free number, 43 is saved")
    func refusedKeepsNothing() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextInvoiceNumber = 42 }
        try await h.seedFinalized(.invoice)
        try h.editProfile { $0.nextInvoiceNumber = 500 }
        try await h.seedFinalized(.invoice)

        guard case .refused(let sheet) = try await save(h, .invoice, "INV", "42") else {
            Issue.record("INV-0042 is used")
            return
        }
        #expect(
            sheet.evaluate(prefixText: "INV", nextText: "42").nextIssue
                == .used(DocumentNumber(prefix: "INV", value: 42), nextFree: 43))
        #expect(try h.profile().nextInvoiceNumber == 501)

        #expect(try await save(h, .invoice, "INV", "43") == .saved(DocumentNumber(prefix: "INV", value: 43)))
        #expect(try h.profile().nextInvoiceNumber == 43)
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0043")
        // Counting reaches the used 500 later and steps over it.
        try h.editProfile { $0.nextInvoiceNumber = 500 }
        #expect(try await h.store.nextNumber(for: .invoice, profileDefaults: h.defaults).value == 501)
    }

    @Test("NUM-07: the facts are read fresh inside the save: a number taken meanwhile is refused")
    func takenMeanwhile() async throws {
        let h = try Harness()
        let sheet = try await h.store.numberingSheet(for: .invoice, profileDefaults: h.defaults)
        #expect(sheet.evaluate(prefixText: "INV", nextText: "5").canSave)
        try h.editProfile { $0.nextInvoiceNumber = 5 }
        try await h.seedFinalized(.invoice)
        guard case .refused(let fresh) = try await save(h, .invoice, "INV", "5") else {
            Issue.record("INV-0005 was taken while the sheet was open")
            return
        }
        #expect(
            fresh.evaluate(prefixText: "INV", nextText: "5").nextIssue
                == .used(DocumentNumber(prefix: "INV", value: 5), nextFree: 6))
    }

    @Test("NUM-04: a prefix is saved in capitals, and a bad or shared one is refused")
    func prefixes() async throws {
        let h = try Harness()
        #expect(try await save(h, .invoice, "fac", "1") == .saved(DocumentNumber(prefix: "FAC", value: 1)))
        #expect(try h.profile().invoicePrefix == "FAC")
        for bad in ["", "ABCDEFG", "A-B", "est", "66666", "void"] {
            guard case .refused = try await save(h, .invoice, bad, "1") else {
                Issue.record("\(bad) is not a prefix invoices can use")
                continue
            }
        }
        #expect(try h.profile().invoicePrefix == "FAC")
    }

    @Test("NUM-04: with QUO-0001 an estimate, invoices cannot take QUO, even after estimates moved on")
    func otherTypesPastPrefix() async throws {
        let h = try Harness()
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        try await h.seedFinalized(.estimate)
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")
        guard case .refused(let sheet) = try await save(h, .invoice, "QUO", "1") else {
            Issue.record("Estimates already used QUO")
            return
        }
        #expect(sheet.evaluate(prefixText: "QUO", nextText: "1").prefixIssue == .usedByOtherKind)
        // And the default never moves onto a prefix invoices used before (TERM-04).
        #expect(try await save(h, .invoice, "COT", "1") == .saved(DocumentNumber(prefix: "COT", value: 1)))
        try await h.seedFinalized(.invoice)
        #expect(try await save(h, .invoice, "INV", "1") == .saved(DocumentNumber(prefix: "INV", value: 1)))
        try h.editProfile {
            $0.estimatePrefix = "ABC"
            $0.estimatePrefixIsDefault = true
        }
        try h.editProfile { $0.documentTermRaw = DocumentTerm.quote.rawValue }
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")
    }

    @Test("NUM-07: an old saved value the rules now refuse does not block saving the other field")
    func oldValueDoesNotBlock() async throws {
        let h = try Harness()
        try h.editProfile { $0.estimatePrefix = "66666" }
        #expect(try await save(h, .estimate, "66666", "44") == .saved(DocumentNumber(prefix: "66666", value: 44)))
    }

    @Test("TERM-04: the estimate prefix follows the word until the user sets their own, and again once typed back")
    func termAndPrefix() async throws {
        let h = try Harness()
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "QUO")
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")

        _ = try await save(h, .estimate, "cot", "1")
        #expect(try !h.profile().estimatePrefixIsDefault)
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "COT")

        _ = try await save(h, .estimate, "quo", "1")
        #expect(try h.profile().estimatePrefixIsDefault)
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")
    }

    @Test("The Estimate or Quote screens name each choice's own next number")
    func choiceNumbers() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 20 }
        #expect(
            try await h.store.nextEstimateNumber(ifTerm: .quote, profileDefaults: h.defaults).display == "QUO-0020")
        #expect(
            try await h.store.nextEstimateNumber(ifTerm: .estimate, profileDefaults: h.defaults).display == "EST-0020")
    }

    @Test("NUM-04, TERM-04: with invoices using QUO, a switch to Quote keeps EST, and follows the word again once free")
    func termPrefixClash() async throws {
        let h = try Harness()
        _ = try await save(h, .invoice, "QUO", "1")
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")
        #expect(try h.profile().estimatePrefixIsDefault)
        _ = try await save(h, .invoice, "INV", "1")
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "QUO")
    }

    @Test("TERM-03: the switch counts estimate drafts and finished estimates, not invoices")
    func estimateCounts() async throws {
        let h = try Harness()
        #expect(try await h.store.estimateCounts() == EstimateCounts(drafts: 0, finished: 0))
        _ = try h.seedDraft(.estimate)
        _ = try h.seedDraft(.invoice)
        _ = try await h.seedFinalized(.estimate)
        _ = try await h.seedFinalized(.invoice)
        #expect(
            try await h.store.estimateCounts()
                == EstimateCounts(drafts: 1, finished: 1, finishedTerm: .estimate, finishedPrefix: "EST"))
    }

    @Test("TERM-03: finished estimates under two words or prefixes have no single word; version drafts aren't counted")
    func estimateCountsMixed() async throws {
        let h = try Harness()
        let first = try await h.seedFinalized(.estimate)
        _ = try await h.store.newVersion(of: first, now: today)
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        _ = try await h.seedFinalized(.estimate)
        let counts = try await h.store.estimateCounts()
        #expect(counts.drafts == 0)
        #expect(counts.finished == 2)
        #expect(counts.finishedTerm == nil)
        #expect(counts.finishedPrefix == nil)
    }

    @Test("PDF-01: template previews use the latest finished invoice, then estimate, never a draft")
    func templateSource() async throws {
        let h = try Harness()
        _ = try h.seedDraft(.invoice)
        #expect(try await h.store.templatePreviewSource() == nil)
        let estimate = try await h.seedFinalized(.estimate, on: day(2026, 12, 10))
        #expect(try await h.store.templatePreviewSource() == estimate)
        _ = try await h.seedFinalized(.invoice, on: day(2026, 12, 1))
        let invoice = try await h.seedFinalized(.invoice, on: day(2026, 12, 5))
        #expect(try await h.store.templatePreviewSource() == invoice)
    }

    @Test("SET-03: currency and terms apply to new documents and leave existing drafts alone")
    func defaultsForNewDocuments() async throws {
        let h = try Harness()
        let before = try h.seedDraft(.invoice)
        try await h.store.updateProfile(
            .currency(CurrencyCode(identifier: "MXN")), now: today, profileDefaults: h.defaults)
        try await h.store.updateProfile(.invoiceTerms(.days(30)), now: today, profileDefaults: h.defaults)
        let after = try h.seedDraft(.invoice)
        #expect(try h.document(before).currencyCode == "USD")
        #expect(try h.document(before).paymentTerms == .days(15))
        #expect(try h.document(after).currencyCode == "MXN")
        #expect(try h.document(after).paymentTerms == .days(30))
    }

    @Test("SET-04: diagnostics counts documents by state")
    func counts() async throws {
        let h = try Harness()
        _ = try h.seedDraft(.estimate)
        _ = try await h.seedFinalized(.invoice)
        let counts = try await h.store.countsByState()
        #expect(counts[.draft] == 1)
        #expect(counts[.unpaid] == 1)
    }
}
