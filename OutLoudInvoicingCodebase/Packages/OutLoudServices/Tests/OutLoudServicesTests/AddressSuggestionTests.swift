import Foundation
import Testing

@testable import OutLoudServices

@Suite("Address suggestions (EDIT-05)")
struct AddressSuggestionTests {
    @Test("One of the user's own addresses is marked own, with the typed start of the street to bold")
    func ownAddress() {
        let own = AddressSuggestion.own(
            street: "803 Sorrel Ct", subtitle: "Brindle Falls", fills: "803 Sorrel Ct, Brindle Falls", typed: "803 sor")
        #expect(own.isOwn)
        #expect(own.titleHighlights == [0..<7])
        #expect(own.address == "803 Sorrel Ct, Brindle Falls")
        // Typed text found later in the street, or nothing typed, marks nothing.
        #expect(
            AddressSuggestion.own(street: "803 Sorrel Ct", subtitle: "", fills: "803 Sorrel Ct", typed: "Sorrel")
                .titleHighlights.isEmpty)
        #expect(
            AddressSuggestion.own(street: "803 Sorrel Ct", subtitle: "", fills: "803 Sorrel Ct").titleHighlights.isEmpty
        )
        #expect(
            AddressSuggestion.own(street: "803 Sorrel Ct", subtitle: "", fills: "803 Sorrel Ct", typed: "  ")
                .titleHighlights.isEmpty)
    }

    @Test("One from Apple is not own and keeps only the highlight ranges that lie inside its title")
    func appleAddress() {
        let ranges = [
            NSValue(range: NSRange(location: 0, length: 3)), NSValue(range: NSRange(location: 4, length: 3)),
            NSValue(range: NSRange(location: 10, length: 9)), NSValue(range: NSRange(location: NSNotFound, length: 2)),
            NSValue(range: NSRange(location: 2, length: 0)),
        ]
        let highlights = AddressSuggestion.highlights(ranges, in: "803 Sorrel Ct")
        #expect(highlights == [0..<3, 4..<7])
        let apple = AddressSuggestion(
            title: "803 Sorrel Ct", subtitle: "Brindle Falls, IA", titleHighlights: highlights)
        #expect(!apple.isOwn)
        #expect(apple.address == "803 Sorrel Ct, Brindle Falls, IA")
    }

    @Test("Offsets count UTF-16 units, as Apple's ranges do, so a street with an accent still marks its start")
    func accents() {
        let own = AddressSuggestion.own(street: "12 Café Row", subtitle: "", fills: "12 Café Row", typed: "12 café")
        #expect(own.titleHighlights == [0..<7])
    }
}
