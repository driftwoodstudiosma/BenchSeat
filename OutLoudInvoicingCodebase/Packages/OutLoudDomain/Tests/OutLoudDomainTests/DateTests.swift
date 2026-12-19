import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Dates and status (DATE-01 to DATE-04, LIFE-03, LIST-05)")
struct DateTests {
    func status(_ input: StatusInput, on today: CalendarDay) -> DisplayStatus {
        StatusCalculator.status(for: input, today: today)
    }

    @Test("15 days from March 1 is March 16; due on receipt has no date")
    func dueDate() {
        #expect(EndDateResolver.dueDay(issueDay: cday(2027, 3, 1), terms: .days(15)) == cday(2027, 3, 16))
        #expect(EndDateResolver.dueDay(issueDay: cday(2027, 3, 1), terms: .dueOnReceipt) == nil)
    }

    @Test("A draft's date follows today until finalize: March 1 gives the 16th, March 5 the 20th")
    func followsToday() {
        #expect(EndDateResolver.dueDay(issueDay: cday(2027, 3, 5), terms: .days(15)) == cday(2027, 3, 20))
    }

    @Test("30 days from December 8 is January 7, across the year end; none has no date")
    func validUntil() {
        #expect(EndDateResolver.validUntil(issueDay: cday(2026, 12, 8), period: .days(30)) == cday(2027, 1, 7))
        #expect(EndDateResolver.validUntil(issueDay: cday(2026, 12, 8), period: .none) == nil)
    }

    @Test("Adding days lands on the calendar day across a daylight-saving change")
    func daylightSaving() {
        // Clocks go forward on March 14, 2027 in Chicago; a day has no clock to move.
        let issued = CalendarDay(day(2027, 3, 10, hour: 23), calendar: calendar())
        #expect(EndDateResolver.dueDay(issueDay: issued, terms: .days(7)) == cday(2027, 3, 17))
    }

    @Test("The defaults are 15 days and 30 days")
    func defaults() {
        #expect(PaymentTerms.initial == .days(15))
        #expect(ValidityPeriod.initial == .days(30))
    }

    @Test("Due March 16: Unpaid all of the 16th, Overdue from the 17th")
    func overdueBoundary() {
        let invoice = StatusInput(state: .unpaid, issueDay: cday(2027, 3, 1), endDay: cday(2027, 3, 16))
        #expect(status(invoice, on: cday(2027, 3, 16)) == .unpaid(daysSinceIssue: 15))
        #expect(status(invoice, on: cday(2027, 3, 17)) == .overdue(daysPastDue: 1))
        #expect(status(invoice, on: cday(2027, 3, 28)) == .overdue(daysPastDue: 12))
    }

    @Test("Due on receipt is overdue the day after the issue date")
    func dueOnReceipt() {
        let invoice = StatusInput(state: .unpaid, issueDay: cday(2027, 3, 1), endDay: nil)
        #expect(status(invoice, on: cday(2027, 3, 1)) == .unpaid(daysSinceIssue: 0))
        #expect(status(invoice, on: cday(2027, 3, 2)) == .overdue(daysPastDue: 1))
    }

    @Test("Marked unpaid on December 12 with a December 5 due date: Overdue, 7 days")
    func markedUnpaid() {
        let invoice = StatusInput(state: .unpaid, issueDay: cday(2026, 11, 20), endDay: cday(2026, 12, 5))
        #expect(status(invoice, on: cday(2026, 12, 12)) == .overdue(daysPastDue: 7))
    }

    @Test("Valid until March 31: Open on the 31st, Expired on April 1")
    func expiry() {
        let estimate = StatusInput(state: .open, issueDay: cday(2027, 3, 1), endDay: cday(2027, 3, 31))
        #expect(status(estimate, on: cday(2027, 3, 31)) == .open)
        #expect(status(estimate, on: cday(2027, 4, 1)) == .expired)
    }

    @Test("An estimate with no end date never expires")
    func noEndDate() {
        let estimate = StatusInput(state: .open, issueDay: cday(2027, 3, 1), endDay: nil)
        #expect(status(estimate, on: cday(2030, 1, 1)) == .open)
    }

    @Test("Accepted and declined estimates keep their status past valid-until")
    func settledEstimatesNeverExpire() {
        let accepted = StatusInput(
            state: .accepted, issueDay: cday(2027, 3, 1), endDay: cday(2027, 3, 31), acceptedDay: cday(2027, 3, 9))
        let declined = StatusInput(
            state: .declined, issueDay: cday(2027, 3, 1), endDay: cday(2027, 3, 31), declinedDay: cday(2027, 3, 9))
        #expect(status(accepted, on: cday(2027, 6, 1)) == .accepted(cday(2027, 3, 9)))
        #expect(status(declined, on: cday(2027, 6, 1)) == .declined(cday(2027, 3, 9)))
    }

    @Test("Paid, void, replaced, deleted and draft ignore the dates")
    func storedStates() {
        let past = cday(2020, 1, 1)
        let paid = StatusInput(state: .paid, issueDay: past, endDay: past, paidDay: cday(2026, 12, 1))
        #expect(status(paid, on: cday(2027, 1, 1)) == .paid(cday(2026, 12, 1)))
        for (state, expected) in [
            (DocumentState.void, DisplayStatus.void), (.replaced, .replaced), (.deleted, .deleted), (.draft, .draft),
        ] {
            #expect(status(StatusInput(state: state, issueDay: past, endDay: past), on: cday(2027, 1, 1)) == expected)
        }
    }

