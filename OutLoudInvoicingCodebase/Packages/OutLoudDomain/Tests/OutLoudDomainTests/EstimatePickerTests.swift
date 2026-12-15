import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Choose an estimate: placement (NEW-04)")
struct EstimatePickerTests {
    private let draftID = UUID()
    private let finalID = UUID()
    private let dec4 = Date(timeIntervalSince1970: 1_796_342_400)
    private let dec10 = Date(timeIntervalSince1970: 1_796_860_800)

    private func invoice(
        _ state: DocumentState, id: UUID = UUID(), number: String? = nil, versionDraft: Bool = false,
        created: Date? = nil
    ) -> PickerPlacement.LinkedInvoice {
        PickerPlacement.LinkedInvoice(
            id: id, state: state, number: number, isVersionDraft: versionDraft, createdAt: created ?? dec4,
            issueDate: state == .draft ? nil : created ?? dec4)
    }

    @Test(
        "With no live invoice an estimate is in the main list and its tap follows its status",
        arguments: [
            (DocumentState.draft, PickerPlacement.Tap.finalizeAndAcceptFirst),
            (.open, .startInvoice),
            (.accepted, .startInvoice),
            (.declined, .askDeclined),
        ])
    func noInvoice(state: DocumentState, tap: PickerPlacement.Tap) {
        let placement = PickerPlacement(estimateState: state, isVersionDraft: false, invoices: [])
        #expect(placement.group == .main)
        #expect(placement.tap == tap)
        #expect(placement.invoiceNumber == nil && !placement.showsInvoiceDraft)
    }

    @Test("Only void invoices: main list, no question")
    func onlyVoid() {
        let placement = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false, invoices: [invoice(.void, number: "INV-0042")])
        #expect(placement.group == .main)
        #expect(placement.tap == .startInvoice)
        #expect(placement.invoiceNumber == nil)
    }

    @Test("Only an invoice draft: main list, reads Invoice draft, reopens that draft")
    func onlyDraft() {
        let placement = PickerPlacement(
            estimateState: .open, isVersionDraft: false, invoices: [invoice(.draft, id: draftID)])
        #expect(placement.group == .main)
        #expect(placement.showsInvoiceDraft)
        #expect(placement.tap == .reopenInvoiceDraft(draftID))
    }

    @Test("A finalized invoice puts the estimate in Already Invoiced", arguments: [DocumentState.unpaid, .paid])
    func finalized(state: DocumentState) {
        let placement = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false,
            invoices: [invoice(state, id: finalID, number: "INV-0042")])
        #expect(placement.group == .alreadyInvoiced)
        #expect(placement.invoiceNumber == "INV-0042")
        #expect(placement.tap == .askAlreadyInvoiced(open: finalID, number: "INV-0042"))
        #expect(placement.latestInvoiceDate == dec4)
    }

    @Test("A finalized invoice and a newer draft: status names the invoice, the sheet the draft")
    func finalizedAndDraft() {
        let placement = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false,
            invoices: [
                invoice(.unpaid, id: finalID, number: "INV-0042", created: dec4),
                invoice(.draft, id: draftID, created: dec10),
            ])
        #expect(placement.group == .alreadyInvoiced)
        #expect(placement.invoiceNumber == "INV-0042")
        #expect(placement.tap == .askAlreadyInvoiced(open: draftID, number: nil))
    }

    @Test("Declined with a finalized invoice asks only the already-invoiced question")
    func declinedAndInvoiced() {
        let placement = PickerPlacement(
            estimateState: .declined, isVersionDraft: false,
            invoices: [invoice(.unpaid, id: finalID, number: "INV-0042")])
        #expect(placement.group == .alreadyInvoiced)
        #expect(placement.tap == .askAlreadyInvoiced(open: finalID, number: "INV-0042"))
    }

    @Test("Replaced, deleted and version drafts are never shown")
    func hidden() {
        #expect(PickerPlacement(estimateState: .replaced, isVersionDraft: false, invoices: []).group == .hidden)
        #expect(PickerPlacement(estimateState: .deleted, isVersionDraft: false, invoices: []).group == .hidden)
        #expect(PickerPlacement(estimateState: .draft, isVersionDraft: true, invoices: []).group == .hidden)
    }

    @Test("An invoice's version draft never counts on its own; deleted invoices never count")
    func invoiceVersionDraftAndDeleted() {
        let placement = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false,
            invoices: [invoice(.draft, versionDraft: true), invoice(.deleted, number: "INV-0040")])
        #expect(placement.group == .main)
        #expect(placement.tap == .startInvoice)
    }

    @Test("Finalizing the invoice draft moves the estimate to Already Invoiced")
    func finalizingMoves() {
        let before = PickerPlacement(
            estimateState: .open, isVersionDraft: false, invoices: [invoice(.draft, id: draftID)])
        let after = PickerPlacement(
            estimateState: .open, isVersionDraft: false,
            invoices: [invoice(.unpaid, id: draftID, number: "INV-0043")])
        #expect(before.group == .main)
        #expect(after.group == .alreadyInvoiced)
    }

    @Test("Voiding the only invoice moves the estimate back to the main list")
    func voidingMoves() {
        let before = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false,
            invoices: [invoice(.unpaid, id: finalID, number: "INV-0042")])
        let after = PickerPlacement(
            estimateState: .accepted, isVersionDraft: false,
            invoices: [invoice(.void, id: finalID, number: "INV-0042")])
        #expect(before.group == .alreadyInvoiced)
        #expect(after.group == .main && after.tap == .startInvoice)
    }
}
