import Foundation
import OutLoudDomain

/// Every phrase that carries the user's word for estimates (TERM-07, Styling Guidelines 3.2).
/// Whole phrases, not a word dropped into a sentence, so each can be translated with its article.
extension DocumentTerm {
    var title: String {
        switch self {
        case .estimate: String(localized: "Estimate")
        case .quote: String(localized: "Quote")
        }
    }

    var pluralTitle: String {
        switch self {
        case .estimate: String(localized: "Estimates")
        case .quote: String(localized: "Quotes")
        }
    }

    var draftLabel: String {
        switch self {
        case .estimate: String(localized: "Estimate draft")
        case .quote: String(localized: "Quote draft")
        }
    }

    /// The Estimates filter with nothing finished yet (LIST-11).
    var noneYetTitle: String {
        switch self {
        case .estimate: String(localized: "No estimates yet")
        case .quote: String(localized: "No quotes yet")
        }
    }

    var noneYetDetail: String {
        switch self {
        case .estimate: String(localized: "Estimates appear here once you finalize them.")
        case .quote: String(localized: "Quotes appear here once you finalize them.")
        }
    }

    var newTitle: String {
        switch self {
        case .estimate: String(localized: "New estimate")
        case .quote: String(localized: "New quote")
        }
    }

    var invoiceFromTitle: String {
        switch self {
        case .estimate: String(localized: "Invoice from an estimate")
        case .quote: String(localized: "Invoice from a quote")
        }
    }

    var invoiceFromDetail: String {
        switch self {
        case .estimate: String(localized: "Copy an estimate's lines into a new invoice.")
        case .quote: String(localized: "Copy a quote's lines into a new invoice.")
        }
    }

    var chooseTitle: String {
        switch self {
        case .estimate: String(localized: "Choose an estimate")
        case .quote: String(localized: "Choose a quote")
        }
    }

    var searchPrompt: String {
        switch self {
        case .estimate: String(localized: "Search estimates")
        case .quote: String(localized: "Search quotes")
        }
    }

    var pickerNote: String {
        switch self {
        case .estimate:
            String(
                localized:
                    "The new invoice copies the customer, job details, lines and notes. The estimate stays as it is.")
        case .quote:
            String(
                localized:
                    "The new invoice copies the customer, job details, lines and notes. The quote stays as it is.")
        }
    }

    var totalLabel: String {
        switch self {
        case .estimate: String(localized: "Estimate total")
        case .quote: String(localized: "Quote total")
        }
    }

    var sampleTitle: String {
        switch self {
        case .estimate: String(localized: "Sample estimate")
        case .quote: String(localized: "Sample quote")
        }
    }

    var viewSample: String {
        switch self {
        case .estimate: String(localized: "View sample estimate")
        case .quote: String(localized: "View sample quote")
        }
    }

    var startFirst: String {
        switch self {
        case .estimate: String(localized: "Start your first estimate")
        case .quote: String(localized: "Start your first quote")
        }
    }
}

extension DocumentKind {
    /// The heading for a document of this kind, in the user's word for estimates.
    func title(_ term: DocumentTerm) -> String {
        self == .invoice ? String(localized: "Invoice") : term.title
    }

    func draftLabel(_ term: DocumentTerm) -> String {
        self == .invoice ? String(localized: "Invoice draft") : term.draftLabel
    }

    func newTitle(_ term: DocumentTerm) -> String {
        self == .invoice ? String(localized: "New invoice") : term.newTitle
    }
}

extension LineUnit {
    /// The unit after a quantity on the page: 6 hr, 4 ea.
    var shortLabel: String {
        switch self {
        case .hours: String(localized: "hr")
        case .days: String(localized: "days")
        case .each: String(localized: "ea")
        case .feet: String(localized: "ft")
        case .squareFeet: String(localized: "sq ft")
        case .flat: String(localized: "Flat rate")
        }
    }
}