    @Test(
        "D1: due January 2 from New York stays January 2 in Los Angeles and London, and is Overdue on January 3 there")
    func theDueDayDoesNotMoveWithTheZone() {
        let newYork = calendar("America/New_York")
        let issued = CalendarDay(day(2026, 12, 18, hour: 9, in: newYork), calendar: newYork)
        let due = EndDateResolver.dueDay(issueDay: issued, terms: .days(15))
        #expect(due == cday(2027, 1, 2))
        let invoice = StatusInput(state: .unpaid, issueDay: issued, endDay: due)
        for zone in ["America/Los_Angeles", "Europe/London", "Pacific/Auckland"] {
            let local = calendar(zone)
            let lateOnTheSecond = CalendarDay(day(2027, 1, 2, hour: 23, in: local), calendar: local)
            let earlyOnTheThird = CalendarDay(day(2027, 1, 3, hour: 0, in: local), calendar: local)
            #expect(status(invoice, on: lateOnTheSecond) == .unpaid(daysSinceIssue: 15), "\(zone)")
            #expect(status(invoice, on: earlyOnTheThird) == .overdue(daysPastDue: 1), "\(zone)")
        }
    }

    @Test("Today is the device's day: the same moment is one day in Chicago and the next in Auckland")
    func todayFollowsTheZone() {
        let chicago = calendar("America/Chicago")
        let moment = day(2027, 3, 16, hour: 23, in: chicago)
        #expect(CalendarDay(moment, calendar: chicago) == cday(2027, 3, 16))
        #expect(CalendarDay(moment, calendar: calendar("Pacific/Auckland")) == cday(2027, 3, 17))
    }
}

@Suite("Calendar days (D1, D4)")
struct CalendarDayTests {
    @Test("Days order by date, and the stored number sorts the same way")
    func ordering() {
        let days = [cday(2027, 1, 2), cday(2026, 12, 31), cday(2026, 2, 28), cday(2026, 12, 1)]
        #expect(days.sorted() == days.sorted { $0.rawValue < $1.rawValue })
        #expect(days.sorted().first == cday(2026, 2, 28) && days.max() == cday(2027, 1, 2))
        #expect(cday(2026, 12, 18).rawValue == 20_261_218)
    }

    @Test("Adding and counting days cross months, years and leap days")
    func arithmetic() {
        #expect(cday(2026, 12, 18).adding(days: 15) == cday(2027, 1, 2))
        #expect(cday(2028, 2, 28).adding(days: 1) == cday(2028, 2, 29))
        #expect(cday(2027, 2, 28).adding(days: 1) == cday(2027, 3, 1))
        #expect(cday(2027, 3, 1).adding(days: -1) == cday(2027, 2, 28))
        #expect(cday(2026, 12, 18).days(to: cday(2027, 1, 2)) == 15)
        #expect(cday(2027, 1, 2).days(to: cday(2026, 12, 18)) == -15)
        #expect(cday(2027, 3, 10).adding(days: 7) == cday(2027, 3, 17))
    }

    @Test("A day converts to and from a moment only in a named calendar, and from its stored number")
    func conversion() {
        let chicago = calendar()
        let start = cday(2026, 12, 18).date(in: chicago)
        #expect(start == chicago.startOfDay(for: day(2026, 12, 18)))
        #expect(CalendarDay(start, calendar: chicago) == cday(2026, 12, 18))
        #expect(CalendarDay(rawValue: 20_261_218) == cday(2026, 12, 18))
        #expect(CalendarDay(rawValue: 20_260_230) == nil)
        #expect(CalendarDay(year: 2027, month: 2, day: 29) == nil)
    }

    @Test("A day is stored as its number")
    func coding() throws {
        let data = try JSONEncoder().encode([cday(2026, 12, 18)])
        #expect(String(decoding: data, as: UTF8.self) == "[20261218]")
        #expect(try JSONDecoder().decode([CalendarDay].self, from: data) == [cday(2026, 12, 18)])
    }

    @Test("A moment read in a Buddhist or Japanese calendar is still stored as a Gregorian day")
    func otherCalendars() {
        var buddhist = Calendar(identifier: .buddhist)
        buddhist.timeZone = TimeZone(identifier: "Asia/Bangkok")!
        #expect(CalendarDay(day(2026, 12, 18, in: calendar("Asia/Bangkok")), calendar: buddhist) == cday(2026, 12, 18))
    }

    @Test("D4: dates are written in the Gregorian calendar with the locale's month names and order")
    func words() {
        let day = cday(2026, 12, 18)
        #expect(DayWords.string(day, locale: enUS) == "Dec 18, 2026")
        #expect(DayWords.string(day, style: .monthAndDay, locale: enUS) == "Dec 18")
        #expect(DayWords.string(day, locale: Locale(identifier: "en_GB")) == "18 Dec 2026")
        #expect(DayWords.string(day, locale: Locale(identifier: "es_MX")).contains("2026"))
        let buddhist = DayWords.string(day, locale: Locale(identifier: "th_TH@calendar=buddhist"))
        #expect(buddhist.contains("2026") && !buddhist.contains("2569"))
        let japanese = DayWords.string(day, locale: Locale(identifier: "en_US@calendar=japanese"))
        #expect(japanese == "Dec 18, 2026")
    }
}
