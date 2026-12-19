import Foundation

@testable import OutLoudDomain

func dec(_ string: String) -> Decimal { Decimal(string: string)! }

let usd = CurrencyCode.usd
let enUS = Locale(identifier: "en_US")

func calendar(_ zone: String = "America/Chicago") -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar
}

/// A moment on the given day, in the given calendar's time zone.
func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, in calendar: Calendar = calendar()) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

/// A calendar day.
func cday(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
    CalendarDay(year: year, month: month, day: day)!
}

func line(
    _ description: String = "Back stair repair", _ category: LineCategory = .labor, _ unit: LineUnit = .hours,
    qty: String? = "1", price: String? = "1", taxable: Bool = false
) -> LineValues {
    LineValues(
        description: description, category: category, unit: unit,
        quantity: qty.map(dec), price: price.map(dec), isTaxable: taxable)
}

/// The sample job (Styling Guidelines 9.1): Brindle Falls Woodworks for Rosa Kettering, $820.00.
let sampleJob: [LineValues] = [
    line("Remove and rebuild lower stair treads", .labor, .hours, qty: "6", price: "85"),
    line("Pressure-treated treads", .materials, .each, qty: "4", price: "62.50", taxable: true),
    line("Exterior screws and hardware", .materials, .flat, qty: nil, price: "60", taxable: true),
]
