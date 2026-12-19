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
    /// A rate with no quantity yet: $85.00 per hr, $62.50 each (EDIT-07).
    func perUnit(_ price: String) -> String {
        switch self {
        case .hours: String(localized: "\(price) per hr")
        case .days: String(localized: "\(price) per day")
        case .each: String(localized: "\(price) each")
        case .feet: String(localized: "\(price) per ft")
        case .squareFeet: String(localized: "\(price) per sq ft")
        case .flat: price
        }
    }

    /// What an unfinished line still needs, said on the page (VAL-04).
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
    /// Needs a description, Needs hours, Needs a price, or any of them joined: the quiet ochre note
    /// on an unfinished line, before and after Preview (VAL-04). nil when the line has no gap.
    func unfinishedNote(_ values: LineValues) -> String? {
        // The same gaps that keep the line sheet's status at typing (LINE-02).
        let missing = values.missingFields(currency: currency)
        let description = missing.contains(.description)
        let quantity = missing.contains(.quantity)
        let price = missing.contains(.price)
        let hours = values.unit.quantityNeeded
        switch (description, quantity, price) {
        case (true, true, true): return String(localized: "Needs a description, \(hours) and a price")
        case (true, true, false): return String(localized: "Needs a description and \(hours)")
        case (true, false, true): return String(localized: "Needs a description and a price")
        case (true, false, false): return String(localized: "Needs a description")
        case (false, true, true): return String(localized: "Needs \(hours) and a price")
        case (false, true, false): return String(localized: "Needs \(hours)")
        case (false, false, true): return String(localized: "Needs a price")
        case (false, false, false): return nil
        }
    }
}

/// The line sheet's status under its label (LINE-02, LINE-05), in the document's own word.
enum LineStatusWords {
    static func typing(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): String(localized: "Updates the invoice as you type")
        case (_, .quote): String(localized: "Updates the quote as you type")
        default: String(localized: "Updates the estimate as you type")
        }
    }

    static func onDocument(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        switch (kind, term) {
        case (.invoice, _): String(localized: "On the invoice")
        case (_, .quote): String(localized: "On the quote")
        default: String(localized: "On the estimate")
        }
    }
}

extension ValidationIssue {
    /// The short reason shown on the line and under its field (VAL-02).
    func message(for unit: LineUnit) -> String {
        switch self {
        case .missingDescription: String(localized: "Enter a description")
        case .missingPrice: String(localized: "Enter a price. Use 0 if free.")
        case .invalidPrice: String(localized: "Prices can't be negative. Discounts aren't supported yet.")
        case .quantityNotPositive: unit.quantityProblem
        case .amountTooLarge: String(localized: "This amount is too large")
        }
    }
}

extension Decimal {
    /// A quick amount on the keypad bar: +¼, +½, +1 (LINE-03).
    var quickAmountTitle: String {
        if self == Decimal(string: "0.25") { return "+¼" }
        if self == Decimal(string: "0.5") { return "+½" }
        return "+\(self)"
    }

    /// Read with the unit, since +½ is half an hour on Hours and half a day on Days; Each, Ft and
    /// Sq Ft are counted things, so theirs name the amount alone (LINE-03).
    func quickAmountSpoken(_ unit: LineUnit) -> String {
        if self == Decimal(string: "0.25") { return String(localized: "Add a quarter hour") }
        let half = self == Decimal(string: "0.5")
        switch unit {
        case .hours: return half ? String(localized: "Add half an hour") : String(localized: "Add one hour")
        case .days: return half ? String(localized: "Add half a day") : String(localized: "Add one day")
        case .each, .feet, .squareFeet, .flat:
            return half ? String(localized: "Add a half") : String(localized: "Add one")
        }
    }

    var quickAmountIdentifier: String {
        if self == Decimal(string: "0.25") { return "quick-quarter" }
        if self == Decimal(string: "0.5") { return "quick-half" }
        return "quick-one"
    }
}

extension EditorModel {
    /// Labor · 6 hr × $85.00, or Materials · Flat rate (EDIT-07). An unfinished line keeps what it
    /// has: Labor · 2 hr, Labor · $85.00 per hr, or Labor alone (PDF-04).
    func detailLine(_ values: LineValues, laborWord: LaborWord) -> String {
        let category = values.category.title(laborWord)
        let unit = values.unit
        switch values.detailParts {
        case .flat: return "\(category) · \(unit.shortLabel)"
        case .quantityAndRate(let quantity, let price):
            return
                "\(category) · \(QuantityFormatter.string(quantity, locale: locale)) \(unit.shortLabel) × \(rate(price))"
        case .quantityOnly(let quantity):
            return "\(category) · \(QuantityFormatter.string(quantity, locale: locale)) \(unit.shortLabel)"
        case .rateOnly(let price): return "\(category) · \(unit.perUnit(rate(price)))"
        case .categoryOnly: return category
        }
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

    func longDate(_ day: CalendarDay) -> String {
        DateWords.full(day, locale: app.locale)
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

extension EditorModel {
    /// EST-0019 was $820.00 with Sales tax (6%). This invoice uses 7%. With the button that
    /// takes the estimate's tax: the same three forms a version draft has, in reverse.
    func sourceTaxWords(_ offer: SourceTaxOffer) -> (note: String, action: String) {
        let estimate = offer.estimate
        let total = estimate.total.amount.formatted(.currency(code: estimate.total.currency.identifier).locale(locale))
        let was: String =
            estimate.taxRate.map {
                String(localized: "\(estimate.number) was \(total) with \(estimate.taxLabel ?? "") (\(percent($0))).")
            } ?? String(localized: "\(estimate.number) was \(total) with no tax.")
        let sameLabel = (estimate.taxLabel ?? "") == (offer.currentLabel ?? "")
        let now: String =
            offer.currentRate.map {
                estimate.taxRate != nil && sameLabel
                    ? String(localized: "This invoice uses \(percent($0)).")
                    : String(localized: "This invoice uses \(offer.currentLabel ?? "") (\(percent($0))).")
            } ?? String(localized: "This invoice has no tax.")
        let action: String =
            switch offer.action {
            case .useRate(let rate):
                sameLabel
                    ? String(localized: "Use \(percent(rate))")
                    : String(localized: "Use \(estimate.taxLabel ?? "") (\(percent(rate)))")
            case .removeTax: String(localized: "Remove Tax")
            case .addTax(let label, let rate): String(localized: "Add \(label) (\(percent(rate)))")
            }
        return ("\(was) \(now)", action)
    }

    /// EST-0019 has a newer version, v2. The lines are the user's to change, so there is no button.
    var newerSourceNote: String? {
        guard let version = newerSourceVersion, let source = sourceEstimate else { return nil }
        return String(localized: "\(source) has a newer version, v\(version).")
    }

    /// This draft is in MXN: a draft keeps the currency it was started with (MONEY-03).
    func currencyNote(settings: CurrencyCode?) -> String? {
        guard let settings, settings != currency else { return nil }
        return String(localized: "This draft is in \(currency.identifier).")
    }
}
