import Foundation
import OutLoudDomain

/// Dates as the app writes them. Every one goes through `DayWords`, so they are Gregorian with
/// the user's month names whatever calendar the device is set to, as on the documents.
enum DateWords {
    /// Dec 18, or Jan 7, 2027 when the year is not this one.
    static func short(_ day: CalendarDay, today: Date, calendar: Calendar, locale: Locale) -> String {
        let sameYear = day.year == CalendarDay(today, calendar: calendar).year
        return DayWords.string(day, style: sameYear ? .monthAndDay : .full, locale: locale)
    }

    /// A moment, written as the day it falls on in the device's time zone.
    static func short(_ date: Date, today: Date, calendar: Calendar, locale: Locale) -> String {
        short(CalendarDay(date, calendar: calendar), today: today, calendar: calendar, locale: locale)
    }

    /// Dec 18, 2026: the year always shows on a finished document's own screen.
    static func full(_ day: CalendarDay, locale: Locale) -> String {
        DayWords.string(day, locale: locale)
    }

    static func full(_ date: Date, calendar: Calendar, locale: Locale) -> String {
        full(CalendarDay(date, calendar: calendar), locale: locale)
    }
}
