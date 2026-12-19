import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

@Suite("Finalize (LIFE-01, NUM-01 to NUM-06, DATE-01 to DATE-04, TAX-05, ERR-01)")
struct FinalizeTests {
    @Test("The first estimate is EST-0001 and the first invoice INV-0001, on separate counters")
    func firstNumbers() async throws {
        let h = try Harness()
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0001")
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0001")
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0002")
        let profile = try h.profile()
        #expect(profile.nextInvoiceNumber == 3 && profile.nextEstimateNumber == 2)
        #expect(profile.nextInvoiceNumberEditedAt == day(2026, 12, 8))
    }

    @Test("NUM-02: used numbers are stepped over without a question: 0099, then 0121")
    func skipsUsed() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextInvoiceNumber = 100 }
        for _ in 100...120 { try await h.seedFinalized(.invoice) }
        try h.editProfile { $0.nextInvoiceNumber = 99 }
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0099")
        #expect(try h.profile().nextInvoiceNumber == 100)
        #expect(try await h.store.nextNumber(for: .invoice, profileDefaults: h.defaults).display == "INV-0121")
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0121")
        #expect(try h.profile().nextInvoiceNumber == 122)
    }

    @Test("NUM-04: a new prefix set to 1 gives 0001 while the old prefix's 0001 exists")
    func newPrefixFromOne() async throws {
        let h = try Harness()
        let first = try await h.seedFinalized(.invoice)
        try h.editProfile {
            $0.invoicePrefix = "FAC"
            $0.nextInvoiceNumber = 1
        }
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "FAC-0001")
        #expect(try h.document(first).number?.display == "INV-0001")
        try await h.store.detectDuplicateNumbers()
        #expect(try !h.document(first).duplicateNumberFlag)
    }

    @Test("NUM-06: void, replaced and Recently Deleted documents still hold their numbers")
    func stillUsed() async throws {
        let h = try Harness()
        let voided = try await h.seedFinalized(.invoice)
        try await h.store.transition(voided, .void, now: day(2026, 12, 9), calendar: chicago)
        let replaced = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: replaced, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        let deleted = try await h.seedFinalized(.estimate)
        try await h.store.softDelete(deleted, now: day(2026, 12, 9))
        try h.editProfile {
            $0.nextInvoiceNumber = 1
            $0.nextEstimateNumber = 1
        }
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0003")
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0002")
    }

    @Test("Finalize freezes the document: state, date, amounts, snapshot, template and the exact bytes")
    func captures() async throws {
        let h = try Harness()
        try h.editProfile {
            $0.name = "Brindle Falls Woodworks"
            $0.idNumber1 = "104-2231"
            $0.templateID = "compact"
        }
        let id = try h.seedDraft(.invoice)
        try await h.finalize(id, on: day(2026, 12, 3))
        try h.editProfile { $0.name = "Changed afterwards" }

        let invoice = try h.document(id)
        #expect(invoice.state == .unpaid && invoice.number?.display == "INV-0001")
        #expect(invoice.issueDay == cday(2026, 12, 3) && invoice.finalizedAt == day(2026, 12, 3))
        #expect(invoice.dueDay == cday(2026, 12, 18))
        #expect(invoice.subtotalAmount == 820 && invoice.taxAmount == 0 && invoice.totalAmount == 820)
        #expect(invoice.companySnapshot?.name == "Brindle Falls Woodworks")
        #expect(invoice.companySnapshot?.idNumber1 == "104-2231")
        #expect(invoice.templateID == "compact" && invoice.paperSize == .letter)
        #expect(invoice.pdfData == stubPage.pdf && invoice.thumbnailData == stubPage.thumbnail)
        #expect(invoice.issuedTerm == nil)
    }

    @Test("A draft started Monday and finalized Wednesday is dated Wednesday, with the full period from then")
    func datesFollowFinalize() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate, created: day(2026, 12, 8))
        try await h.finalize(id, on: day(2026, 12, 15))
        let estimate = try h.document(id)
        #expect(estimate.issueDay == cday(2026, 12, 15))
        #expect(estimate.validUntilDay == cday(2027, 1, 14))
    }

    @Test("A date the user picked is kept; Due on receipt and No end date store no date")
    func pickedDates() async throws {
        let h = try Harness()
        let picked = try h.seedDraft(.estimate) {
            $0.validUntilDay = cday(2027, 1, 7)
            $0.endDatePickedByUser = true
        }
        try await h.finalize(picked, on: day(2026, 12, 15))
        #expect(try h.document(picked).validUntilDay == cday(2027, 1, 7))

        let onReceipt = try h.seedDraft(.invoice) {
            $0.paymentTerms = .dueOnReceipt
            $0.endDatePickedByUser = true
        }
        try await h.finalize(onReceipt)
        #expect(try h.document(onReceipt).dueDay == nil)
    }

    @Test("A configured next number is used: 215 gives INV-0215, and a new prefix leaves old numbers alone")
    func configuredNumber() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextInvoiceNumber = 215 }
        let first = try await h.seedFinalized(.invoice)
        try h.editProfile { $0.invoicePrefix = "FAC" }
        let second = try await h.seedFinalized(.invoice)
        #expect(try h.document(first).number?.display == "INV-0215")
        #expect(try h.document(second).number?.display == "FAC-0216")
    }

    @Test("Switching to Quote continues the sequence with the new prefix and records the word")
    func quoteSequence() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 19 }
        let estimate = try await h.seedFinalized(.estimate)
        try h.editProfile { $0.documentTerm = .quote }
        let quote = try await h.seedFinalized(.estimate)
        #expect(try h.document(estimate).number?.display == "EST-0019")
        #expect(try h.document(estimate).issuedTerm == .estimate)
        #expect(try h.document(quote).number?.display == "QUO-0020")
        #expect(try h.document(quote).issuedTerm == .quote)
    }

    @Test(
        "A document that cannot be previewed is not finalized and uses no number; an unfinished line does not stop it (VAL-01)"
    )
    func validationFailure() async throws {
        let h = try Harness()
        let empty = try h.seedDraft(.invoice, lines: [])
        let tooLarge = try h.seedDraft(.invoice, lines: [line("Labor", qty: "999999", price: "99999")])
        await #expect(throws: StoreError.self) { try await h.finalize(empty) }
        await #expect(throws: StoreError.self) { try await h.finalize(tooLarge) }
        #expect(try h.document(tooLarge).state == .draft && h.document(tooLarge).number == nil)
        let unfinished = try h.seedDraft(.invoice, lines: [line("Labor", qty: "0", price: "85")])
        #expect(try await h.finalize(unfinished).display == "INV-0001")
    }

    @Test("A page drawn with a number that has since been taken is refused, and nothing changes")
    func numberTaken() async throws {
        let h = try Harness()
        let first = try h.seedDraft(.invoice)
        let second = try h.seedDraft(.invoice, customer: "Pat Lindqvist")
        let stale = try await h.store.finalizePlan(
            for: first, now: day(2026, 12, 8), calendar: chicago, profileDefaults: h.defaults)
        try await h.finalize(second)
        await #expect(throws: StoreError.numberChanged(expected: 1, next: 2)) {
            try await h.store.finalize(plan: stale, rendered: stubPage, calendar: chicago, profileDefaults: h.defaults)
        }
        #expect(try h.document(first).state == .draft && h.document(first).pdfData == nil)
        #expect(try await h.finalize(first).display == "INV-0002")
    }

    @Test("A page drawn before the lines changed is refused")
    func staleContent() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.invoice)
        let stale = try await h.store.finalizePlan(
            for: id, now: day(2026, 12, 8), calendar: chicago, profileDefaults: h.defaults)
        try h.edit(id) { $0.orderedLines[0].price = 90 }
        await #expect(throws: StoreError.planOutOfDate) {
            try await h.store.finalize(plan: stale, rendered: stubPage, calendar: chicago, profileDefaults: h.defaults)
        }
        #expect(try h.document(id).state == .draft)
    }

    @Test("A finalized document cannot be finalized again")
    func twice() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        await #expect(throws: StoreError.notAllowed(.finalize, .unpaid)) { try await h.finalize(id) }
    }
}

