import Foundation
import OutLoudDomain

/// Wording for the numbering sheet (NUM-07). Whole phrases for each word the user may have
/// chosen, so each can be translated with its own grammar (TERM-07).
enum NumberingWords {
    static func title(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): String(localized: "Invoice Numbering")
        case (.estimate, .estimate): String(localized: "Estimate Numbering")
        case (.estimate, .quote): String(localized: "Quote Numbering")
        }
    }

    static func caption(_ kind: DocumentKind, _ term: DocumentTerm, unchanged: Bool) -> String {
        switch (kind, term, unchanged) {
        case (.invoice, _, false): String(localized: "Next invoice")
        case (.invoice, _, true): String(localized: "Next invoice, unchanged")
        case (.estimate, .estimate, false): String(localized: "Next estimate")
        case (.estimate, .estimate, true): String(localized: "Next estimate, unchanged")
        case (.estimate, .quote, false): String(localized: "Next quote")
        case (.estimate, .quote, true): String(localized: "Next quote, unchanged")
        }
    }

    /// What VoiceOver hears once Save has closed the sheet.
    static func saved(_ kind: DocumentKind, _ term: DocumentTerm, _ number: DocumentNumber) -> String {
        switch (kind, term) {
        case (.invoice, _): String(localized: "Next invoice is \(number.display).")
        case (.estimate, .estimate): String(localized: "Next estimate is \(number.display).")
        case (.estimate, .quote): String(localized: "Next quote is \(number.display).")
        }
    }

    static func note(_ note: NumberingNote) -> String {
        switch note {
        case .lowerThan(let number): String(localized: "Lower than \(number.display), which keeps its number.")
        case .skips(1): String(localized: "Skips 1 number.")
        case .skips(let count): String(localized: "Skips \(count) numbers.")
        }
    }

    static func problem(_ issue: NextNumberIssue) -> String {
        switch issue {
        case .empty: String(localized: "The next number is 1 or higher.")
        case .used(let number, let nextFree):
            String(
                localized:
                    "\(number.display) is already used. The next free number is \(NumberAllocator.padded(nextFree))."
            )
        }
    }

    static var tooManyDigits: String {
        String(localized: "A number can have up to \(NumberAllocator.maxNextNumberDigits) digits.")
    }

    static func use(_ value: Int) -> String {
        String(localized: "Use \(NumberAllocator.padded(value))")
    }

    static func problem(
        _ issue: PrefixIssue, kind: DocumentKind, term: DocumentTerm, prefix: String, locale: Locale
    ) -> String {
        switch issue {
        case .empty: String(localized: "A prefix needs at least one letter or number.")
        // Typing cannot reach these two: the field never takes the character.
        case .tooLong, .invalidCharacters: String(localized: "A prefix needs at least one letter or number.")
        case .digitsTooLong:
            String(
                localized: "A prefix of only numbers can have up to \(PrefixValidator.maxDigitsOnlyLength) digits.")
        case .reserved: String(localized: "A prefix can't be DRAFT, VOID or PAID.")
        case .sameAsOtherKind:
            kind == .invoice
                ? String(
                    localized: "Invoices need a different prefix from \(term.pluralTitle.lowercased(with: locale)).")
                : String(localized: "\(term.pluralTitle) need a different prefix from invoices.")
        case .usedByOtherKind:
            switch (kind, term) {
            case (.invoice, .estimate): String(localized: "Estimates already used \(prefix), so invoices can't.")
            case (.invoice, .quote): String(localized: "Quotes already used \(prefix), so invoices can't.")
            case (.estimate, .estimate): String(localized: "Invoices already used \(prefix), so estimates can't.")
            case (.estimate, .quote): String(localized: "Invoices already used \(prefix), so quotes can't.")
            }
        }
    }
}
