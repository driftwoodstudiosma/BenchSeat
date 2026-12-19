import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

@Suite("App-wide edge cases, round A")
struct EdgeCaseTests {
    private let today = day(2026, 12, 8)

    // MARK: Search (LIST-07, LIST-08)

    @Test("C3: words from two fields find a document in any order, and one missing word finds nothing")
    func severalWords() throws {
        let h = try Harness()
        try h.seedDraft(.estimate)
        try h.seedDraft(.estimate, customer: "Pat Lindqvist", job: "Stair rail")
        for query in ["rosa stair", "stair rosa", "  ROSA   back ", "rosa screws"] {
            #expect(try h.list(.all, query: query).map(\.customerName) == ["Rosa Kettering"], "\(query)")
        }
        #expect(try h.list(.all, query: "rosa porch").isEmpty)
        #expect(try h.list(.all, query: "stair").count == 2)
        let found = try h.list(.all, query: "rosa screws")
        #expect(DocumentQueries.matching(found, query: "rosa screws").count == 1)
        #expect(found[0].matchHint(for: "rosa screws") == .line("Exterior screws and hardware"))
        #expect(found[0].isPrimaryMatch(for: "kettering back"))
        #expect(!found[0].isPrimaryMatch(for: "kettering screws"))
    }

    @Test("C4: a phone is found by its digits however it was typed or stored")
    func phoneDigits() throws {
        let h = try Harness()
        try h.seedDraft(.estimate) { $0.customerPhone = "(515) 555-0163" }
        try h.seedDraft(.estimate, customer: "Pat Lindqvist") { $0.customerPhone = "5155550142" }
        for query in ["5155550163", "515 555 0163", "515-555-0163", "(515) 555-0163", "5550163"] {
            #expect(try h.list(.all, query: query).map(\.customerName) == ["Rosa Kettering"], "\(query)")
        }
        #expect(try h.list(.all, query: "(515) 555-0142").map(\.customerName) == ["Pat Lindqvist"])
        #expect(try h.document(h.list(.all, query: "5155550163")[0].id).isPrimaryMatch(for: "5155550163"))
    }

    @Test("C5, C6: a number is found without its hyphen or zeros, and a finished document by its total")
    func numberFormsAndTotals() async throws {
        let h = try Harness()
        let invoice = try await h.seedFinalized(.invoice)
        let draft = try h.seedDraft(.estimate, customer: "Pat Lindqvist")
        for query in ["INV-0001", "inv0001", "INV1", "0001"] {
            #expect(try h.list(.all, query: query).map(\.id) == [invoice], "\(query)")
        }
        let total = try h.document(invoice).totalAmount
        #expect(try h.document(draft).totalAmount == total)
        let plain = "\(total).00"
        #expect(try h.list(.all, query: plain).map(\.id) == [invoice])
        #expect(try !h.document(invoice).isPrimaryMatch(for: plain))
    }

    // MARK: Undo (L2)

    @Test("L2: Undo is refused once the document changed again, and applies while it has not")
    func undoAfterAnotherChange() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        let paid = try await h.store.transition(id, .markPaid, now: day(2026, 12, 9), calendar: chicago)
        #expect(paid.resultingState == .paid)
        try await h.store.transition(id, .markUnpaid, now: day(2026, 12, 10), calendar: chicago)
        await #expect(throws: StoreError.undoNoLongerPossible) { try await h.store.undo(paid) }
        #expect(try h.document(id).state == .unpaid && h.document(id).paidDay == nil)