@Suite("Tax on documents (TAX-01, TAX-05, LIFE-04)")
struct DocumentTaxTests {
    func taxOn(_ h: Harness, rate: String = "6.625") throws {
        try h.editProfile {
            $0.taxSettings = TaxSettings(
                isEnabled: true, rate: dec(rate), label: "Sales tax", taxableByDefault: [.materials])
        }
    }

    @Test("A draft follows the setting; a finished document keeps the rate it was finalized with")
    func capture() async throws {
        let h = try Harness()
        try taxOn(h)
        let finished = try await h.seedFinalized(.invoice)
        let draft = try h.seedDraft(.invoice)
        #expect(try h.document(draft).totalAmount == dec("840.54"))

        try taxOn(h, rate: "7")
        try await h.store.refreshDraftAmounts(profileDefaults: h.defaults)
        #expect(try h.document(draft).taxAmount == dec("21.70"))
        #expect(try h.document(finished).taxAmount == dec("20.54") && h.document(finished).taxRate == dec("6.625"))
        #expect(try h.document(finished).taxLabel == "Sales tax")
    }

    @Test(
        "Turning tax off removes it from drafts at once and turning it on restores it; finished documents keep theirs")
    func off() async throws {
        let h = try Harness()
        try taxOn(h)
        let finished = try await h.seedFinalized(.invoice)
        let draft = try h.seedDraft(.invoice)
        try h.editProfile { $0.taxSettings.isEnabled = false }
        try await h.store.refreshDraftAmounts(profileDefaults: h.defaults)
        #expect(try h.document(draft).taxAmount == 0 && h.document(draft).totalAmount == 820)
        #expect(try h.document(finished).totalAmount == dec("840.54"))
        try h.editProfile { $0.taxSettings.isEnabled = true }
        try await h.store.refreshDraftAmounts(profileDefaults: h.defaults)
        #expect(try h.document(draft).totalAmount == dec("840.54"))
    }

    @Test("A new version keeps its original's rate even when the setting changed or tax is off, until the user chooses")
    func versionKeepsOriginal() async throws {
        let h = try Harness()
        try taxOn(h)
        let original = try await h.seedFinalized(.invoice)
        try h.editProfile { $0.taxSettings.isEnabled = false }
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.refreshDraftAmounts(profileDefaults: h.defaults)
        #expect(try h.document(v2).taxFromOriginal && h.document(v2).totalAmount == dec("840.54"))

        // Remove tax: the draft follows the current setting from here on.
        try h.edit(v2) { $0.taxFromOriginal = false }
        try await h.store.refreshDraftAmounts(profileDefaults: h.defaults)
        #expect(try h.document(v2).totalAmount == 820)
        try await h.finalize(v2, on: day(2026, 12, 9))
        #expect(try h.document(v2).taxRate == nil && h.document(v2).totalAmount == 820)
    }
}

@Suite("Status changes (LIST-05, LIST-09, LIFE-03, LIFE-06)")
struct TransitionTests {
    @Test("Mark paid records today, moves the row to the top, and Undo puts both back")
    func markPaid() async throws {
        let h = try Harness()
        let older = try await h.seedFinalized(.invoice, customer: "Pat Lindqvist", on: day(2026, 12, 1))
        let newer = try await h.seedFinalized(.invoice, customer: "Rosa Kettering", on: day(2026, 12, 3))
        let receipt = try await h.store.transition(older, .markPaid, now: day(2026, 12, 8), calendar: chicago)
        #expect(try h.document(older).state == .paid && h.document(older).paidDay == cday(2026, 12, 8))
        #expect(try h.list(.all).map(\.id) == [older, newer])
        #expect(try h.document(older).pdfData == stubPage.pdf)

        try await h.store.undo(receipt)
        #expect(try h.document(older).state == .unpaid && h.document(older).paidDay == nil)
        #expect(try h.list(.all).map(\.id) == [newer, older])
    }

