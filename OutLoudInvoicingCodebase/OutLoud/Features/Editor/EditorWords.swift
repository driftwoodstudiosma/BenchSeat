import Foundation
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

/// The document face on the editor page (PDF-01), sized with Dynamic Type.
enum PaperFont {
    static func regular(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        custom(DocumentStyle.standard.regularFont, size, style)
    }

    static func bold(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        custom(DocumentStyle.standard.boldFont, size, style)
    }

    private static func custom(_ name: String, _ size: CGFloat, _ style: Font.TextStyle) -> Font {
        // Asking registers the bundled face the first time.
        guard DocumentFonts.isDocumentFaceAvailable else {
            return .system(size: size, weight: name == DocumentStyle.standard.boldFont ? .bold : .regular)
        }
        return .custom(name, size: size, relativeTo: style)
    }
}

extension LineCategory {
    /// The first category's name follows the Labor or Time setting (TERM-10).
    func title(_ laborWord: LaborWord) -> String {
        switch self {
        case .labor: laborWord == .time ? String(localized: "Time") : String(localized: "Labor")
        case .materials: String(localized: "Materials")
        case .other: String(localized: "Other")
        }
    }
}

extension LineUnit {
    /// The Charge by choice.
    var choiceTitle: String {
        switch self {
        case .hours: String(localized: "Hours")
        case .days: String(localized: "Days")
        case .each: String(localized: "Each")
        case .feet: String(localized: "Ft")
        case .squareFeet: String(localized: "Sq Ft")
        case .flat: String(localized: "Flat")
        }
    }

    /// The label over the quantity field (LINE-03).
    var quantityLabel: String {
        switch self {
        case .hours: String(localized: "Hours")
        case .days: String(localized: "Days")
        case .each, .flat: String(localized: "Qty")
        case .feet: String(localized: "Feet")
        case .squareFeet: String(localized: "Sq Ft")
        }
    }

    /// The label over the price field (LINE-03).
    var priceLabel: String {
        switch self {
        case .hours: String(localized: "Rate per Hour")
        case .days: String(localized: "Day Rate")
        case .each: String(localized: "Price Each")
        case .feet: String(localized: "Price per Ft")
        case .squareFeet: String(localized: "Price per Sq Ft")
        case .flat: String(localized: "Amount")
        }
    }

    var quantityProblem: String {
        switch self {
        case .hours: String(localized: "Enter hours greater than 0")
        case .days: String(localized: "Enter days greater than 0")
        case .each, .flat: String(localized: "Enter a quantity greater than 0")
        case .feet: String(localized: "Enter feet greater than 0")
        case .squareFeet: String(localized: "Enter square feet greater than 0")
        }
    }
}

extension LineUnit {
    /// What an unfinished line still needs, said on the page before Preview (VAL-04).
    var quantityNeeded: String {
        switch self {
        case .hours: String(localized: "hours")
        case .days: String(localized: "days")
        case .each, .flat: String(localized: "a quantity")
        case .feet: String(localized: "feet")
        case .squareFeet: String(localized: "square feet")
        }
    }
}

extension EditorModel {
    /// Needs hours, Needs a price, or Needs hours and a price: the quiet ochre note on a line
    /// that cannot be previewed yet (VAL-04). nil when the line has neither gap.
    func unfinishedNote(_ values: LineValues) -> String? {
        let issues = LineValidator.issues(for: values, currency: currency)
        let quantity = issues.contains(.quantityNotPositive)
        let price = issues.contains(.missingPrice)
        switch (quantity, price) {
        case (true, true): return String(localized: "Needs \(values.unit.quantityNeeded) and a price")
        case (true, false): return String(localized: "Needs \(values.unit.quantityNeeded)")
        case (false, true): return String(localized: "Needs a price")
        case (false, false): return nil
        }
    }
}

