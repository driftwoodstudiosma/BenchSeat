import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

@Suite("Editing a draft (NEW-03, EDIT-03, EDIT-05, EDIT-08, EDIT-13, EDIT-14, DATE-04)")
struct DraftEditingTests {
    private func newEstimate(_ h: Harness) async throws -> DraftSnapshot {
        try await h.store.newDraftSnapshot(kind: .estimate, id: UUID(), profileDefaults: h.defaults)
    }

    @discardableResult
    private func save(_ h: Harness, _ draft: DraftSnapshot, _ content: DraftContent, on date: Date) async throws
        -> DraftSaveOutcome
    {
        try await h.store.saveDraft(
            id: draft.id, kind: draft.kind, content: content, now: date, profileDefaults: h.defaults)
    }

    @Test("A new document left untouched creates nothing")
    func untouchedNewDocument() async throws {
        let h = try Harness()
        let draft = try await newEstimate(h)
        #expect(!draft.isStored && draft.content.terms == .estimate(.days(30)))
        #expect(try await save(h, draft, draft.content, on: day(2026, 12, 8)) == .nothingToSave)
        #expect(try h.list(.all).isEmpty)
    }

    @Test("Entering only a customer name creates one draft, under the id the editor already holds")
    func customerOnly() async throws {
        let h = try Harness()
        let draft = try await newEstimate(h)
        var content = draft.content
        content.customerName = "Rosa Kettering"
        #expect(try await save(h, draft, content, on: day(2026, 12, 8)) == .created)
        let stored = try h.list(.drafts)
        #expect(stored.count == 1 && stored[0].id == draft.id && stored[0].customerName == "Rosa Kettering")
        #expect(stored[0].searchText.contains("rosa kettering"))
        #expect(try await h.store.draftSnapshot(draft.id, profileDefaults: h.defaults).isStored)
    }

    @Test("Scenario A's lines are stored in order and the row's amount follows")
    func linesAndAmount() async throws {
        let h = try Harness()
        let draft = try await newEstimate(h)
        var content = draft.content
        content.customerName = "Rosa Kettering"
        content.lines = [
            DraftLine(values: line("Cabinet install", .labor, .hours, qty: "3.5", price: "80")),
            DraftLine(values: line("Lumber", .materials, .flat, qty: nil, price: "500")),
        ]
        try await save(h, draft, content, on: day(2026, 12, 8))
        #expect(try h.document(draft.id).totalAmount == 780)

        // Lumber is dragged above Cabinet install: the same two records, in the new order.
        content.lines.swapAt(0, 1)
        #expect(try await save(h, draft, content, on: day(2026, 12, 8)) == .updated)
        let stored = try h.document(draft.id)
        #expect(stored.lineValues.map(\.description) == ["Lumber", "Cabinet install"])
        #expect(stored.orderedLines.map(\.id) == content.lines.map(\.id))
        #expect(stored.totalAmount == 780)
    }

