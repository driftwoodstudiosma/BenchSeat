import Foundation

/// What the numbering sheet reads from the store once, when it opens (NUM-07).
public struct NumberingFacts: Equatable, Sendable {
    /// The other document type's prefix now.
    public var otherKindPrefix: String
    /// Every prefix the other type has finalized a document with, removed documents included.
    public var otherKindUsed: Set<String>
    /// This type's used numbers by prefix: every document that carries one, in any state, and the
    /// numbers of documents removed for good (NUM-06).
    public var used: [String: Set<Int>]

    public init(otherKindPrefix: String, otherKindUsed: Set<String> = [], used: [String: Set<Int>] = [:]) {
        self.otherKindPrefix = otherKindPrefix
        self.otherKindUsed = otherKindUsed
        self.used = used
    }

    public func used(with prefix: String) -> Set<Int> { used[PrefixValidator.normalized(prefix)] ?? [] }
}

public enum NextNumberIssue: Equatable, Sendable {
    /// Empty, zero or not a number.
    case empty
    /// `nextFree` is the first unused number at or above the typed one: what Use offers.
    case used(DocumentNumber, nextFree: Int)
}

public enum NumberingNote: Equatable, Sendable {
    /// The typed number is below this one, the highest used with the typed prefix, which keeps its number.
    case lowerThan(DocumentNumber)
    case skips(Int)
}

/// Every rule of the numbering sheet (NUM-03, NUM-04, NUM-07), so the view holds none and the
/// store can ask again inside the save.
public struct NumberingSheet: Equatable, Sendable {
    public var savedPrefix: String
    public var savedNext: Int
    public var facts: NumberingFacts

    public init(savedPrefix: String, savedNext: Int, facts: NumberingFacts) {
        self.savedPrefix = savedPrefix
        self.savedNext = savedNext
        self.facts = facts
    }

    public struct Evaluation: Equatable, Sendable {
        public var prefixIssue: PrefixIssue?
        public var nextIssue: NextNumberIssue?
        public var hasChanges: Bool
        /// The next number as it would print. While a changed field is not accepted this is the
        /// saved next number, and `previewIsSaved` is true.
        public var preview: DocumentNumber
        public var previewIsSaved: Bool
        public var note: NumberingNote?
        /// What Save writes; nil while a changed field is not accepted.
        public var accepted: Accepted?

        public var canSave: Bool { hasChanges && accepted != nil }
    }

    public struct Accepted: Equatable, Sendable {
        public var prefix: String
        public var next: Int
    }

    /// The next number with nothing typed: the first unused at or above the saved setting.
    public var savedPreview: DocumentNumber {
        DocumentNumber(
            prefix: savedPrefix,
            value: NumberAllocator.firstUnused(from: savedNext, used: facts.used(with: savedPrefix)))
    }

    /// A field whose value was not changed is not checked, so an old saved value the rules would
    /// now refuse never blocks the other field.
    public func evaluate(prefixText: String, nextText: String) -> Evaluation {
        let typedPrefix = PrefixValidator.normalized(prefixText)
        let prefixChanged = typedPrefix != savedPrefix
        let prefixIssue =
            prefixChanged
            ? PrefixValidator.issue(
                for: typedPrefix, otherKindPrefix: facts.otherKindPrefix, otherKindUsed: facts.otherKindUsed)
            : nil

        let typedNext = NumberAllocator.parseNextNumber(nextText, saved: savedNext)
        let nextChanged = typedNext != savedNext
        let used = facts.used(with: typedPrefix)
        var nextIssue: NextNumberIssue?
        if nextChanged {
            if let typedNext {
                if used.contains(typedNext) {
                    nextIssue = .used(
                        DocumentNumber(prefix: typedPrefix, value: typedNext),
                        nextFree: NumberAllocator.firstUnused(from: typedNext, used: used))
                }
            } else {
                nextIssue = .empty
            }
        }

        let hasChanges = prefixChanged || nextChanged
        guard prefixIssue == nil, nextIssue == nil, let next = typedNext else {
            return Evaluation(
                prefixIssue: prefixIssue, nextIssue: nextIssue, hasChanges: hasChanges, preview: savedPreview,
                previewIsSaved: true, note: nil, accepted: nil)
        }
        let preview = DocumentNumber(prefix: typedPrefix, value: NumberAllocator.firstUnused(from: next, used: used))
        var note: NumberingNote?
        if hasChanges {
            let current = NumberAllocator.firstUnused(from: savedNext, used: used)
            if let highest = used.max(), next < highest {
                note = .lowerThan(DocumentNumber(prefix: typedPrefix, value: highest))
            } else if next > current {
                note = .skips(next - current)
            }
        }
        return Evaluation(
            prefixIssue: nil, nextIssue: nil, hasChanges: hasChanges, preview: preview, previewIsSaved: false,
            note: note, accepted: Accepted(prefix: typedPrefix, next: next))
    }
}