    @Test("Mark unpaid clears the paid date; Undo restores Paid with the original date")
    func markUnpaid() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice, on: day(2026, 11, 20))
        try await h.store.transition(id, .markPaid, now: day(2026, 12, 1), calendar: chicago)
        let receipt = try await h.store.transition(id, .markUnpaid, now: day(2026, 12, 12), calendar: chicago)
        let unpaid = try h.document(id)
        #expect(unpaid.state == .unpaid && unpaid.paidDay == nil)
        #expect(
            StatusCalculator.status(for: unpaid.statusInput, today: cday(2026, 12, 12))
                == .overdue(daysPastDue: 7))
        try await h.store.undo(receipt)
        #expect(try h.document(id).state == .paid && h.document(id).paidDay == cday(2026, 12, 1))
    }

    @Test("Accepted, declined and open again; Undo restores Open")
    func estimateStatus() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.estimate)
        let receipt = try await h.store.transition(id, .markAccepted, now: day(2026, 12, 9), calendar: chicago)
        #expect(try h.document(id).state == .accepted && h.document(id).acceptedDay == cday(2026, 12, 9))
        try await h.store.undo(receipt)
        #expect(try h.document(id).state == .open && h.document(id).acceptedDay == nil)

        try await h.store.transition(id, .markDeclined, now: day(2026, 12, 9), calendar: chicago)
        try await h.store.transition(id, .reopen, now: day(2026, 12, 10), calendar: chicago)
        #expect(try h.document(id).state == .open && h.document(id).declinedDay == nil)
    }

    @Test(
        "LIFE-03: Undo after Mark Open Again restores Accepted or Declined with the original date and place",
        arguments: [Transition.markAccepted, .markDeclined])
    func undoReopen(answer: Transition) async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.estimate)
        try await h.store.transition(id, answer, now: day(2026, 12, 9), calendar: chicago)
        let receipt = try await h.store.transition(id, .reopen, now: day(2026, 12, 10), calendar: chicago)
        #expect(try h.document(id).lastActivityAt == day(2026, 12, 10))
        try await h.store.undo(receipt)
        let estimate = try h.document(id)
        #expect(estimate.state == (answer == .markAccepted ? .accepted : .declined))
        #expect((answer == .markAccepted ? estimate.acceptedDay : estimate.declinedDay) == cday(2026, 12, 9))
        #expect(estimate.lastActivityAt == day(2026, 12, 9))
    }

    @Test("Void is final: no later change or Undo replaces it, and its version draft is discarded")
    func voidIsFinal() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: id, now: day(2026, 12, 9))
        let paidReceipt = try await h.store.transition(id, .markPaid, now: day(2026, 12, 9), calendar: chicago)
        try await h.store.transition(id, .void, now: day(2026, 12, 10), calendar: chicago)
        #expect(try h.document(id).state == .void && h.document(id).voidedAt == day(2026, 12, 10))
        #expect(try !h.exists(v2))
        #expect(try h.list(.invoices).map(\.id) == [id])
        await #expect(throws: StoreError.notAllowed(.markPaid, .void)) {
            try await h.store.transition(id, .markPaid, now: day(2026, 12, 11), calendar: chicago)
        }
        await #expect(throws: StoreError.undoNoLongerPossible) { try await h.store.undo(paidReceipt) }
        await #expect(throws: StoreError.self) { try await h.store.softDelete(id, now: day(2026, 12, 11)) }
        #expect(try h.document(id).state == .void)
    }

    @Test("A change the state does not allow is refused and leaves the document as it was")
    func refused() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        await #expect(throws: StoreError.notAllowed(.markPaid, .open)) {
            try await h.store.transition(estimate, .markPaid, now: day(2026, 12, 9), calendar: chicago)
        }
        await #expect(throws: StoreError.notAllowed(.finalize, .open)) {
            try await h.store.transition(estimate, .finalize, now: day(2026, 12, 9), calendar: chicago)
        }
        #expect(try h.document(estimate).state == .open && h.document(estimate).lastActivityAt == day(2026, 12, 8))
        await #expect(throws: StoreError.self) {
            try await h.store.transition(UUID(), .markPaid, now: .now, calendar: chicago)
        }
    }
}

