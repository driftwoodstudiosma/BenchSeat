import Foundation
import OutLoudDomain

/// Wording for Settings (Requirements section 14, golden screens 35 to 39b).
extension DocumentTerm {
    /// "an estimate", "a quote".
    var withArticle: String {
        switch self {
        case .estimate: String(localized: "an estimate")
        case .quote: String(localized: "a quote")
        }
    }

    var validForTitle: String {
        switch self {
        case .estimate: String(localized: "Estimates Valid For")
        case .quote: String(localized: "Quotes Valid For")
        }
    }

    var nextLabel: String {
        switch self {
        case .estimate: String(localized: "Next Estimate")
        case .quote: String(localized: "Next Quote")
        }
    }

    /// The choice on screen 35h and the value on the Settings row.
    var choiceTitle: String { pluralTitle }

    var sectionTitle: String { pluralTitle }
}

extension PaymentTerms {
    static let choices: [PaymentTerms] = [.dueOnReceipt, .days(7), .days(15), .days(30)]

    var label: String {
        switch self {
        case .dueOnReceipt: String(localized: "Due on receipt")
        case .days(let days): SettingsWords.days(days)
        }
    }
}

extension ValidityPeriod {
    static let choices: [ValidityPeriod] = [.days(15), .days(30), .days(60)]

    var label: String {
        switch self {
        case .none: String(localized: "No end date")
        case .days(let days): SettingsWords.days(days)
        }
    }
}

extension PaperSize {
    var label: String {
        switch self {
        case .letter: String(localized: "US Letter")
        case .a4: String(localized: "A4")
        }
    }

    /// The short form on the Settings row.
    var shortLabel: String {
        switch self {
        case .letter: String(localized: "Letter")
        case .a4: String(localized: "A4")
        }
    }

    var dimensions: String {
        switch self {
        case .letter: String(localized: "8.5 × 11 in")
        case .a4: String(localized: "210 × 297 mm")
        }
    }
}

enum SettingsWords {
    /// What the full page from Company is (PROF-07). The Template screens do not say (PDF-01).
    static func companyPreviewNote(_ preview: CompanyPreview) -> String {
        if preview.isSample { return String(localized: "A sample invoice, drawn with the details on Company.") }
        let input = preview.source.input
        switch (input.kind, input.term) {
        case (.invoice, _):
            return String(
                localized:
                    "Your latest invoice, drawn with the details on Company. Finished documents keep their original look."
            )
        case (.estimate, .estimate):
            return String(
                localized:
                    "Your latest estimate, drawn with the details on Company. Finished documents keep their original look."
            )
        case (.estimate, .quote):
            return String(
                localized:
                    "Your latest quote, drawn with the details on Company. Finished documents keep their original look."
            )
        }
    }

    static func days(_ days: Int) -> String {
        days == 1 ? String(localized: "1 day") : String(localized: "\(days) days")
    }

    static func percent(_ rate: Decimal, locale: Locale) -> String {
        rate.formatted(.number.precision(.fractionLength(0...3)).locale(locale)) + "%"
    }

    static func templateName(_ id: String) -> String {
        switch id {
        case "compact": String(localized: "Compact")
        case "statement": String(localized: "Statement")
        default: String(localized: "Classic")
        }
    }

    static func templateDetail(_ id: String, term: DocumentTerm) -> String {
        switch id {
        case "compact": String(localized: "Each line with its detail underneath. Fits more on a page.")
        case "statement": String(localized: "Amount due and the due date at the top, next to the customer.")
        default: String(localized: "Qty, Rate and Amount columns. The familiar layout.")
        }
    }

    /// US dollar, New Zealand dollar: the system's name with its last word in lower case.
    static func currencyName(_ code: String, locale: Locale) -> String {
        let name = locale.localizedString(forCurrencyCode: code) ?? code
        guard let space = name.lastIndex(of: " ") else { return name }
        return name[...space] + name[name.index(after: space)...].lowercased(with: locale)
    }

    /// $, R$, £: the symbol as amounts show it.
    static func currencySymbol(_ code: String, locale: Locale) -> String {
        let sample = Decimal(0).formatted(.currency(code: code).presentation(.narrow).locale(locale))
        let symbol = sample.filter { !$0.isNumber && !$0.isWhitespace && $0 != "." && $0 != "," }
        return symbol.isEmpty ? code : symbol
    }

    /// 2.0 for 2.0.0, as people say it.
    static func shortVersion(_ version: String) -> String {
        let parts = version.split(separator: ".")
        return parts.count == 3 && parts[2] == "0" ? parts[0...1].joined(separator: ".") : version
    }
}

/// Where Help and support and Privacy open (SET-04). The support address is a placeholder
/// that goes nowhere until the owner sets it (Steps still to do, round 7); the privacy
/// policy's is the owner's, and the same one goes in App Store Connect.
enum SupportPage {
    static let url = URL(string: "https://support.outloudinvoicing.example")
    static let privacyPolicy = URL(string: "https://www.driftwood-studios.com/outloud-invoicing/privacy/")
}
