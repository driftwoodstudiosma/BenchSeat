import Foundation
import OutLoudDomain
import OutLoudPersistence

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
        case .estimate: String(localized: "Estimates appear here.")
        case .quote: String(localized: "Quotes appear here.")
        }
    }

    /// Recently Deleted's explanation (LIFE-08).
    var recentlyDeletedIntro: String {
        switch self {
        case .estimate:
            String(
                localized:
                    "Deleted drafts and estimates stay here for 30 days, then they're removed from all your devices. Tap one to restore it or delete it now."
            )
        case .quote:
            String(
                localized:
                    "Deleted drafts and quotes stay here for 30 days, then they're removed from all your devices. Tap one to restore it or delete it now."
            )
        }
    }

    var newTitle: String {
        switch self {
        case .estimate: String(localized: "New Estimate")
        case .quote: String(localized: "New Quote")
        }
    }

    var invoiceFromTitle: String {
        switch self {
        case .estimate: String(localized: "Invoice from an Estimate")
        case .quote: String(localized: "Invoice from a Quote")
        }
    }

    var invoiceFromDetail: String {
        switch self {
        case .estimate: String(localized: "Copy an estimate's lines into a new invoice.")
        case .quote: String(localized: "Copy a quote's lines into a new invoice.")
        }
    }

    var noneUninvoicedTitle: String {
        switch self {
        case .estimate: String(localized: "No estimates without invoices")
        case .quote: String(localized: "No quotes without invoices")
        }
    }

    var noneUninvoicedDetail: String {
        switch self {
        case .estimate: String(localized: "Estimates you haven't invoiced appear here.")
        case .quote: String(localized: "Quotes you haven't invoiced appear here.")
        }
    }

    var pickerNoneYetDetail: String {
        switch self {
        case .estimate: String(localized: "Make an estimate first, or start an invoice from scratch.")
        case .quote: String(localized: "Make a quote first, or start an invoice from scratch.")
        }
    }

    var chooseTitle: String {
        switch self {
        case .estimate: String(localized: "Choose an Estimate")
        case .quote: String(localized: "Choose a Quote")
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
        case .estimate: String(localized: "Sample Estimate")
        case .quote: String(localized: "Sample Quote")
        }
    }

    var viewSample: String {
        switch self {
        case .estimate: String(localized: "View Sample Estimate")
        case .quote: String(localized: "View Sample Quote")
        }
    }

    var startFirst: String {
        switch self {
        case .estimate: String(localized: "Start Your First Estimate")
        case .quote: String(localized: "Start Your First Quote")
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
        self == .invoice ? String(localized: "New Invoice") : term.newTitle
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

extension ListTitle {
    /// Title-style, as the bar shows it; the plural follows Estimate or Quote (TERM-07).
    func words(_ term: DocumentTerm) -> String {
        switch self {
        case .allDocuments: String(localized: "All Documents")
        case .estimates: term.pluralTitle
        case .invoices: String(localized: "Invoices")
        case .drafts: String(localized: "Drafts")
        case .unpaidInvoices: String(localized: "Unpaid Invoices")
        }
    }
}
