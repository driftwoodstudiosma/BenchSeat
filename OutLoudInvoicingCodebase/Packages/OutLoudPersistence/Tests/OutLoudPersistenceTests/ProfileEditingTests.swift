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

    @Test("NUM-03: the next number can be raised, and a lower one returns to the lowest allowed")
    func nextNumber() async throws {
        let h = try Harness()
        try h.editProfile {
            $0.highestInvoiceNumberUsed = 42
            $0.nextInvoiceNumber = 43
        }
        let low = try await h.store.setNextNumber(12, for: .invoice, now: today, profileDefaults: h.defaults)
        #expect(low == .raisedToLowest(43, highestUsed: 42))
        #expect(try h.profile().nextNumber(for: .invoice) == 43)

        let raised = try await h.store.setNextNumber(215, for: .invoice, now: today, profileDefaults: h.defaults)
        #expect(raised == .saved(215))
        let id = try h.seedDraft(.invoice)
        #expect(try await h.finalize(id).display == "INV-0215")
    }

    @Test("NUM-04: a prefix is saved in capitals, and a bad or shared one is refused")
    func prefixes() async throws {
        let h = try Harness()
        #expect(try await h.store.setPrefix("fac", for: .invoice, now: today, profileDefaults: h.defaults) == nil)
        #expect(try h.profile().invoicePrefix == "FAC")
        #expect(try await h.store.setPrefix("", for: .invoice, now: today, profileDefaults: h.defaults) == .empty)
        #expect(
            try await h.store.setPrefix("ABCDEFG", for: .invoice, now: today, profileDefaults: h.defaults) == .tooLong)
        #expect(
            try await h.store.setPrefix("A-B", for: .invoice, now: today, profileDefaults: h.defaults)
                == .invalidCharacters)
        #expect(
            try await h.store.setPrefix("est", for: .invoice, now: today, profileDefaults: h.defaults)
                == .sameAsOtherKind)
        #expect(try h.profile().invoicePrefix == "FAC")
    }

    @Test("TERM-04: the estimate prefix follows the word until the user sets their own")
    func termAndPrefix() async throws {
        let h = try Harness()
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "QUO")
        // Saving the prefix it already has does not make it the user's own.
        #expect(try await h.store.setPrefix("QUO", for: .estimate, now: today, profileDefaults: h.defaults) == nil)
        try await h.store.updateProfile(.term(.estimate), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")

        #expect(try await h.store.setPrefix("cot", for: .estimate, now: today, profileDefaults: h.defaults) == nil)
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "COT")
    }

    @Test("NUM-04, TERM-04: with invoices using QUO, a switch to Quote keeps EST, and follows the word again once free")
    func termPrefixClash() async throws {
        let h = try Harness()
        #expect(try await h.store.setPrefix("QUO", for: .invoice, now: today, profileDefaults: h.defaults) == nil)
        try await h.store.updateProfile(.term(.quote), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().estimatePrefix == "EST")
        #expect(try h.profile().estimatePrefixIsDefault)
        #expect(try await h.store.setPrefix("INV", for: .invoice, now: today, profileDefaults: h.defaults) == nil)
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
