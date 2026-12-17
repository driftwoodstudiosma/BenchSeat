import Foundation
import OutLoudDomain

/// Every word printed on a document comes from this package's String Catalog (PDF-08).
enum Labels {
    private static func word(_ key: String.LocalizationValue) -> String {
        String(localized: key, bundle: .module)
    }

    static func title(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): word("Invoice")
        case (.estimate, .estimate): word("Estimate")
        case (.estimate, .quote): word("Quote")
        }
    }

    static func numberLabel(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): word("Invoice no.")
        case (.estimate, .estimate): word("Estimate no.")
        case (.estimate, .quote): word("Quote no.")
        }
    }

    static func total(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): word("Amount due")
        case (.estimate, .estimate): word("Estimate total")
        case (.estimate, .quote): word("Quote total")
        }
    }

    static func customer(_ kind: DocumentKind) -> String {
        kind == .invoice ? word("Billed to") : word("Prepared for")
    }

    static var date: String { word("Date") }
    static var due: String { word("Due") }
    static var validUntil: String { word("Valid until") }
    static var dueOnReceipt: String { word("Due on receipt") }
    static var job: String { word("Job") }
    static var description: String { word("Description") }
    static var quantity: String { word("Qty") }
    static var rate: String { word("Rate") }
    static var amount: String { word("Amount") }
    static var flatRate: String { word("Flat rate") }
    static var subtotal: String { word("Subtotal") }
    static var payment: String { word("Payment") }
    static var notes: String { word("Notes") }
    static var draft: String { word("Draft") }
    static var provisional: String { word("Provisional number") }
    static var paid: String { word("PAID") }
    static var void: String { word("VOID") }
    static var draftMark: String { word("DRAFT") }

    static func regarding(_ number: String) -> String { word("Re: \(number)") }
    static func dueOn(_ date: String) -> String { word("Due \(date)") }
    static func validUntil(_ date: String) -> String { word("Valid until \(date)") }
    static func by(_ date: String) -> String { word("by \(date)") }
    static func page(_ number: Int, of count: Int) -> String { word("Page \(number) of \(count)") }
    static func tax(_ label: String, _ rate: String) -> String { word("\(label) (\(rate))") }
    static func tax(_ label: String, _ rate: String, on base: String) -> String {
        word("\(label) (\(rate)) on \(base)")
    }

    static func unit(_ unit: LineUnit) -> String {
        switch unit {
        case .hours: word("hr")
        case .days: word("days")
        case .each: word("ea")
        case .feet: word("ft")
        case .squareFeet: word("sq ft")
        case .flat: flatRate
        }
    }

    /// A rate with no quantity yet: $85.00 per hr (PDF-04).
    static func perUnit(_ price: String, _ unit: LineUnit) -> String {
        switch unit {
        case .hours: String(localized: "\(price) per hr", bundle: .module)
        case .days: String(localized: "\(price) per day", bundle: .module)
        case .each: String(localized: "\(price) each", bundle: .module)
        case .feet: String(localized: "\(price) per ft", bundle: .module)
        case .squareFeet: String(localized: "\(price) per sq ft", bundle: .module)
        case .flat: price
        }
    }

    static func category(_ category: LineCategory, laborWord: LaborWord) -> String {
        switch category {
        case .labor: laborWord == .time ? word("Time") : word("Labor")
        case .materials: word("Materials")
        case .other: word("Other")
        }
    }
}
