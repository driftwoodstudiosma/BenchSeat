import Foundation
import OutLoudDomain

public enum Search {
    /// One folding for stored text and for what the user types, so "jose" finds José (TD-06).
    public static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Raised when the stored search text gains something, so older documents get it once.
    public static let textVersion = 2

    /// What a row shows in place of its status when the match is only in a line or the notes (LIST-08).
    public enum MatchHint: Equatable, Sendable {
        case line(String)
        case notes(String)
    }

    /// What was typed, as it is compared: every word is looked for on its own, so words from two
    /// fields ("rosa stair") find a document, in any order (LIST-07).
    public struct Terms: Equatable, Sendable {
        public var words: [String]
        /// Set when the text is only digits, spaces and phone punctuation: it is also compared
        /// as one run of digits, so (515) 555 finds a phone stored any way.
        public var digits: String?

        public init(_ query: String) {
            let folded = Search.fold(query)
            words = folded.split(whereSeparator: \.isWhitespace).map(String.init)
            let run = DigitInput.digitsOnly(folded)
            let onlyPhone = folded.allSatisfy { $0.isNumber || $0.isWhitespace || "()+-.".contains($0) }
            digits = !run.isEmpty && onlyPhone && run != folded ? run : nil
        }

        public var isEmpty: Bool { words.isEmpty }

        /// The word the store narrows the fetch by; the rest are checked on the rows it returns.
        /// The longest, since it leaves the fewest rows.
        var anchor: String { words.max { $0.count < $1.count } ?? "" }

        /// Two more words for the store to narrow by, longest first; empty when there are none.
        /// Left out when the text may be one run of digits, which is an either-or the fetch
        /// already covers with the anchor.
        var alsoNarrowBy: (String, String) {
            guard digits == nil else { return ("", "") }
            let rest = words.sorted { $0.count > $1.count }.dropFirst()
            return (rest.first ?? "", rest.dropFirst().first ?? "")
        }

        func found(in text: String) -> Bool {
            if words.allSatisfy(text.contains) { return true }
            return digits.map(text.contains) ?? false
        }
    }
}

extension Document {
    /// Call after any searchable field, line description, the number or the stored total changes.
    public func rebuildSearchText() {
        var primary = [customerName, jobName, address, customerPhone, customerEmail]
        let phoneDigits = DigitInput.digitsOnly(customerPhone)
        if phoneDigits != customerPhone { primary.append(phoneDigits) }
        if let number {
            // INV-0042 as printed, and INV0042 and INV42 for the ways it gets typed.
            let padded = number.display.replacingOccurrences(of: "-", with: "")
            primary += [number.display, padded, "\(number.prefix)\(number.value)"]
        }
        var secondary = orderedLines.map(\.itemDescription) + [notes]
        if state != .draft {
            // Plain digits with the currency's decimals, so 820 finds $820.00 in any region.
            var total = totalAmount
            var rounded = Decimal()
            NSDecimalRound(&rounded, &total, currency.minorUnits, .plain)
            secondary.append(
                rounded.formatted(
                    .number.grouping(.never).precision(.fractionLength(currency.minorUnits))
                        .locale(Locale(identifier: "en_US_POSIX"))))
        }
        let newPrimary = Search.fold(primary.filter { !$0.isEmpty }.joined(separator: " "))
        let newAll = Search.fold((primary + secondary).filter { !$0.isEmpty }.joined(separator: " "))
        // Unchanged text is not written again, so a rebuild touches only the rows it changes.
        if primarySearchText != newPrimary { primarySearchText = newPrimary }
        if searchText != newAll { searchText = newAll }
    }

    public func matches(_ terms: Search.Terms) -> Bool {
        terms.isEmpty || terms.found(in: searchText)
    }

    /// True when every word is found in the customer, job, address, phone, email or number.
    /// These results sort first.
    public func isPrimaryMatch(for query: String) -> Bool {
        let terms = Search.Terms(query)
        return terms.isEmpty || terms.found(in: primarySearchText)
    }

    /// nil for a primary match; otherwise the first line or note line holding one of the words.
    /// Lines load here, so call it only for the few rows on screen.
    public func matchHint(for query: String) -> Search.MatchHint? {
        let terms = Search.Terms(query)
        guard !terms.isEmpty, !terms.found(in: primarySearchText) else { return nil }
        func holdsAWord(_ text: String) -> Bool {
            let folded = Search.fold(text)
            return terms.words.contains(where: folded.contains)
        }
        if let line = orderedLines.first(where: { holdsAWord($0.itemDescription) }) {
            return .line(line.itemDescription)
        }
        let noteLine = notes.split(whereSeparator: \.isNewline).first { holdsAWord(String($0)) }
        return noteLine.map { .notes(String($0).trimmingCharacters(in: .whitespaces)) }
    }
}
