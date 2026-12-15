import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

@Suite("Company profile (PROF-01, TD-05, NUM-06, TERM-04)")
struct ProfileTests {
    @Test("The first call creates one profile with the region's defaults")
    func creation() throws {
        let h = try Harness()
        let profile = try h.profile()
        #expect(profile.currency == .usd && profile.paperSize == .letter)
        #expect(profile.invoiceTerms == .days(15) && profile.estimateValidity == .days(30))
        #expect(!profile.taxSettings.isEnabled && profile.taxSettings.label == "Sales tax")
        #expect(profile.documentTerm == .estimate && profile.laborWord == .labor && profile.remindMissingCustomer)
        _ = try h.profile()
        #expect(try h.context().fetchCount(FetchDescriptor<CompanyProfile>()) == 1)
    }

    @Test("A profile made in Mexico starts with pesos and Letter; one made in Britain with pounds and A4")
    func regions() throws {
        for (locale, currency, paper) in [("es_MX", "MXN", PaperSize.letter), ("en_GB", "GBP", .a4)] {
            let context = ModelContext(try StoreFactory.make(mode: .deviceOnly, inMemory: true))
            let profile = try ProfileStore.current(
                in: context, defaults: .init(locale: Locale(identifier: locale), taxLabel: "Sales tax"))
            #expect(profile.currency.identifier == currency && profile.paperSize == paper)
        }
    }

    @Test(
        "Two profiles from two devices merge into one: latest edit wins, empty fields are filled, numbers take the maximum"
    )
    func merge() throws {
        let h = try Harness()
        let context = h.context()
        let older = CompanyProfile()
        older.name = "Brindle Falls Woodworks"
        older.phone = "(515) 555-0163"
        older.email = "old@brindlefalls.example"
        older.highestInvoiceNumberUsed = 42
        older.nextInvoiceNumber = 43
        older.editedAt = day(2026, 12, 1)
        let newer = CompanyProfile()
        newer.name = "Brindle Falls Woodworks LLC"
        newer.email = "hello@brindlefalls.example"
        newer.highestInvoiceNumberUsed = 37
        newer.highestEstimateNumberUsed = 19
        newer.editedAt = day(2026, 12, 8)
        context.insert(older)
        context.insert(newer)
        try context.save()

        let merged = try ProfileStore.current(in: context, defaults: h.defaults)
        #expect(merged.name == "Brindle Falls Woodworks LLC")
        #expect(merged.email == "hello@brindlefalls.example")
        #expect(merged.phone == "(515) 555-0163")
        #expect(merged.highestInvoiceNumberUsed == 42 && merged.highestEstimateNumberUsed == 19)
        #expect(merged.nextInvoiceNumber == 43)
        #expect(try h.context().fetchCount(FetchDescriptor<CompanyProfile>()) == 1)
    }

    @Test("The default estimate prefix follows Estimate or Quote; a prefix the user set does not")
    func termAndPrefix() throws {
        let h = try Harness()
        let profile = try h.profile()
        profile.documentTerm = .quote
        #expect(profile.estimatePrefix == "QUO")
        profile.documentTerm = .estimate
        #expect(profile.estimatePrefix == "EST")
        profile.setEstimatePrefix("cot")
        profile.documentTerm = .quote
        #expect(profile.estimatePrefix == "COT" && !profile.estimatePrefixIsDefault)
    }
}

@Suite("Search and list queries (LIST-06 to LIST-09, TD-06)")
struct SearchTests {
    @Test("Search ignores case and accents and matches the number")
    func folding() async throws {
        let h = try Harness()
        let rosa = try h.seedDraft(.invoice) { $0.address = "803 Sorrel Ct" }
        try await h.finalize(rosa)
        _ = try h.seedDraft(.estimate, customer: "José Ortega", job: "Deck")
        for query in ["ros", "SORREL", "0001", "inv-0001"] {
            #expect(try h.list(.all, query: query).map(\.customerName) == ["Rosa Kettering"], "\(query)")
        }
        #expect(try h.list(.all, query: "jose").map(\.customerName) == ["José Ortega"])
        #expect(try h.list(.all, query: "zzz").isEmpty)
    }

