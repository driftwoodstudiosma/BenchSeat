import Foundation

/// Dates as status lines and messages write them.
enum DateWords {
    /// Dec 18, or Jan 7, 2027 when the year is not this one.
    static func short(_ date: Date, today: Date, calendar: Calendar, locale: Locale) -> String {
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: today)
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        return date.formatted(sameYear ? style.month(.abbreviated).day() : style.month(.abbreviated).day().year())
    }

    /// Dec 18, 2026: the year always shows on a finished document's own screen.
    static func full(_ date: Date, calendar: Calendar, locale: Locale) -> String {
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        return date.formatted(style.month(.abbreviated).day().year())
    }
}