@Suite("Versions (LIFE-04, LIFE-05, LIFE-09, TERM-05)")
struct VersionTests {
    @Test("Replace with new version makes one v2 draft with the same number; asking again opens the same draft")
    func oneDraft() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        #expect(try await h.store.newVersion(of: original, now: day(2026, 12, 10)) == v2)
        let draft = try h.document(v2)
        #expect(draft.state == .draft && draft.isVersionDraft && draft.number?.display == "INV-0001 v2")
        #expect(draft.lineValues == sampleLines && draft.customerName == "Rosa Kettering")
        #expect(try h.document(original).state == .unpaid)
        #expect(try h.list(.all).map(\.id) == [v2, original])
        #expect(try h.list(.drafts).map(\.id) == [v2])
    }

    @Test("Finalizing v2 replaces the original, uses no new number and leaves one row in the list")
    func finalizeVersion() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try h.edit(v2) { $0.orderedLines[2].price = 120 }
        #expect(try await h.finalize(v2, on: day(2026, 12, 9)).display == "INV-0001 v2")
        #expect(try h.document(original).state == .replaced && h.document(original).totalAmount == 820)
        #expect(try h.document(original).pdfData == stubPage.pdf)
        #expect(try h.document(v2).state == .unpaid && h.document(v2).totalAmount == 880)
        #expect(try h.list(.all).map(\.id) == [v2])
        #expect(try h.list(.all, query: "rosa").map(\.id) == [v2])
        #expect(try h.profile().nextInvoiceNumber == 2)
        #expect(try await h.finalize(h.seedDraft(.invoice)).display == "INV-0002")
        await #expect(throws: StoreError.notAllowed(.newVersion, .replaced)) {
            try await h.store.newVersion(of: original, now: day(2026, 12, 10))
        }
    }

    @Test("A new version of a paid invoice starts Unpaid; of an accepted estimate, Open")
    func startsFresh() async throws {
        let h = try Harness()
        let invoice = try await h.seedFinalized(.invoice)
        try await h.store.transition(invoice, .markPaid, now: day(2026, 12, 8), calendar: chicago)
        let invoiceV2 = try await h.store.newVersion(of: invoice, now: day(2026, 12, 9))
        #expect(try h.document(invoice).state == .paid)
        try await h.finalize(invoiceV2, on: day(2026, 12, 9))
        #expect(try h.document(invoiceV2).state == .unpaid && h.document(invoiceV2).paidDay == nil)

        let estimate = try await h.seedFinalized(.estimate)
        try await h.store.transition(estimate, .markAccepted, now: day(2026, 12, 8), calendar: chicago)
        let estimateV2 = try await h.store.newVersion(of: estimate, now: day(2026, 12, 9))
        try await h.finalize(estimateV2, on: day(2026, 12, 9))
        #expect(try h.document(estimateV2).state == .open)
    }

    @Test("A version keeps its original's word and prefix after a switch to Quote")
    func keepsWord() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        try h.editProfile { $0.documentTerm = .quote }
        let v2 = try await h.store.newVersion(of: estimate, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        #expect(try h.document(v2).number?.display == "EST-0001 v2" && h.document(v2).issuedTerm == .estimate)
    }

    @Test("Abandoning a version draft leaves the original as it was")
    func abandon() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.softDelete(v2, now: day(2026, 12, 9))
        #expect(try h.document(original).state == .unpaid)
        #expect(try h.list(.all).map(\.id) == [original])
    }
}