    @Test("A match only in a line or the notes is found, sorts after primary matches and says what matched")
    func secondaryMatches() throws {
        let h = try Harness()
        _ = try h.seedDraft(
            .estimate, customer: "Pat Lindqvist", job: "Screws for the porch", lines: [line("Labor")],
            created: day(2026, 12, 1))
        let rosa = try h.seedDraft(.estimate, created: day(2026, 12, 8)) {
            $0.notes = "Thanks.\n50% deposit received Dec 1."
        }
        let found = try h.list(.all, query: "screws")
        #expect(found.map(\.customerName) == ["Rosa Kettering", "Pat Lindqvist"])
        let ordered = DocumentQueries.primaryMatchesFirst(found, query: "screws")
        #expect(ordered.map(\.customerName) == ["Pat Lindqvist", "Rosa Kettering"])
        #expect(ordered[0].matchHint(for: "screws") == nil)
        #expect(ordered[1].matchHint(for: "screws") == .line("Exterior screws and hardware"))
        #expect(try h.document(rosa).matchHint(for: "deposit") == .notes("50% deposit received Dec 1."))
    }

    @Test("Each filter shows exactly its documents, drafts under their kind too, and search applies inside the filter")
    func filters() async throws {
        let h = try Harness()
        let estimate = try await h.seedFinalized(.estimate, customer: "Dana Whitfield", on: day(2026, 12, 1))
        let invoice = try await h.seedFinalized(.invoice, customer: "Pat Lindqvist", on: day(2026, 12, 2))
        let voided = try await h.seedFinalized(.invoice, customer: "Ray Okafor", on: day(2026, 12, 3))
        try await h.store.transition(voided, .void, now: day(2026, 12, 3))
        let draft = try h.seedDraft(.estimate, customer: "José Ortega", created: day(2026, 12, 4))
        let deleted = try h.seedDraft(.invoice, customer: "Lena Park", created: day(2026, 12, 5))
        try await h.store.softDelete(deleted, now: day(2026, 12, 5))

        #expect(try h.list(.all).map(\.id) == [draft, voided, invoice, estimate])
        #expect(try h.list(.estimates).map(\.id) == [draft, estimate])
        #expect(try h.list(.invoices).map(\.id) == [voided, invoice])
        #expect(try h.list(.drafts).map(\.id) == [draft])
        #expect(try h.list(.invoices, query: "pat").map(\.id) == [invoice])
        #expect(try h.list(.estimates, query: "pat").isEmpty)
    }

    @Test("With the same activity time, the newer number comes first")
    func tieBreak() async throws {
        let h = try Harness()
        let first = try await h.seedFinalized(.invoice, customer: "Pat Lindqvist")
        let second = try await h.seedFinalized(.invoice, customer: "Ray Okafor")
        #expect(try h.list(.all).map(\.id) == [second, first])
    }

    @Test("Owed lists unpaid invoices only, oldest due date first")
    func owed() async throws {
        let h = try Harness()
        let later = try await h.seedFinalized(.invoice, customer: "Rosa Kettering", on: day(2026, 12, 3))
        let earlier = try await h.seedFinalized(.invoice, customer: "Pat Lindqvist", on: day(2026, 11, 6))
        let paid = try await h.seedFinalized(.invoice, customer: "Hollis Property", on: day(2026, 11, 20))
        try await h.store.transition(paid, .markPaid, now: day(2026, 12, 1))
        _ = try await h.seedFinalized(.estimate, customer: "Dana Whitfield")
        _ = try h.seedDraft(.invoice, customer: "Lena Park")
        #expect(try h.context().fetch(DocumentQueries.owed()).map(\.id) == [earlier, later])
    }

    @Test("Owed to you: $820 and $640 are $1,460.00 in 2 unpaid invoices")
    func owedOneCurrency() {
        let summary = OwedSummary(
            rows: [(.usd, 820, false), (.usd, 640, true)], profileCurrency: .usd)
        #expect(summary.main == .init(currency: .usd, total: 1460, count: 2, overdueCount: 1))
        #expect(summary.others.isEmpty)
    }

    @Test("Owed to you keeps currencies apart: the setting's currency leads when anything is owed in it")
    func owedCurrencies() {
        let mxn = CurrencyCode(identifier: "MXN")
        let eur = CurrencyCode(identifier: "EUR")
        let withUSD = OwedSummary(
            rows: [(.usd, 820, false), (.usd, 640, true), (mxn, 12500, false)], profileCurrency: .usd)
        #expect(withUSD.main?.currency == .usd && withUSD.main?.total == 1460)
        #expect(withUSD.others.map(\.currency) == [mxn])

        let withoutUSD = OwedSummary(
            rows: [(mxn, 9000, false), (mxn, 3500, false), (eur, 400, false)], profileCurrency: .usd)
        #expect(withoutUSD.main?.currency == mxn && withoutUSD.main?.total == 12500)
        #expect(withoutUSD.others.map(\.currency) == [eur])

        let tie = OwedSummary(rows: [(mxn, 100, false), (eur, 400, false)], profileCurrency: .usd)
        #expect(tie.main?.currency == eur)
        #expect(OwedSummary(rows: [], profileCurrency: .usd).main == nil)
    }
}
