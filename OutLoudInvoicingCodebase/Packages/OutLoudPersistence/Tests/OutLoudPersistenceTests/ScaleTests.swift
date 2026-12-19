import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

/// Round C of the app-wide edge cases: measurements at 5,000 documents. The figures are from the
/// Mac that runs the tests; a phone is slower, so the limits leave room.
@Suite("At 5,000 documents")
struct ScaleTests {
    private static let customers = [
        "Rosa Kettering", "Pat Lindqvist", "Dana Whitfield", "Ray Okafor", "Lena Park", "Hollis Property",
        "José Ortega", "Lucía Ramírez", "Marta Novak", "Idris Bello",
    ]
    private static let jobs = [
        "Back stair repair", "Fence repair", "Back deck rebuild", "Water heater swap", "Porch railing",
        "Unit 3B drywall", "Bathroom tile", "Kitchen cabinets",
    ]

    private func seeded() throws -> Harness {
        let h = try Harness()
        let context = h.context()
        let profile = try ProfileStore.current(in: context, defaults: h.defaults)
        for index in 0..<5000 {
            let draft = Document.draft(
                kind: index % 3 == 0 ? .estimate : .invoice, profile: profile,
                now: day(2026, 1, 1).addingTimeInterval(Double(index) * 3600))
            draft.customerName = "\(Self.customers[index % Self.customers.count]) \(index / 10)"
            draft.jobName = Self.jobs[index % Self.jobs.count]
            draft.customerPhone = "(319) 555-01\(String(format: "%02d", index % 100))"
            context.insert(draft)
            draft.setLines(sampleLines, in: context)
            draft.refreshDerived(settings: profile.taxSettings)
        }
        try context.save()
        return h
    }

    private func milliseconds(_ work: () throws -> Void) rethrows -> Double {
        let clock = ContinuousClock()
        // The first run pays for the store's caches; the list is searched many times.
        try work()
        let runs = 5
        let elapsed = try clock.measure { for _ in 0..<runs { try work() } }
        return Double(elapsed.components.attoseconds) / 1e15 / Double(runs)
            + Double(elapsed.components.seconds) * 1000 / Double(runs)
    }

    @Test("C8: search answers within 100 ms (LIST-12), with several words, a number form and a line")
    func search() throws {
        let h = try seeded()
        for query in [
            "rosa", "rosa stair", "stair rosa 12", "lindqvist 17", "5550142", "(319) 555-0142",
            "kettering 499 hardware",
        ] {
            var count = 0
            let time = try milliseconds { count = try h.list(.all, query: query).count }
            print("C8 search \"\(query)\": \(count) rows in \(String(format: "%.1f", time)) ms")
            #expect(time < 100, "\(query) took \(time) ms")
        }
        // A word every document holds leaves nothing to narrow: it costs what the whole list costs.
        let whole = try milliseconds { _ = try h.list(.all).count }
        let common = try milliseconds { _ = try h.list(.all, query: "hardware").count }
        print(
            "C8 whole list: \(String(format: "%.1f", whole)) ms; a word in every document: \(String(format: "%.1f", common)) ms"
        )
        #expect(common < whole * 2 + 50)
    }

    @Test("E8: customer suggestions come back well inside the time between two keystrokes")
    func suggestions() async throws {
        let h = try seeded()
        let clock = ContinuousClock()
        for text in ["r", "ro", "rosa k", "lind"] {
            _ = try await h.store.customerSuggestions(matching: text, excluding: UUID())
            var found: [CustomerSuggestion] = []
            let elapsed = try await clock.measure {
                found = try await h.store.customerSuggestions(matching: text, excluding: UUID())
            }
            let time = Double(elapsed.components.attoseconds) / 1e15 + Double(elapsed.components.seconds) * 1000
            print("E8 suggestions \"\(text)\": \(found.count) in \(String(format: "%.1f", time)) ms")
            #expect(found.count == 3)
            #expect(time < 100, "\(text) took \(time) ms")
        }
    }
}