    @Test("Deleting a line removes its record and lowers the amount; the others keep their identity")
    func deleteLine() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate)
        var content = try await h.store.draftSnapshot(id, profileDefaults: h.defaults).content
        let kept = [content.lines[0].id, content.lines[2].id]
        content.lines.remove(at: 1)
        try await h.store.saveDraft(
            id: id, kind: .estimate, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        let stored = try h.document(id)
        #expect(stored.orderedLines.map(\.id) == kept && stored.totalAmount == 570)
        #expect(try h.context().fetch(FetchDescriptor<LineItem>()).count == 2)
    }

    @Test("Saving a draft that has not changed leaves its modified date and list position alone")
    func unchangedVisit() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate, created: day(2026, 12, 1))
        let snapshot = try await h.store.draftSnapshot(id, profileDefaults: h.defaults)
        let outcome = try await h.store.saveDraft(
            id: id, kind: .estimate, content: snapshot.content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        #expect(outcome == .unchanged)
        let stored = try h.document(id)
        #expect(stored.modifiedAt == day(2026, 12, 1) && stored.lastActivityAt == day(2026, 12, 1))
    }

    @Test("A change sets the modified date; the list position moves only when the editor closes")
    func changedVisit() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate, created: day(2026, 12, 1))
        var content = try await h.store.draftSnapshot(id, profileDefaults: h.defaults).content
        content.notes = "Use the side entrance."
        try await h.store.saveDraft(
            id: id, kind: .estimate, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        #expect(try h.document(id).modifiedAt == day(2026, 12, 9))
        #expect(try h.document(id).lastActivityAt == day(2026, 12, 1))
        try await h.store.finishEditing(id, now: day(2026, 12, 9, hour: 13))
        #expect(try h.document(id).lastActivityAt == day(2026, 12, 9, hour: 13))
    }

    @Test("A picked date, No end date and Reset are stored as the user chose them")
    func endDate() async throws {
        let h = try Harness()
        let id = try h.seedDraft(.estimate)
        var content = try await h.store.draftSnapshot(id, profileDefaults: h.defaults).content
        #expect(content.endDate == .followsTerms)

        content.endDate = .picked(day(2027, 1, 7))
        try await h.store.saveDraft(
            id: id, kind: .estimate, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        #expect(try h.document(id).validUntil == day(2027, 1, 7) && h.document(id).endDatePickedByUser)

        content.endDate = .picked(nil)
        try await h.store.saveDraft(
            id: id, kind: .estimate, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        #expect(try h.document(id).validUntil == nil && h.document(id).endDatePickedByUser)
        #expect(try h.document(id).resolvedEndDate(issueDate: day(2026, 12, 9), calendar: chicago) == nil)

        content.endDate = .followsTerms
        try await h.store.saveDraft(
            id: id, kind: .estimate, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        let reset = try h.document(id)
        #expect(!reset.endDatePickedByUser)
        #expect(
            reset.resolvedEndDate(issueDate: day(2026, 12, 15), calendar: chicago)
                == chicago.startOfDay(for: day(2027, 1, 14)))
    }

    @Test("A finished document cannot be written through the editor")
    func finishedIsRefused() async throws {
        let h = try Harness()
        let id = try await h.seedFinalized(.invoice)
        var content = try await h.store.draftSnapshot(id, profileDefaults: h.defaults).content
        content.notes = "Changed"
        let outcome = try await h.store.saveDraft(
            id: id, kind: .invoice, content: content, now: day(2026, 12, 9), profileDefaults: h.defaults)
        #expect(outcome == .noLongerDraft)
        #expect(try h.document(id).notes.isEmpty)
    }

    @Test("Typing Ros suggests Rosa Kettering once, with her phone and email, most recent customer first")
    func customerSuggestions() async throws {
        let h = try Harness()
        try h.seedDraft(.invoice, created: day(2026, 12, 1)) {
            $0.customerPhone = "(515) 555-0163"
            $0.customerEmail = "rosa@kettering.example"
            $0.address = "803 Sorrel Ct"
        }
        try h.seedDraft(.estimate, job: "Porch steps", created: day(2026, 12, 5))
        try h.seedDraft(.estimate, customer: "Ross Hale", job: "Gutter cleaning", created: day(2026, 12, 3))
        let deleted = try h.seedDraft(.estimate, customer: "Rosalind Vane", created: day(2026, 12, 6))
        try await h.store.softDelete(deleted, now: day(2026, 12, 6))

        let found = try await h.store.customerSuggestions(matching: "ros", excluding: UUID())
        #expect(found.map(\.name) == ["Rosa Kettering", "Ross Hale"])
        #expect(found[0].jobName == "Porch steps")
        #expect(found[0].phone == "(515) 555-0163" && found[0].email == "rosa@kettering.example")
        #expect(try await h.store.customerSuggestions(matching: "", excluding: UUID()).isEmpty)
    }

    @Test("Typing 803 Sor suggests the address used before, and not the one already in the field")
    func addressSuggestions() async throws {
        let h = try Harness()
        let own = try h.seedDraft(.estimate) { $0.address = "803 Sorrel Ct" }
        try h.seedDraft(.invoice, created: day(2026, 12, 2)) { $0.address = "803 Sorrel Ct" }
        try h.seedDraft(.invoice, created: day(2026, 12, 3)) { $0.address = "803 Sorghum Rd" }

        #expect(
            try await h.store.addressSuggestions(matching: "803 Sor", excluding: own)
                == ["803 Sorghum Rd", "803 Sorrel Ct"])
        #expect(try await h.store.addressSuggestions(matching: "803 sorrel ct", excluding: own).isEmpty)
    }

    @Test("Before typing, the addresses on other documents come most recent first, never a deleted one")
    func addressUses() async throws {
        let h = try Harness()
        let own = try h.seedDraft(.estimate) { $0.address = "41 Wren St" }
        try h.seedDraft(.invoice, created: day(2026, 12, 2)) { $0.address = "803 Sorrel Ct, Brindle Falls" }
        try h.seedDraft(.invoice, customer: "Pat Lindqvist", created: day(2026, 12, 3)) {
            $0.address = "88 Elder Row"
        }
        try h.seedDraft(.invoice, customer: "Dana Whitfield", created: day(2026, 12, 4))
        let gone = try h.seedDraft(.invoice, created: day(2026, 12, 5)) { $0.address = "9 Gone Way" }
        try await h.store.softDelete(gone, now: day(2026, 12, 6))

        let uses = try await h.store.addressUses(excluding: own)
        #expect(uses.map(\.address) == ["88 Elder Row", "803 Sorrel Ct, Brindle Falls"])
        #expect(uses.map(\.customerName) == ["Pat Lindqvist", "Rosa Kettering"])
        #expect(
            RecentAddresses.ranked(uses, customer: "Rosa Kettering").map(\.address)
                == ["803 Sorrel Ct, Brindle Falls", "88 Elder Row"])
    }

    @Test("Email domains from other documents, most recent first, only from addresses that pass the check")
    func recentEmailDomains() async throws {
        let h = try Harness()
        let own = try h.seedDraft(.estimate) { $0.customerEmail = "rosa@own.example" }
        try h.seedDraft(.invoice, created: day(2026, 12, 2)) { $0.customerEmail = "rosa@kettering.example" }
        try h.seedDraft(.invoice, created: day(2026, 12, 3)) { $0.customerEmail = "Pat@BrindleFalls.example" }
        try h.seedDraft(.invoice, created: day(2026, 12, 4)) { $0.customerEmail = "dana@nodot" }

        #expect(
            try await h.store.recentEmailDomains(excluding: own) == ["brindlefalls.example", "kettering.example"])
        #expect(try await h.store.recentEmailDomains(excluding: nil).first == "own.example")
    }
}
