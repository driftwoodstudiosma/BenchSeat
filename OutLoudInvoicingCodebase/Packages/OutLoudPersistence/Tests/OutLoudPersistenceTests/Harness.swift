import Foundation
import OutLoudDomain
import SwiftData

@testable import OutLoudPersistence

func dec(_ string: String) -> Decimal { Decimal(string: string)! }

let chicago: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/Chicago")!
    return calendar
}()

func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
    chicago.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

/// A calendar day.
func cday(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
    CalendarDay(year: year, month: month, day: day)!
}

func line(
    _ description: String, _ category: LineCategory = .labor, _ unit: LineUnit = .hours,
    qty: String? = "1", price: String? = "1", taxable: Bool = false
) -> LineValues {
    LineValues(
        description: description, category: category, unit: unit,
        quantity: qty.map(dec), price: price.map(dec), isTaxable: taxable)
}

/// The sample job (Styling Guidelines 9.1): $820.00.
let sampleLines: [LineValues] = [
    line("Remove and rebuild lower stair treads", .labor, .hours, qty: "6", price: "85"),
    line("Pressure-treated treads", .materials, .each, qty: "4", price: "62.50", taxable: true),
    line("Exterior screws and hardware", .materials, .flat, qty: nil, price: "60", taxable: true),
]

let stubPage = RenderedDocument(pdf: Data("page".utf8), thumbnail: Data("thumb".utf8))

/// An in-memory store, the actor under test, and a way to seed and read documents from the test.
final class Harness {
    let container: ModelContainer
    let store: DocumentStore
    let defaults = ProfileStore.Defaults(locale: Locale(identifier: "en_US"), taxLabel: "Sales tax")
    // Models are only valid while their context lives, so every context made here is kept.
    private var contexts: [ModelContext] = []

    init() throws {
        container = try StoreFactory.make(mode: .deviceOnly, inMemory: true)
        store = DocumentStore(modelContainer: container)
    }

    func context() -> ModelContext {
        let context = ModelContext(container)
        contexts.append(context)
        return context
    }

    /// A fresh read, so it reflects what the store actor last saved.
    func document(_ id: UUID) throws -> Document {
        guard let found = try context().fetch(DocumentQueries.byID(id)).first else {
            throw StoreError.documentNotFound(id)
        }
        return found
    }

    func exists(_ id: UUID) throws -> Bool {
        try !context().fetch(DocumentQueries.byID(id)).isEmpty
    }

    func profile() throws -> CompanyProfile {
        try ProfileStore.current(in: context(), defaults: defaults)
    }

    func editProfile(_ change: (CompanyProfile) -> Void) throws {
        let context = context()
        let profile = try ProfileStore.current(in: context, defaults: defaults)
        change(profile)
        profile.editedAt = .now
        try context.save()
    }

    @discardableResult
    func seedDraft(
        _ kind: DocumentKind, customer: String = "Rosa Kettering", job: String = "Back stair repair",
        lines: [LineValues] = sampleLines, created: Date = day(2026, 12, 8),
        configure: (Document) -> Void = { _ in }
    ) throws -> UUID {
        let context = context()
        let profile = try ProfileStore.current(in: context, defaults: defaults)
        let draft = Document.draft(kind: kind, profile: profile, now: created)
        draft.customerName = customer
        draft.jobName = job
        context.insert(draft)
        draft.setLines(lines, in: context)
        configure(draft)
        draft.refreshDerived(settings: profile.taxSettings)
        try context.save()
        return draft.id
    }

    func edit(_ id: UUID, _ change: (Document) -> Void) throws {
        let context = context()
        let document = try context.fetch(DocumentQueries.byID(id)).first!
        change(document)
        try context.save()
    }

    @discardableResult
    func finalize(_ id: UUID, on date: Date = day(2026, 12, 8)) async throws -> DocumentNumber {
        let plan = try await store.finalizePlan(for: id, now: date, calendar: chicago, profileDefaults: defaults)
        return try await store.finalize(plan: plan, rendered: stubPage, calendar: chicago, profileDefaults: defaults)
    }

    /// A finalized document in one step.
    @discardableResult
    func seedFinalized(
        _ kind: DocumentKind, customer: String = "Rosa Kettering", lines: [LineValues] = sampleLines,
        on date: Date = day(2026, 12, 8)
    ) async throws -> UUID {
        let id = try seedDraft(kind, customer: customer, lines: lines, created: date)
        try await finalize(id, on: date)
        return id
    }

    func list(_ filter: ListFilter, query: String = "") throws -> [Document] {
        let terms = Search.Terms(query)
        return try context().fetch(DocumentQueries.list(filter: filter, query: query)).filter { $0.matches(terms) }
    }
}
