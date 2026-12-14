import Foundation
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices

/// The one sample job (Styling Guidelines 9.1), as an estimate or as the invoice for the same
/// work. It lives in memory only: it is never saved, never synced and never uses a number
/// (SAMPLE-01). Every detail is invented.
struct SampleJob {
    let kind: DocumentKind
    let customer = "Rosa Kettering"
    let job = "Back stair repair"
    let number: DocumentNumber
    let currency: CurrencyCode
    let term: DocumentTerm
    let issueDate: Date
    /// Valid until for the estimate, due for the invoice: the defaults in Settings (SET-03).
    let endDate: Date

    let company = CompanySnapshot(
        name: "Brindle Falls Woodworks", address: "65 Millrace Ln, Brindle Falls, IA 51734",
        phone: "(515) 555-0163", email: "hello@brindlefalls.example", website: "brindlefalls.example",
        idLabel1: "Lic.", idNumber1: "104-2231")

    let lines = [
        LineValues(
            description: "Remove and rebuild lower stair treads", category: .labor, unit: .hours, quantity: 6,
            price: 85, isTaxable: false),
        LineValues(
            description: "Pressure-treated treads", category: .materials, unit: .each, quantity: 4,
            price: Decimal(string: "62.50"), isTaxable: false),
        LineValues(
            description: "Exterior screws and hardware", category: .materials, unit: .flat, quantity: nil,
            price: 60, isTaxable: false),
    ]

    init(kind: DocumentKind = .estimate, term: DocumentTerm, currency: CurrencyCode, calendar: Calendar) {
        self.kind = kind
        self.term = term
        self.currency = currency
        number = DocumentNumber(prefix: kind == .invoice ? "INV" : term.defaultPrefix, value: 17)
        issueDate = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8)) ?? Date()
        endDate = calendar.date(byAdding: .day, value: kind == .invoice ? 15 : 30, to: issueDate) ?? issueDate
    }

    var totals: Totals { Totals.compute(lines, currency: currency, taxRate: nil) }

    /// The sample as a page, in the user's own template and paper size.
    func renderSource(templateID: String, paper: PaperSize, locale: Locale, calendar: Calendar) -> RenderSource {
        let input = LayoutInput(
            kind: kind, term: term, number: number, issueDate: issueDate,
            dueOrValid: kind == .invoice ? .due(endDate) : .validUntil(endDate),
            company: company,
            customer: CustomerBlock(name: customer, address: "803 Sorrel Ct\nBrindle Falls, IA 51734"),
            jobName: job, lines: lines, totals: totals,
            notes: "Use the side gate. Treads are matched to the existing stringers.", paper: paper, locale: locale,
            timeZone: calendar.timeZone)
        return RenderSource(input: input, template: .named(templateID))
    }
}