@Suite("Invoice from an estimate and Duplicate (NEW-04 to NEW-07, LIFE-10)")
struct CopyTests {
    @Test("Converting copies the customer, job, notes and lines in order, links Re:, and leaves the estimate Open")
    func convert() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        let result = try await h.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults)
        let invoice = try h.document(result.invoiceID)
        #expect(result.undo == nil)
        #expect(invoice.kind == .invoice && invoice.state == .draft && invoice.number == nil)
        #expect(invoice.lineValues == sampleLines && invoice.totalAmount == 820)
        #expect(invoice.customerName == "Rosa Kettering" && invoice.jobName == "Back stair repair")
        #expect(invoice.sourceEstimateNumberDisplay == "EST-0001" && invoice.sourceEstimate?.id == estimate)
        #expect(invoice.paymentTerms == .days(15) && !invoice.endDatePickedByUser)
        #expect(Set(invoice.orderedLines.map(\.id)).isDisjoint(with: try h.document(estimate).orderedLines.map(\.id)))
        #expect(try h.document(estimate).state == .open)

        try h.edit(result.invoiceID) { $0.orderedLines[0].price = 1 }
        #expect(try h.document(estimate).lineValues == sampleLines)
    }

    @Test("Finalizing the invoice accepts the estimate on that date; an estimate already accepted keeps its date")
    func invoicingAccepts() async throws {
        let h = try Harness()
        let open = try await h.seedFinalized(.estimate, customer: "Dana Whitfield")
        let accepted = try await h.seedFinalized(.estimate, customer: "Ray Okafor")
        try await h.store.transition(accepted, .markAccepted, now: day(2026, 12, 1), calendar: chicago)
        let declined = try await h.seedFinalized(.estimate, customer: "Pat Lindqvist")
        try await h.store.transition(declined, .markDeclined, now: day(2026, 12, 2), calendar: chicago)

        for estimate in [open, accepted, declined] {
            let invoice = try await h.store.convertToInvoice(
                estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults
            ).invoiceID
            try await h.finalize(invoice, on: day(2026, 12, 9))
        }
        #expect(try h.document(open).state == .accepted && h.document(open).acceptedDay == cday(2026, 12, 9))
        #expect(try h.document(accepted).acceptedDay == cday(2026, 12, 1))
        #expect(try h.document(declined).state == .accepted && h.document(declined).acceptedDay == cday(2026, 12, 9))
    }

    @Test("When the estimate has a newer version, the current version is the one accepted")
    func acceptsCurrentVersion() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        let invoice = try await h.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults
        ).invoiceID
        let v2 = try await h.store.newVersion(of: estimate, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        try await h.finalize(invoice, on: day(2026, 12, 10))
        #expect(try h.document(v2).state == .accepted && h.document(estimate).state == .replaced)
    }

    @Test("A draft estimate is finalized and accepted on the way; Undo makes it a draft again and frees the number")
    func draftSource() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 19 }
        let estimate = try h.seedDraft(.estimate, customer: "José Ortega")
        let before = try h.document(estimate).lastActivityAt
        let plan = try await h.store.finalizePlan(
            for: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults)
        let result = try await h.store.convertToInvoice(
            estimateID: estimate, finalizingDraft: (plan, stubPage), now: day(2026, 12, 9), calendar: chicago,
            profileDefaults: h.defaults)
        #expect(try h.document(estimate).state == .accepted && h.document(estimate).number?.display == "EST-0019")
        #expect(try h.document(estimate).acceptedDay == cday(2026, 12, 9))
        #expect(try h.document(result.invoiceID).sourceEstimateNumberDisplay == "EST-0019")

        #expect(try h.profile().nextEstimateNumber == 20)
        try await h.store.undoDraftConversion(try #require(result.undo), profileDefaults: h.defaults)
        let restored = try h.document(estimate)
        #expect(restored.state == .draft && restored.number == nil && restored.pdfData == nil)
        #expect(restored.acceptedDay == nil && restored.issueDay == nil && restored.lastActivityAt == before)
        #expect(restored.totalAmount == 820 && restored.validUntilDay == nil)
        #expect(try !h.exists(result.invoiceID))
        #expect(try h.profile().nextEstimateNumber == 19)
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0019")
    }

    @Test("NEW-04: with another estimate finalized before Undo, the number is free and Next Number is left alone")
    func draftSourceUndoAfterAnotherFinalize() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 19 }
        let estimate = try h.seedDraft(.estimate, customer: "José Ortega")
        let plan = try await h.store.finalizePlan(
            for: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults)
        let result = try await h.store.convertToInvoice(
            estimateID: estimate, finalizingDraft: (plan, stubPage), now: day(2026, 12, 9), calendar: chicago,
            profileDefaults: h.defaults)
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0020")
        try await h.store.undoDraftConversion(try #require(result.undo), profileDefaults: h.defaults)
        #expect(try h.profile().nextEstimateNumber == 21)
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0021")
        try h.editProfile { $0.nextEstimateNumber = 19 }
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0019")
    }

    @Test("Undo is refused once the invoice draft has been edited, and a draft source needs its rendered page")
    func draftSourceGuards() async throws {
        let h = try Harness()
        let estimate = try h.seedDraft(.estimate)
        await #expect(throws: StoreError.notAllowed(.finalize, .draft)) {
            try await h.store.convertToInvoice(
                estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults)
        }
        let plan = try await h.store.finalizePlan(
            for: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults)
        let result = try await h.store.convertToInvoice(
            estimateID: estimate, finalizingDraft: (plan, stubPage), now: day(2026, 12, 9), calendar: chicago,
            profileDefaults: h.defaults)
        try h.edit(result.invoiceID) { $0.modifiedAt = day(2026, 12, 9, hour: 13) }
        await #expect(throws: StoreError.undoNoLongerPossible) {
            try await h.store.undoDraftConversion(try #require(result.undo), profileDefaults: h.defaults)
        }
        #expect(try h.document(estimate).state == .accepted)
    }

    @Test("An estimate's existing invoice is named until it is voided; a second invoice is allowed")
    func existingInvoice() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        #expect(try await h.store.existingInvoice(for: estimate) == nil)
        let first = try await h.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults
        ).invoiceID
        let asDraft = try #require(try await h.store.existingInvoice(for: estimate))
        #expect(asDraft.id == first && asDraft.number == nil && asDraft.state == .draft)
        let number = try await h.finalize(first, on: day(2026, 12, 9))
        let finalized = try #require(try await h.store.existingInvoice(for: estimate))
        #expect(finalized.id == first && finalized.number == number && finalized.state == .unpaid)
        // The question reads the stored total, in the invoice's own currency (NEW-06, SYNC-06).
        let stored = try h.document(first)
        #expect(finalized.total == Money(amount: stored.totalAmount, currency: stored.currency))
        #expect(finalized.issueDay == stored.issueDay && finalized.dueDay == stored.dueDay)
        try await h.store.transition(first, .markPaid, now: day(2026, 12, 9, hour: 15), calendar: chicago)
        #expect(try await h.store.existingInvoice(for: estimate)?.paidDay == cday(2026, 12, 9))
        try await h.store.transition(first, .markUnpaid, now: day(2026, 12, 9, hour: 16), calendar: chicago)

        let second = try await h.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 10), calendar: chicago, profileDefaults: h.defaults
        ).invoiceID
        #expect(try await h.store.existingInvoice(for: estimate)?.id == second)
        try await h.store.softDelete(second, now: day(2026, 12, 10))
        try await h.store.transition(first, .void, now: day(2026, 12, 11), calendar: chicago)
        #expect(try await h.store.existingInvoice(for: estimate) == nil)
        #expect(try h.document(estimate).state == .accepted)
    }

    @Test(
        "Duplicate is a fresh draft: same content and currency, default dates, no number, version or link; Undo removes it"
    )
    func duplicate() async throws {
        let h = try Harness()
        let original = try h.seedDraft(.invoice) {
            $0.currencyCode = "MXN"
            $0.dueDay = cday(2026, 12, 18)
            $0.endDatePickedByUser = true
            $0.notes = "Thank you."
        }
        try await h.finalize(original)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))

        let copyID = try await h.store.duplicate(v2, now: day(2026, 12, 12), profileDefaults: h.defaults)
        let copy = try h.document(copyID)
        #expect(copy.kind == .invoice && copy.state == .draft && copy.number == nil && copy.version == 1)
        #expect(copy.lineValues == sampleLines && copy.notes == "Thank you." && copy.currencyCode == "MXN")
        #expect(copy.dueDay == nil && !copy.endDatePickedByUser && copy.paymentTerms == .days(15))
        #expect(copy.previousVersion == nil && copy.sourceEstimate == nil && copy.createdAt == day(2026, 12, 12))
        #expect(try h.list(.all).first?.id == copyID)

        try await h.store.discardDraft(copyID)
        #expect(try !h.exists(copyID))
        await #expect(throws: StoreError.notAllowed(.delete, .unpaid)) { try await h.store.discardDraft(v2) }
    }

    @Test("Duplicate for a new customer leaves the customer behind and keeps the job, lines and currency")
    func duplicateForNewCustomer() async throws {
        let h = try Harness()
        let original = try h.seedDraft(.invoice) {
            $0.customerName = "Rosa Kettering"
            $0.customerPhone = "(515) 555-0142"
            $0.customerEmail = "rosa@kettering.example"
            $0.address = "803 Sorrel Ct, Brindle Falls"
            $0.jobName = "Back stair repair"
            $0.notes = "Thank you."
            $0.currencyCode = "MXN"
        }
        try await h.finalize(original)

        let fresh = try h.document(
            try await h.store.duplicate(
                original, for: .newCustomer, now: day(2026, 12, 12), profileDefaults: h.defaults))
        #expect(fresh.customerName.isEmpty && fresh.customerPhone.isEmpty)
        #expect(fresh.customerEmail.isEmpty && fresh.address.isEmpty)
        #expect(fresh.jobName == "Back stair repair" && fresh.notes == "Thank you." && fresh.currencyCode == "MXN")
        #expect(fresh.lineValues == sampleLines && fresh.number == nil && fresh.state == .draft)

        let same = try h.document(
            try await h.store.duplicate(
                original, for: .sameCustomer, now: day(2026, 12, 12), profileDefaults: h.defaults))
        #expect(same.customerName == "Rosa Kettering" && same.customerPhone == "(515) 555-0142")
        #expect(same.customerEmail == "rosa@kettering.example" && same.address == "803 Sorrel Ct, Brindle Falls")
    }
}

