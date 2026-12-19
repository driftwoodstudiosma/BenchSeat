import Foundation

/// A day on the Gregorian calendar, with no time and no time zone. A document's own dates are
/// these (DATE-01 to DATE-04): an invoice due January 2 is due January 2 wherever the device is
/// taken, as its PDF says. A moment is turned into a day only where a calendar is named.
public struct CalendarDay: Hashable, Comparable, Codable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    /// The Gregorian calendar in UTC: day arithmetic never meets a daylight-saving change in it.
    public static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    /// nil when there is no such day (February 30).
    public init?(year: Int, month: Int, day: Int) {
        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: Self.utc) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    /// The day this moment falls on in the calendar's time zone. A calendar that is not
    /// Gregorian is read by its zone only, so the stored day is always a Gregorian one.
    public init(_ date: Date, calendar: Calendar) {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let parts = gregorian.dateComponents([.year, .month, .day], from: date)
        year = parts.year ?? 1
        month = parts.month ?? 1
        day = parts.day ?? 1
    }

    /// The stored form: 20261218. It sorts in date order.
    public var rawValue: Int { year * 10_000 + month * 100 + day }

    public init?(rawValue: Int) {
        self.init(year: rawValue / 10_000, month: rawValue / 100 % 100, day: rawValue % 100)
    }

    public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool { lhs.rawValue < rhs.rawValue }

    public func adding(days: Int) -> CalendarDay {
        let moved = Self.utc.date(byAdding: .day, value: days, to: utcNoon) ?? utcNoon
        return CalendarDay(moved, calendar: Self.utc)
    }

    /// Whole days from this day to another; negative when the other is earlier.
    public func days(to other: CalendarDay) -> Int {
        Self.utc.dateComponents([.day], from: utcNoon, to: other.utcNoon).day ?? 0
    }

    /// The start of this day in the calendar's time zone, for a date picker or a sort beside moments.
    public func date(in calendar: Calendar) -> Date {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        return gregorian.date(from: DateComponents(year: year, month: month, day: day)) ?? utcNoon
    }

    private var utcNoon: Date {
        Self.utc.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(Int.self)
        guard let value = CalendarDay(rawValue: raw) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Not a day"))
        }
        self = value
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// How a day is written, on documents and in the app (D4). Always the Gregorian calendar, with
/// the user's locale for month names and order: a device set to another calendar still writes
/// Dec 18, 2026, the date its customers read. The one place that decides it.
public enum DayWords {
    public enum Style: Sendable {
        /// Dec 18, 2026
        case full
        /// Dec 18
        case monthAndDay
        /// December 18, 2026, for VoiceOver
        case long
    }

    public static func string(_ day: CalendarDay, style: Style = .full, locale: Locale) -> String {
        var format = Date.FormatStyle(
            locale: locale, calendar: CalendarDay.utc, timeZone: CalendarDay.utc.timeZone)
        switch style {
        case .full: format = format.month(.abbreviated).day().year()
        case .monthAndDay: format = format.month(.abbreviated).day()
        case .long: format = format.month(.wide).day().year()
        }
        return day.date(in: CalendarDay.utc).formatted(format)
    }

    /// The Gregorian calendar in the device's zone, for date pickers.
    public static func pickerCalendar(zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }
}