extension ValidationIssue {
    /// The short reason shown on the line and under its field (VAL-02).
    func message(for unit: LineUnit) -> String {
        switch self {
        case .missingDescription: String(localized: "Enter a description")
        case .missingPrice, .invalidPrice: String(localized: "Enter a price. Use 0 if free.")
        case .quantityNotPositive: unit.quantityProblem
        case .amountTooLarge: String(localized: "This amount is too large")
        }
    }
}

extension Decimal {
    /// A quick amount on the keypad bar: +¼, +½, +1 (EDIT-15).
    var quickAmountTitle: String {
        if self == Decimal(string: "0.25") { return "+¼" }
        if self == Decimal(string: "0.5") { return "+½" }
        return "+\(self)"
    }

    var quickAmountSpoken: String {
        if self == Decimal(string: "0.25") { return String(localized: "Add a quarter") }
        if self == Decimal(string: "0.5") { return String(localized: "Add a half") }
        return String(localized: "Add one")
    }
}

extension EditorModel {
    /// Labor · 6 hr × $85.00, or Materials · Flat rate (EDIT-07).
    func detailLine(_ values: LineValues, laborWord: LaborWord) -> String {
        let category = values.category.title(laborWord)
        guard values.unit.usesQuantity else { return "\(category) · \(values.unit.shortLabel)" }
        let quantity = QuantityFormatter.string(values.quantity ?? 0, locale: locale)
        return "\(category) · \(quantity) \(values.unit.shortLabel) × \(money(values.price ?? 0))"
    }

    /// The tax row, worded as the PDF words it (PDF-03): the base is named only when some lines are not taxed.
    func taxRowLabel(_ totals: Totals) -> String {
        let rate = ((taxRate ?? 0) / 100).formatted(.percent.precision(.fractionLength(0...3)).locale(locale))
        if totals.taxableBase == totals.subtotal { return "\(taxLabel) (\(rate))" }
        return String(localized: "\(taxLabel) (\(rate)) on \(money(totals.taxableBase.amount))")
    }

    func totalLabel(_ term: DocumentTerm) -> String {
        kind == .invoice ? String(localized: "Invoice total") : term.totalLabel
    }

    func newTotalLabel(_ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): String(localized: "New invoice total")
        case (.estimate, .estimate): String(localized: "New estimate total")
        case (.estimate, .quote): String(localized: "New quote total")
        }
    }

    /// Estimate for Rosa Kettering · 3 lines · the total sits beside it (EDIT-15).
    func summaryLine(_ term: DocumentTerm) -> String {
        let name = content.customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = kind.title(term)
        let count = content.lines.count
        let lines = count == 1 ? String(localized: "1 line") : String(localized: "\(count) lines")
        return name.isEmpty ? "\(title) · \(lines)" : String(localized: "\(title) for \(name) · \(lines)")
    }

    func longDate(_ date: Date) -> String {
        let style = Date.FormatStyle(locale: app.locale, calendar: app.calendar, timeZone: app.calendar.timeZone)
        return date.formatted(style.month(.abbreviated).day().year())
    }

    var endDateLabel: String {
        kind == .invoice ? String(localized: "Due") : String(localized: "Valid Until")
    }

    var endDateText: String {
        if let endDate { return longDate(endDate) }
        return noEndDateTitle
    }

    /// The one special choice in the calendar's footer.
    var noEndDateTitle: String {
        kind == .invoice ? String(localized: "Due on receipt") : String(localized: "No end date")
    }

    /// The same choice as a button in the calendar's footer.
    var noEndDateButton: String {
        kind == .invoice ? String(localized: "Due on Receipt") : String(localized: "No End Date")
    }

    private func daysTitle(_ days: Int?) -> String {
        days.map { String(localized: "\($0) days") } ?? noEndDateTitle
    }

    /// 30 days (your default), while the date still follows the terms.
    var defaultFooter: String { String(localized: "\(daysTitle(termsDays)) (your default)") }
    /// Reset to 30 days, once the user has picked something else.
    var resetTitle: String {
        defaultDays.map { String(localized: "Reset to \($0) Days") } ?? String(localized: "Reset to \(noEndDateButton)")
    }
}