@Suite("Delete, restore and purge (LIFE-07, LIFE-08)")
struct DeleteTests {
    @Test("A deleted draft leaves the list and comes back with its content")
    func draft() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.invoice)
        try await h.store.softDelete(id, now: day(2026, 12, 9))
        #expect(try h.list(.all).isEmpty && h.list(.drafts).isEmpty)
        #expect(try h.context().fetch(DocumentQueries.deleted()).map(\.id) == [id])
        try await h.store.restore(id, now: day(2026, 12, 10))
        #expect(try h.document(id).state == .draft && h.document(id).lineValues == sampleLines)
        #expect(try h.document(id).deletedAt == nil && h.document(id).stateBeforeDeletion == nil)
    }

    @Test("Deleting an estimate with versions moves the whole chain as one item; Restore returns it with v2 current")
    func chain() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate, customer: "Dana Whitfield")
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        try await h.store.transition(v2, .markAccepted, now: day(2026, 12, 9), calendar: chicago)
        let invoice = try await h.store.convertToInvoice(
            estimateID: v2, now: day(2026, 12, 9), calendar: chicago, profileDefaults: h.defaults
        ).invoiceID

        try await h.store.softDelete(v2, now: day(2026, 12, 10))
        let deleted = try h.context().fetch(DocumentQueries.deleted())
        #expect(Set(deleted.map(\.id)) == [original, v2])
        #expect(DocumentQueries.recentlyDeletedHeads(deleted).map(\.id) == [v2])
        #expect(try h.document(invoice).sourceEstimateNumberDisplay == "EST-0001")

        try await h.store.restore(original, now: day(2026, 12, 11))
        #expect(try h.document(v2).state == .accepted && h.document(original).state == .replaced)
        #expect(try h.list(.estimates).map(\.id) == [v2])
    }

    @Test("LIFE-07, LIST-09: Undo right after deleting an estimate brings back its chain in its earlier place")
    func undoDelete() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate, customer: "Dana Whitfield")
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        let newer = try await h.seedFinalized(.estimate, on: day(2026, 12, 10))
        let before = try h.list(.estimates).map(\.id)
        #expect(before == [newer, v2])
        let placed = try h.document(v2).lastActivityAt

        try await h.store.softDelete(v2, now: day(2026, 12, 11))
        try await h.store.restore(v2, now: day(2026, 12, 11), keepingPlace: true)

        #expect(try h.document(v2).state == .open && h.document(original).state == .replaced)
        #expect(try h.document(v2).lastActivityAt == placed)
        #expect(try h.list(.estimates).map(\.id) == before)
        #expect(try h.context().fetch(DocumentQueries.deleted()).isEmpty)
    }

    @Test("Finalized invoices are never deleted")
    func invoices() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        await #expect(throws: StoreError.notAllowed(.delete, .unpaid)) {
            try await h.store.softDelete(id, now: day(2026, 12, 9))
        }
        await #expect(throws: StoreError.notAllowed(.delete, .unpaid)) {
            try await h.store.deleteNow(id, profileDefaults: h.defaults)
        }
    }

    @Test("After 30 days a deleted document is removed for good, and its number is never issued again")
    func purge() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 19 }
        let old = try await h.seedFinalized(.estimate)
        let recent = try h.seedDraft(.invoice)
        try await h.store.softDelete(old, now: day(2026, 11, 1))
        try await h.store.softDelete(recent, now: day(2026, 11, 25))

        #expect(
            try await h.store.purgeExpired(
                now: day(2026, 12, 1, hour: 11), calendar: chicago, profileDefaults: h.defaults) == 0)
        #expect(
            try await h.store.purgeExpired(now: day(2026, 12, 2), calendar: chicago, profileDefaults: h.defaults)
                == 1)
        #expect(try !h.exists(old) && h.exists(recent))
        #expect(try h.context().fetchCount(FetchDescriptor<LineItem>()) == sampleLines.count)
        #expect(try h.profile().retiredNumbers == [RetiredNumber(kind: .estimate, prefix: "EST", value: 19)])
        try h.editProfile { $0.nextEstimateNumber = 19 }
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0020")
    }

    @Test("NUM-06: Delete Now retires the number, once for a whole version chain, and lower numbers stay free")
    func deleteNowRetires() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextEstimateNumber = 19 }
        let original = try await h.seedFinalized(.estimate)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        try await h.store.softDelete(v2, now: day(2026, 12, 10))
        try await h.store.deleteNow(v2, profileDefaults: h.defaults)
        #expect(try !h.exists(original) && !h.exists(v2))
        #expect(try h.profile().retiredNumbers == [RetiredNumber(kind: .estimate, prefix: "EST", value: 19)])
        try h.editProfile { $0.nextEstimateNumber = 18 }
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0018")
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0020")
    }

    @Test("NUM-06: a version draft removed for good retires nothing while its original carries the number")
    func versionDraftRetiresNothing() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate)
        let draft = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.softDelete(draft, now: day(2026, 12, 9))
        try await h.store.deleteNow(draft, profileDefaults: h.defaults)
        #expect(try h.profile().retiredNumbers.isEmpty && h.exists(original))
    }

    @Test("Reset Test Data: no documents, nothing retired, both sequences at 1, the profile intact")
    func resetTestData() async throws {
        let h = try Harness()
        try h.editProfile {
            $0.name = "Brindle Falls Woodworks"
            $0.invoicePrefix = "FAC"
        }
        let estimate = try await h.seedFinalized(.estimate)
        try await h.seedFinalized(.invoice)
        try h.seedDraft(.invoice)
        try await h.store.softDelete(estimate, now: day(2026, 12, 9))
        try await h.store.deleteNow(estimate, profileDefaults: h.defaults)
        #expect(try await h.store.documentCount() == 2)
        #expect(try await h.store.resetTestData(now: day(2026, 12, 10), profileDefaults: h.defaults) == 2)
        let profile = try h.profile()
        #expect(try h.context().fetchCount(FetchDescriptor<Document>()) == 0)
        #expect(try h.context().fetchCount(FetchDescriptor<LineItem>()) == 0)
        #expect(profile.retiredNumbers.isEmpty && profile.nextInvoiceNumber == 1 && profile.nextEstimateNumber == 1)
        #expect(profile.name == "Brindle Falls Woodworks" && profile.invoicePrefix == "FAC")
        #expect(try await h.finalize(h.seedDraft(.estimate)).display == "EST-0001")
    }

    @Test("LIFE-08: a discarded version draft is its own row; Delete Now on the estimate leaves it")
    func discardedDraftIsItsOwnRow() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate, customer: "Rosa Kettering")
        let draft = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.softDelete(draft, now: day(2026, 12, 9))
        try await h.store.softDelete(original, now: day(2026, 12, 10))

        let deleted = try h.context().fetch(DocumentQueries.deleted())
        #expect(Set(DocumentQueries.recentlyDeletedHeads(deleted).map(\.id)) == [original, draft])
        await #expect(throws: StoreError.cannotRestore(.originalDeleted("EST-0001"))) {
            try await h.store.restore(draft, now: day(2026, 12, 11))
        }
        try await h.store.deleteNow(original, profileDefaults: h.defaults)
        #expect(try !h.exists(original) && h.exists(draft))
        #expect(try h.context().fetch(DocumentQueries.deleted()).map(\.id) == [draft])
    }

    @Test("LIFE-08: restoring the estimate brings back only what was deleted with it")
    func restoreLeavesTheEarlierDiscard() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate, customer: "Rosa Kettering")
        let draft = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.softDelete(draft, now: day(2026, 12, 9))
        try await h.store.softDelete(original, now: day(2026, 12, 10))
        try await h.store.restore(original, now: day(2026, 12, 11))
        #expect(try h.document(original).state == .open && h.document(draft).state == .deleted)
        // With its original back, the draft can come back too.
        try await h.store.restore(draft, now: day(2026, 12, 11))
        #expect(try h.document(draft).state == .draft)
    }

    @Test("LIFE-04, LIFE-08: a discarded version draft never comes back as a second one")
    func refusedWhenAnotherDraftIsOpen() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.estimate, customer: "Rosa Kettering")
        let discarded = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.store.softDelete(discarded, now: day(2026, 12, 9))
        let current = try await h.store.newVersion(of: original, now: day(2026, 12, 10))
        #expect(current != discarded)
        await #expect(throws: StoreError.cannotRestore(.originalHasNewVersion("EST-0001"))) {
            try await h.store.restore(discarded, now: day(2026, 12, 11))
        }
        #expect(try h.document(discarded).state == .deleted)
    }

    @Test("LIFE-04, LIFE-08: nor as a draft of a void invoice, or of a version already replaced")
    func refusedWhenVoidOrReplaced() async throws {
        let h = try Harness()
        let invoice = try await h.seedFinalized(.invoice, customer: "Rosa Kettering")
        let draft = try await h.store.newVersion(of: invoice, now: day(2026, 12, 9))
        try await h.store.softDelete(draft, now: day(2026, 12, 9))
        try await h.store.transition(invoice, .void, now: day(2026, 12, 10), calendar: chicago)
        await #expect(throws: StoreError.cannotRestore(.originalVoided("INV-0001"))) {
            try await h.store.restore(draft, now: day(2026, 12, 11))
        }

        let estimate = try await h.seedFinalized(.estimate, customer: "Dana Whitfield")
        let discarded = try await h.store.newVersion(of: estimate, now: day(2026, 12, 9))
        try await h.store.softDelete(discarded, now: day(2026, 12, 9))
        let v2 = try await h.store.newVersion(of: estimate, now: day(2026, 12, 10))
        try await h.finalize(v2, on: day(2026, 12, 10))
        await #expect(throws: StoreError.cannotRestore(.originalReplaced("EST-0001"))) {
            try await h.store.restore(discarded, now: day(2026, 12, 11))
        }
    }

    @Test("Delete Now removes a deleted document and its lines immediately")
    func deleteNow() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.invoice)
        try await h.store.softDelete(id, now: day(2026, 12, 9))
        try await h.store.deleteNow(id, profileDefaults: h.defaults)
        #expect(try !h.exists(id))
        #expect(try h.context().fetchCount(FetchDescriptor<LineItem>()) == 0)
    }
}

