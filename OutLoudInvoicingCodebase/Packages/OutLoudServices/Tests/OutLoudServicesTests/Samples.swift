import Foundation
import OutLoudDomain
import OutLoudPersistence
import UIKit

@testable import OutLoudServices

/// The sample job (Styling Guidelines 9.1) and the variations the layout tests need.
/// Every name, address and number is invented.
enum Samples {
    static let locale = Locale(identifier: "en_US")
    static let timeZone = TimeZone(identifier: "America/Chicago")!

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    static func cday(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
        CalendarDay(year: year, month: month, day: day)!
    }

    static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    static let company = CompanySnapshot(
        name: "Brindle Falls Woodworks", address: "65 Millrace Ln, Brindle Falls, IA 51734",
        phone: "(515) 555-0163", email: "hello@brindlefalls.example", website: "https://brindlefalls.example/",
        idLabel1: "Lic.", idNumber1: "104-2231", idLabel2: "Tax ID", idNumber2: "",
        paymentInstructions: "Zelle to (515) 555-0163, or checks payable to Brindle Falls Woodworks.")

    static let stairLines = [
        LineValues(
            description: "Remove and rebuild lower stair treads", category: .labor, unit: .hours, quantity: 6,
            price: 85),
        LineValues(
            description: "Pressure-treated treads", category: .materials, unit: .each, quantity: 4,
            price: Decimal(string: "62.50")),
        LineValues(description: "Exterior screws and hardware", category: .materials, unit: .flat, price: 60),
    ]

    static let tileLines = [
        LineValues(description: "Remove old tile", category: .labor, unit: .hours, quantity: 6, price: 85),
        LineValues(
            description: "Porcelain floor tile", category: .materials, unit: .squareFeet, quantity: 120,
            price: Decimal(string: "9.50"), isTaxable: true),
        LineValues(description: "Set floor and wall tile", category: .labor, unit: .days, quantity: 2, price: 520),
        LineValues(
            description: "Thinset, grout and backer board", category: .materials, unit: .flat, price: 260,
            isTaxable: true),
    ]

    /// A plain mark standing in for a logo, drawn here so no image file is needed.
    static func logo(wide: Bool) -> LogoImage {
        let size = CGSize(width: wide ? 300 : 100, height: 100)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.12, green: 0.42, blue: 0.28, alpha: 1).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 10, y: 10, width: 80, height: 80))
            if wide { context.fill(CGRect(x: 110, y: 40, width: 180, height: 20)) }
        }
        return LogoImage(data: image.pngData()!, isWide: wide)
    }

    static func invoice(
        lines: [LineValues] = stairLines, taxRate: Decimal? = nil, number: Int = 42, due: DueLine? = nil,
        notes: String = "Use the side gate. Treads are matched to the existing stringers.",
        customer: CustomerBlock = CustomerBlock(
            name: "Rosa Kettering", address: "803 Sorrel Ct\nBrindle Falls, IA 51734"),
        job: String = "Back stair repair", source: String? = "EST-0017", company: CompanySnapshot = company,
        logo: LogoImage? = logo(wide: false), paper: PaperSize = .letter
    ) -> LayoutInput {
        LayoutInput(
            kind: .invoice, number: DocumentNumber(prefix: "INV", value: number), issueDay: cday(2026, 12, 8),
            dueOrValid: due ?? .due(cday(2026, 12, 18)), company: company, logo: logo, customer: customer,
            jobName: job, sourceEstimate: source, lines: lines,
            totals: Totals.compute(lines, currency: .usd, taxRate: taxRate),
            taxLabel: taxRate == nil ? nil : "Sales tax",
            taxRate: taxRate, notes: notes, paper: paper, locale: locale)
    }

    static func estimate(
        term: DocumentTerm = .estimate, lines: [LineValues] = tileLines, taxRate: Decimal? = Decimal(string: "6.625"),
        provisional: Bool = false, logo: LogoImage? = logo(wide: false)
    ) -> LayoutInput {
        LayoutInput(
            kind: .estimate, term: term, number: DocumentNumber(prefix: term.defaultPrefix, value: 19),
            provisional: provisional, issueDay: cday(2026, 12, 8), dueOrValid: .validUntil(cday(2027, 1, 7)),
            company: company, logo: logo, customer: CustomerBlock(name: "José Ortega", address: "7 Birch Ln"),
            jobName: "Bathroom tile", lines: lines,
            totals: Totals.compute(lines, currency: .usd, taxRate: taxRate),
            taxLabel: taxRate == nil ? nil : "Sales tax",
            taxRate: taxRate, notes: "Price includes haul-away of old materials. 50% deposit to schedule.",
            locale: locale)
    }

    static func manyLines(_ count: Int) -> [LineValues] {
        (1...count).map { index in
            LineValues(
                description: "Cabinet run \(index): remove, level and reinstall",
                category: index % 3 == 0 ? .materials : .labor,
                unit: index % 3 == 0 ? .each : .hours, quantity: Decimal(index % 5 + 1), price: Decimal(40 + index))
        }
    }

    static func kitchen(_ count: Int) -> LayoutInput {
        invoice(
            lines: manyLines(count), number: 45, customer: CustomerBlock(name: "Dana Whitfield"),
            job: "Kitchen remodel", source: nil)
    }

    static func pages(_ input: LayoutInput, _ template: TemplateSpec = .classic) -> PageModel {
        DocumentLayoutEngine().layout(input, template: template)
    }
}

extension PageModel {
    var allTexts: [String] { pages.flatMap { $0.texts.map(\.text) } }

    func text(_ role: BlockRole) -> [String] { pages.flatMap { $0.texts(role).map(\.text) } }

    func blocks(_ role: BlockRole) -> [Block] { pages.flatMap { $0.blocks.filter { $0.role == role } } }

    func bitmap(page: Int, scale: CGFloat = 1) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: pageSize, format: format).image { context in
            UIColor.white.setFill()
            context.fill(paperRect)
            draw(page: page, in: context.cgContext)
        }
    }
}
