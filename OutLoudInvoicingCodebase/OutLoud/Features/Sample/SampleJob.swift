import Foundation
import OutLoudDomain

/// The one sample job (Styling Guidelines 9.1). It lives in memory only: it is never saved,
/// never synced and never uses a number (SAMPLE-01). Every detail is invented.
struct SampleJob {
    let businessName = "Brindle Falls Woodworks"
    let businessAddress = "65 Millrace Ln, Brindle Falls"
    let businessPhone = "(515) 555-0163"
    let licenseLine = "Lic. 104-2231"
    let customer = "Rosa Kettering"
    let job = "Back stair repair"
    let address = "803 Sorrel Ct, Brindle Falls"
    let notes = "Use the side gate. Treads are matched to the existing stringers."
    let number: String
    let issueDate: Date
    let validUntil: Date
    let currency: CurrencyCode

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

    init(term: DocumentTerm, currency: CurrencyCode, calendar: Calendar) {
        number = DocumentNumber(prefix: term.defaultPrefix, value: 17).display
        self.currency = currency
        issueDate = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8)) ?? Date()
        validUntil = calendar.date(byAdding: .day, value: 30, to: issueDate) ?? issueDate
    }

    var totals: Totals { Totals.compute(lines, currency: currency, taxRate: nil) }
}