@Suite("Duplicate numbers (NUM-05)")
struct DuplicateNumberTests {
    /// Two devices each finalized INV-0007 offline; after sync both are in the store.
    func seedClash(_ h: Harness, kind: DocumentKind) async throws -> (earlier: UUID, later: UUID) {
        try h.editProfile {
            $0.nextInvoiceNumber = 7
            $0.nextEstimateNumber = 7
        }
        let earlier = try await h.seedFinalized(kind, customer: "Dana Whitfield", on: day(2026, 12, 8))
        let later = try await h.seedFinalized(kind, customer: "Lena Park", on: day(2026, 12, 9))
        try h.edit(later) {
            $0.numberValue = 7
            $0.rebuildSearchText()
        }
        try await h.store.detectDuplicateNumbers()
        return (earlier, later)
    }

    @Test(
        "Both documents are flagged, neither number changes, and the later one offers Reissue")
    func flagged() async throws {
        let h = try Harness()
        let (earlier, later) = try await seedClash(h, kind: .invoice)
        let other = try await h.seedFinalized(.invoice, customer: "Ray Okafor")
        let pair = [try h.document(earlier), try h.document(later)]
        #expect(pair.allSatisfy(\.duplicateNumberFlag) && pair.map(\.numberValue) == [7, 7])
        #expect(try !h.document(other).duplicateNumberFlag)
        #expect(DuplicateNumberDetector.offersReissue(pair[1], among: pair))
        #expect(!DuplicateNumberDetector.offersReissue(pair[0], among: pair))
    }