        let again = try await h.store.transition(id, .markPaid, now: day(2026, 12, 11), calendar: chicago)
        try await h.store.undo(again)
        #expect(try h.document(id).state == .unpaid)
        await #expect(throws: StoreError.undoNoLongerPossible) { try await h.store.undo(again) }
    }

    @Test("L2: Undo for a document that is gone is refused, not reported as a failed save")
    func undoAfterRemoval() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate)
        let number = try await h.finalize(id)
        #expect(number.value == 1)
        let receipt = try await h.store.transition(id, .markAccepted, now: day(2026, 12, 9), calendar: chicago)
        try await h.store.softDelete(id, now: day(2026, 12, 10))
        await #expect(throws: StoreError.undoNoLongerPossible) { try await h.store.undo(receipt) }
    }

    // MARK: Use the Default Date (L3)

    @Test("L3: a finalize that fails after Use the Default Date leaves the picked date")
    func failedFinalizeKeepsThePickedDate() async throws {
        let h = try Harness()
        let picked = cday(2026, 12, 1)
        let id = try h.seedDraft(.estimate) {
            $0.endDatePickedByUser = true
            $0.validUntilDay = picked
        }
        let modified = try h.document(id).modifiedAt
        let before = try await h.store.resetEndDateToDefault(id, now: today, profileDefaults: h.defaults)
        #expect(try !h.document(id).endDatePickedByUser)
        try await h.store.restoreEndDate(before)
        let draft = try h.document(id)
        #expect(draft.endDatePickedByUser && draft.validUntilDay == picked && draft.modifiedAt == modified)
        #expect(draft.state == .draft && draft.number == nil)
    }

    // MARK: Text (E1, E2, E6, S2, M6)

    @Test("E1, E2, E6: a saved draft has one-line fields on one line, no blank lines around, and its limits")
    func draftTextIsCleaned() async throws {
        let h = try Harness()
        let draft = try await h.store.newDraftSnapshot(kind: .estimate, id: UUID(), profileDefaults: h.defaults)
        var content = draft.content
        content.customerName = "Rosa\nKettering\t" + String(repeating: "x", count: 200)
        content.jobName = "Back stair\r\nrepair"
        content.address = "\n\n803 Sorrel Ct\nBrindle Falls\n\n"
        content.notes = "  \nThanks.\n\nSee you Monday.\n \n" + String(repeating: "é", count: 5000)
        content.lines = [DraftLine(values: line("\n Rebuild the stair \n" + String(repeating: "a", count: 600)))]
        let outcome = try await h.store.saveDraft(
            id: draft.id, kind: .estimate, content: content, now: today, profileDefaults: h.defaults)
        #expect(outcome == .created)
        let saved = try h.document(draft.id)
        #expect(saved.customerName.hasPrefix("Rosa Kettering x") && saved.customerName.count == TextLimit.name)
        #expect(saved.jobName == "Back stair repair")
        #expect(saved.address == "803 Sorrel Ct\nBrindle Falls")
        #expect(saved.notes.hasPrefix("Thanks.\n\nSee you Monday.") && saved.notes.count == TextLimit.notes)
        let description = saved.orderedLines[0].itemDescription
        #expect(description.hasPrefix("Rebuild the stair") && description.count == TextLimit.lineDescription)

        // The same text again is no change, so a pause in typing writes nothing.
        let again = try await h.store.saveDraft(
            id: draft.id, kind: .estimate, content: content, now: today, profileDefaults: h.defaults)
        #expect(again == .unchanged)
    }

    @Test("E1, E2, E6, S2: the profile is cleaned the same way, and a name of only spaces is empty")
    func profileTextIsCleaned() {
        var fields = ProfileFields()
        fields.name = "   \n  "
        fields.address = "\n12 Alder Row\nBrindle Falls\n"
        fields.phone = " 515-555-0163\n"
        fields.website = "brindlefalls\t.example"
        fields.idLabel1 = String(repeating: "L", count: 30)
        fields.idNumber1 = String(repeating: "9", count: 60)
        fields.paymentInstructions = "\nCheck or cash.\n" + String(repeating: "p", count: 2000)
        let saved = fields.normalized
        #expect(saved.name.isEmpty)
        #expect(
            !SenderIdentity.isIdentified(
                name: saved.name, hasLogo: false, address: "", phone: "", email: ""))
        #expect(saved.address == "12 Alder Row\nBrindle Falls")
        #expect(saved.phone == "515-555-0163")
        #expect(saved.website == "brindlefalls .example")
        #expect(saved.idLabel1.count == TextLimit.idLabel && saved.idNumber1.count == TextLimit.idNumber)
        #expect(saved.paymentInstructions.count == TextLimit.paymentInstructions)
        #expect(saved.normalized == saved)
    }

    @Test("M6, E2: the tax label is one line of at most 24 characters")
    func taxLabelIsCleaned() async throws {
        let h = try Harness()
        let tax = TaxSettings(
            isEnabled: true, rate: 7, label: " State and\ncounty sales tax, combined ", taxableByDefault: [.materials])
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        #expect(try h.profile().taxSettings.label == "State and county sales t")
    }

    // MARK: Tax on with no rate (M2)

    @Test("M2: tax switched on with no rate adds no tax and no label to a draft, and none is captured at finalize")
    func taxOnWithNoRate() async throws {
        let h = try Harness()
        let tax = TaxSettings(isEnabled: true, rate: 0, label: "Sales tax", taxableByDefault: [.materials])
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
        let id = try h.seedDraft(.invoice)
        let effective = try h.document(id).effectiveTax(settings: h.profile().taxSettings)
        #expect(effective.rate == nil && effective.label == nil)
        try await h.finalize(id)
        let invoice = try h.document(id)
        #expect(invoice.taxRate == nil && invoice.taxLabel == nil && invoice.taxAmount == 0)
    }

    // MARK: Calendar days (D1) and the schema (R2)

    @Test("R2, D1: a store written before the December 18 changes opens, and its dates become days once")
    func opensTheEarlierStore() throws {
        let kept = try #require(
            Bundle.module.url(forResource: "Fixtures/StoreBeforeDecember18", withExtension: "store"))
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "OutLoud.store")
        try FileManager.default.copyItem(at: kept, to: url)

        let container = try StoreFactory.make(mode: .deviceOnly, url: url)
        let context = ModelContext(container)
        #expect(try LegacyDates.convert(in: context, calendar: chicago) == 3)
        let documents = try context.fetch(FetchDescriptor<Document>(sortBy: [SortDescriptor(\.numberValue)]))
        #expect(documents.count == 3)
        let invoice = try #require(documents.first { $0.number?.display == "INV-0002" })
        #expect(invoice.issueDay == cday(2026, 12, 8) && invoice.dueDay == cday(2026, 12, 23))
        #expect(invoice.state == .unpaid && invoice.customerName == "Rosa Kettering" && invoice.totalAmount == 820)
        let estimate = try #require(documents.first { $0.kind == .estimate })
        #expect(estimate.issueDay == cday(2026, 12, 8) && estimate.validUntilDay == cday(2027, 1, 7))
        // The old moments are cleared, so the pass finds nothing the next time.
        #expect(try LegacyDates.convert(in: context, calendar: chicago) == 0)
        #expect(try ProfileStore.current(in: context, defaults: Harness().defaults).configuredNext(for: .invoice) >= 1)
    }

    @Test("D1: the owed list sorts by the stored due day, then the issue day")
    func owedOrder() async throws {
        let h = try Harness()
        let late = try await h.seedFinalized(.invoice, customer: "Pat Lindqvist", on: day(2026, 12, 9))
        let early = try await h.seedFinalized(.invoice, on: day(2026, 12, 1))
        #expect(try h.context().fetch(DocumentQueries.owed()).map(\.id) == [early, late])
        #expect(try h.document(early).dueDayRaw == 20_261_216)
    }

    @Test("D1: a status is dated by the day on the device where it was changed")
    func statusDay() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        var auckland = Calendar(identifier: .gregorian)
        auckland.timeZone = TimeZone(identifier: "Pacific/Auckland")!
        // 11 pm on December 9 in Chicago is already December 10 in Auckland.
        try await h.store.transition(id, .markPaid, now: day(2026, 12, 9, hour: 23), calendar: auckland)
        #expect(try h.document(id).paidDay == cday(2026, 12, 10))
    }

    // MARK: The paid date (M4)

    @Test("M4: Paid On changes a paid invoice's day to any day up to today, with Undo")
    func paidOn() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice, on: day(2026, 12, 1))
        let today = cday(2026, 12, 12)
        await #expect(throws: StoreError.self) {
            try await h.store.setPaidDay(id, to: cday(2026, 12, 5), today: today, now: day(2026, 12, 12))
        }
        try await h.store.transition(id, .markPaid, now: day(2026, 12, 12), calendar: chicago)
        let receipt = try await h.store.setPaidDay(id, to: cday(2026, 12, 5), today: today, now: day(2026, 12, 12))
        #expect(try h.document(id).paidDay == cday(2026, 12, 5) && h.document(id).state == .paid)
        await #expect(throws: StoreError.self) {
            try await h.store.setPaidDay(id, to: cday(2026, 12, 13), today: today, now: day(2026, 12, 12))
        }
        try await h.store.undoPaidDay(receipt)
        // Before the issue day is allowed: the invoice may have been written after the money came.
        let early = try await h.store.setPaidDay(id, to: cday(2026, 11, 24), today: today, now: day(2026, 12, 12))
        #expect(try h.document(id).paidDay == cday(2026, 11, 24))
        try await h.store.undoPaidDay(early)
        #expect(try h.document(id).paidDay == cday(2026, 12, 12))
        await #expect(throws: StoreError.undoNoLongerPossible) { try await h.store.undoPaidDay(receipt) }
    }

    // MARK: The device's date (D2)

    @Test("D2: the newest issued document of a type is found by its issue day")
    func newestIssued() async throws {
        let h = try Harness()
        #expect(try await h.store.newestIssued(.invoice) == nil)
        try await h.seedFinalized(.invoice, on: day(2026, 12, 18))
        try await h.seedFinalized(.invoice, customer: "Pat Lindqvist", on: day(2026, 12, 3))
        try await h.seedFinalized(.estimate, on: day(2026, 12, 20))
        #expect(try await h.store.newestIssued(.invoice) == .init(number: "INV-0001", issueDay: cday(2026, 12, 18)))
    }

    // MARK: An invoice from an estimate (C1, C2, L4)

    private func setTax(_ h: Harness, _ rate: Decimal?) async throws {
        let tax = TaxSettings(
            isEnabled: rate != nil, rate: rate ?? 0, label: "Sales tax", taxableByDefault: [.materials])
        try await h.store.updateProfile(.tax(tax), now: today, profileDefaults: h.defaults)
    }

    @Test("C1: an invoice from an estimate keeps the current tax by default and can take the estimate's")
    func sourceTax() async throws {
        let h = try Harness()
        try await setTax(h, 6)
        let lines = [
            line("Labor", qty: "6", price: "85"),
            line("Treads", .materials, .flat, qty: nil, price: "310", taxable: true),
        ]
        let estimate = try await h.seedFinalized(.estimate, lines: lines)
        #expect(try h.document(estimate).totalAmount == dec("838.60"))
        try await setTax(h, 7)
        let result = try await h.store.convertToInvoice(
            estimateID: estimate, now: today, calendar: chicago, profileDefaults: h.defaults)
        let invoice = result.invoiceID
        #expect(try h.document(invoice).totalAmount == dec("841.70"))

        let snapshot = try await h.store.draftSnapshot(invoice, profileDefaults: h.defaults)
        let facts = try #require(snapshot.sourceEstimateFacts)
        #expect(facts.number == "EST-0001" && facts.total.amount == dec("838.60") && facts.taxRate == 6)
        let offer = SourceTaxOffer(
            estimate: facts, draftLines: snapshot.content.lines.map(\.values), currentRate: 7,
            currentLabel: "Sales tax")
        #expect(offer?.action == .useRate(6))

        let taken = try await h.store.useSourceTax(for: invoice, now: today, profileDefaults: h.defaults)
        #expect(taken == DraftTax(rate: 6, label: "Sales tax"))
        #expect(try h.document(invoice).totalAmount == dec("838.60"))
        let after = try await h.store.draftSnapshot(invoice, profileDefaults: h.defaults)
        #expect(after.sourceEstimateFacts == nil && after.taxFromOriginal == DraftTax(rate: 6, label: "Sales tax"))
        // Finalize prints the estimate's rate, whatever the setting says now.
        try await h.finalize(invoice)
        #expect(try h.document(invoice).taxRate == 6 && h.document(invoice).totalAmount == dec("838.60"))
    }

    @Test("C2: an invoice draft knows its estimate has a newer finalized version")
    func newerSourceVersion() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate)
        let invoice = try await h.store.convertToInvoice(
            estimateID: estimate, now: today, calendar: chicago, profileDefaults: h.defaults
        ).invoiceID
        #expect(try await h.store.draftSnapshot(invoice, profileDefaults: h.defaults).newerSourceVersion == nil)
        let v2 = try await h.store.newVersion(of: estimate, now: day(2026, 12, 9))
        #expect(try await h.store.draftSnapshot(invoice, profileDefaults: h.defaults).newerSourceVersion == nil)
        try await h.finalize(v2, on: day(2026, 12, 9))
        #expect(try await h.store.draftSnapshot(invoice, profileDefaults: h.defaults).newerSourceVersion == 2)
    }

    @Test("L4: a version draft knows the business details differ from the ones its original printed")
    func businessDetailsChanged() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        let v2 = try await h.store.newVersion(of: id, now: day(2026, 12, 9))
        #expect(try await !h.store.draftSnapshot(v2, profileDefaults: h.defaults).businessDetailsChanged)
        try h.editProfile { $0.address = "12 Alder Row\nBrindle Falls, IA 51734" }
        #expect(try await h.store.draftSnapshot(v2, profileDefaults: h.defaults).businessDetailsChanged)
    }
}
