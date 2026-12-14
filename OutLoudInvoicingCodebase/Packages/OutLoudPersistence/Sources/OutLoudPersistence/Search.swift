import Foundation

public enum Search {
    /// One folding for stored text and for what the user types, so "jose" finds José (TD-06).
    public static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// What a row shows in place of its status when the match is only in a line or the notes (LIST-08).
    public enum MatchHint: Equatable, Sendable {
        case line(String)
        case notes(String)
    }
}

extension Document {
    /// Call after any searchable field, line description or the number changes.
    public func rebuildSearchText() {
        let primary = [customerName, jobName, address, customerPhone, customerEmail, number?.display ?? ""]
        let secondary = orderedLines.map(\.itemDescription) + [notes]
        primarySearchText = Search.fold(primary.filter { !$0.isEmpty }.joined(separator: " "))
        searchText = Search.fold((primary + secondary).filter { !$0.isEmpty }.joined(separator: " "))
    }

    /// True when the query is found in the customer, job, address, phone, email or number.
    /// These results sort first.
    public func isPrimaryMatch(for query: String) -> Bool {
        let folded = Search.fold(query)
        return folded.isEmpty || primarySearchText.contains(folded)
    }

    /// nil for a primary match. Lines load here, so call it only for the few rows on screen.
    public func matchHint(for query: String) -> Search.MatchHint? {
        let folded = Search.fold(query)
        guard !folded.isEmpty, !primarySearchText.contains(folded) else { return nil }
        if let line = orderedLines.first(where: { Search.fold($0.itemDescription).contains(folded) }) {
            return .line(line.itemDescription)
        }
        let noteLine = notes.split(whereSeparator: \.isNewline).first { Search.fold(String($0)).contains(folded) }
        return noteLine.map { .notes(String($0).trimmingCharacters(in: .whitespaces)) }
    }
}