    @Test("Reissue voids the later invoice, opens a copy that takes the next number, and clears both warnings")
    func reissueInvoice() async throws {
        let h = try Harness()
        let (earlier, later) = try await seedClash(h, kind: .invoice)
        let copy = try await h.store.reissue(later, now: day(2026, 12, 10), profileDefaults: h.defaults)
        #expect(try h.document(later).state == .void && h.document(later).reissuedAs == copy)
        #expect(try !h.document(later).duplicateNumberFlag && !h.document(earlier).duplicateNumberFlag)
        #expect(try h.document(copy).state == .draft && h.document(copy).customerName == "Lena Park")
        #expect(try await h.finalize(copy, on: day(2026, 12, 10)).value == 9)
        await #expect(throws: StoreError.notADuplicateNumber) {
            try await h.store.reissue(earlier, now: day(2026, 12, 10), profileDefaults: h.defaults)
        }
    }

    @Test("A duplicate estimate cannot be voided, so Reissue moves it to Recently Deleted")
    func reissueEstimate() async throws {
        let h = try Harness()
        let (earlier, later) = try await seedClash(h, kind: .estimate)
        let copy = try await h.store.reissue(later, now: day(2026, 12, 10), profileDefaults: h.defaults)
        #expect(try h.document(later).state == .deleted && h.document(copy).state == .draft)
        #expect(try !h.document(earlier).duplicateNumberFlag)
    }

    @Test("NUM-05: the same type and number under two prefixes is not a duplicate: INV-0043 and FAC-0043")
    func prefixesDiffer() async throws {
        let h = try Harness()
        try h.editProfile { $0.nextInvoiceNumber = 43 }
        let inv = try await h.seedFinalized(.invoice)
        try h.editProfile {
            $0.invoicePrefix = "FAC"
            $0.nextInvoiceNumber = 43
        }
        let fac = try await h.seedFinalized(.invoice)
        #expect(try h.document(fac).number?.display == "FAC-0043")
        try await h.store.detectDuplicateNumbers()
        #expect(try !h.document(inv).duplicateNumberFlag && !h.document(fac).duplicateNumberFlag)
    }

    @Test("A replaced version sharing its successor's number is not a duplicate")
    func versionsAreNotDuplicates() async throws {
        let h = try Harness()
        let original = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: original, now: day(2026, 12, 9))
        try await h.finalize(v2, on: day(2026, 12, 9))
        try await h.store.detectDuplicateNumbers()
        #expect(try !h.document(original).duplicateNumberFlag && !h.document(v2).duplicateNumberFlag)
    }
}

@Suite("New documents (NEW-03, MONEY-03)")
struct DraftTests {
    @Test("A new draft takes the profile's currency and terms, and an untouched one has nothing worth saving")
    func newDraft() throws {
        let h = try Harness()
        try h.editProfile {
            $0.currency = CurrencyCode(identifier: "MXN")
            $0.invoiceTerms = .dueOnReceipt
        }
        let draft = Document.draft(kind: .invoice, profile: try h.profile(), now: day(2026, 12, 8))
        #expect(draft.currencyCode == "MXN" && draft.paymentTerms == .dueOnReceipt && draft.state == .draft)
        #expect(!draft.hasMeaningfulContent)
        draft.customerName = "Rosa Kettering"
        #expect(draft.hasMeaningfulContent)
        #expect(try h.list(.all).isEmpty)
    }

    @Test("A document keeps its currency when the setting changes")
    func currencyIsKept() throws {
        let h = try Harness()
        let id = try h.seedDraft(.invoice)
        try h.editProfile { $0.currency = CurrencyCode(identifier: "MXN") }
        #expect(try h.document(id).currencyCode == "USD")
        #expect(Document.draft(kind: .estimate, profile: try h.profile(), now: .now).currencyCode == "MXN")
    }

    @Test("A draft's shown end date follows today until it is picked")
    func resolvedEndDate() throws {
        let h = try Harness()
        let draft = Document.draft(kind: .invoice, profile: try h.profile(), now: day(2027, 3, 1))
        #expect(
            draft.resolvedEndDay(issueDay: cday(2027, 3, 1))
                == cday(2027, 3, 16))
        #expect(
            draft.resolvedEndDay(issueDay: cday(2027, 3, 5))
                == cday(2027, 3, 20))
        draft.dueDay = cday(2027, 3, 31)
        draft.endDatePickedByUser = true
        #expect(draft.resolvedEndDay(issueDay: cday(2027, 3, 5)) == cday(2027, 3, 31))
        draft.applyDefaultTerms(from: try h.profile())
        #expect(
            draft.resolvedEndDay(issueDay: cday(2027, 3, 5))
                == cday(2027, 3, 20))
    }
}
