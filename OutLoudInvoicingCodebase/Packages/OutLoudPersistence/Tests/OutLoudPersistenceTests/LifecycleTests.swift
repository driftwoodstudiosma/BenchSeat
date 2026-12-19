import Foundation
import OutLoudDomain
import Testing

@testable import OutLoudPersistence

@Suite("Finalize choices and version tax")
struct LifecycleTests {
    @Test("SEND-10: Use 30 days and finalize issues the estimate with the default period")
    func resetEndDate() async throws {
        let harness = try Harness()
        let id = try harness.seedDraft(.estimate) {
            $0.endDatePickedByUser = true
            $0.validUntilDay = cday(2026, 12, 1)
        }
        try await harness.store.resetEndDateToDefault(id, now: day(2026, 12, 8), profileDefaults: harness.defaults)
        try await harness.finalize(id, on: day(2026, 12, 8))

        let estimate = try harness.document(id)
        #expect(estimate.endDatePickedByUser == false)
        #expect(estimate.validUntilDay == cday(2027, 1, 7))
    }

    @Test("SEND-10: keeping a passed date issues the estimate with it")
    func keepPassedDate() async throws {
        let harness = try Harness()
        let id = try harness.seedDraft(.estimate) {
            $0.endDatePickedByUser = true
            $0.validUntilDay = cday(2026, 12, 1)
        }
        try await harness.finalize(id, on: day(2026, 12, 8))
        #expect(try harness.document(id).validUntilDay == cday(2026, 12, 1))
    }

    @Test("LIFE-05: a version draft's snapshot names the original it replaces")
    func versionDraftNamesItsOriginal() async throws {
        let harness = try Harness()
        let original = try await harness.seedFinalized(.invoice)
        let draft = try await harness.store.newVersion(of: original, now: day(2026, 12, 9))
        let snapshot = try await harness.store.draftSnapshot(draft, profileDefaults: harness.defaults)
        let number = try #require(try harness.document(original).number)
        #expect(snapshot.original == VersionOriginal(id: original, number: number.display, state: .unpaid))
        let plain = try await harness.store.draftSnapshot(original, profileDefaults: harness.defaults)
        #expect(plain.original == nil)
    }

    @Test("NEW-04: an estimate moves between the picker's groups as its invoice is finalized and voided")
    func pickerGroups() async throws {
        let harness = try Harness()
        let estimate = try await harness.seedFinalized(.estimate)
        #expect(try harness.document(estimate).pickerPlacement.tap == .startInvoice)

        let invoice = try await harness.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: harness.defaults
        ).invoiceID
        let drafted = try harness.document(estimate).pickerPlacement
        #expect(drafted.group == .main && drafted.showsInvoiceDraft && drafted.tap == .reopenInvoiceDraft(invoice))

        let number = try await harness.finalize(invoice, on: day(2026, 12, 9))
        let invoiced = try harness.document(estimate).pickerPlacement
        #expect(invoiced.group == .alreadyInvoiced && invoiced.invoiceNumber == number.display)

        try await harness.store.transition(invoice, .void, now: day(2026, 12, 10), calendar: chicago)
        let voided = try harness.document(estimate).pickerPlacement
        #expect(voided.group == .main && voided.tap == .startInvoice)
    }

    @Test("NEW-04: a new version still in draft is hidden; its original stays, with the invoice of any version")
    func pickerVersions() async throws {
        let harness = try Harness()
        let estimate = try await harness.seedFinalized(.estimate)
        let invoice = try await harness.store.convertToInvoice(
            estimateID: estimate, now: day(2026, 12, 9), calendar: chicago, profileDefaults: harness.defaults
        ).invoiceID
        try await harness.finalize(invoice, on: day(2026, 12, 9))
        let v2 = try await harness.store.newVersion(of: estimate, now: day(2026, 12, 10))
        #expect(try harness.document(v2).pickerPlacement.group == .hidden)
        #expect(try harness.document(estimate).pickerPlacement.group == .alreadyInvoiced)

        try await harness.finalize(v2, on: day(2026, 12, 10))
        #expect(try harness.document(estimate).pickerPlacement.group == .hidden)
        #expect(try harness.document(v2).pickerPlacement.group == .alreadyInvoiced)
    }

    @Test("LIFE-04: Use the current rate changes only the version draft")
    func useCurrentTax() async throws {
        let harness = try Harness()
        try harness.editProfile {
            $0.taxSettings = TaxSettings(
                isEnabled: true, rate: dec("6.625"), label: "Sales tax", taxableByDefault: [.materials])
        }
        let original = try await harness.seedFinalized(.invoice)
        try harness.editProfile {
            $0.taxSettings = TaxSettings(isEnabled: true, rate: 7, label: "Sales tax", taxableByDefault: [.materials])
        }
        let draft = try await harness.store.newVersion(of: original, now: day(2026, 12, 9))
        #expect(try harness.document(draft).taxRate == dec("6.625"))

        try await harness.store.useCurrentTax(for: draft, now: day(2026, 12, 9), profileDefaults: harness.defaults)

        let version = try harness.document(draft)
        #expect(version.taxFromOriginal == false)
        #expect(version.taxAmount == dec("21.70"))
        #expect(try harness.document(original).taxRate == dec("6.625"))
    }

    @Test("SYNC-06: a late save from an editor never changes a finished document")
    func lateSave() async throws {
        let harness = try Harness()
        let id = try await harness.seedFinalized(.invoice)
        var content = try harness.document(id).draftContent
        content.customerName = "Dana Whitfield"

        let outcome = try await harness.store.saveDraft(
            id: id, kind: .invoice, content: content, now: day(2026, 12, 9), profileDefaults: harness.defaults)

        #expect(outcome == .noLongerDraft)
        #expect(try harness.document(id).customerName == "Rosa Kettering")
    }
}
