import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Dates and status (DATE-01 to DATE-04, LIFE-03, LIST-05)")
struct DateTests {
    let cal = calendar()

    func status(_ input: StatusInput, on today: Date) -> DisplayStatus {
        StatusCalculator.status(for: input, today: today, calendar: cal)
    }

    @Test("15 days from March 1 is March 16; due on receipt has no date")
    func dueDate() {
        let due = EndDateResolver.dueDate(issueDate: day(2027, 3, 1), terms: .days(15), calendar: cal)
        #expect(due == cal.startOfDay(for: day(2027, 3, 16)))
        #expect(EndDateResolver.dueDate(issueDate: day(2027, 3, 1), terms: .dueOnReceipt, calendar: cal) == nil)
    }

    @Test("A draft's date follows today until finalize: March 1 gives the 16th, March 5 the 20th")
    func followsToday() {
        let onMarch5 = EndDateResolver.dueDate(issueDate: day(2027, 3, 5), terms: .days(15), calendar: cal)
        #expect(onMarch5 == cal.startOfDay(for: day(2027, 3, 20)))
    }

    @Test("30 days from December 8 is January 7, across the year end; none has no date")
    func validUntil() {
        let until = EndDateResolver.validUntil(issueDate: day(2026, 12, 8), period: .days(30), calendar: cal)
        #expect(until == cal.startOfDay(for: day(2027, 1, 7)))
        #expect(EndDateResolver.validUntil(issueDate: day(2026, 12, 8), period: .none, calendar: cal) == nil)
    }

    @Test("Adding days lands on the calendar day across a daylight-saving change")
    func daylightSaving() {
        // Clocks go forward on March 14, 2027 in Chicago.
        let due = EndDateResolver.dueDate(issueDate: day(2027, 3, 10, hour: 23), terms: .days(7), calendar: cal)
        #expect(due == cal.startOfDay(for: day(2027, 3, 17)))
    }

    @Test("The defaults are 15 days and 30 days")
    func defaults() {
        #expect(PaymentTerms.initial == .days(15))
        #expect(ValidityPeriod.initial == .days(30))
    }

    @Test("Due March 16: Unpaid all of the 16th, Overdue from the 17th")
    func overdueBoundary() {
        let invoice = StatusInput(state: .unpaid, issueDate: day(2027, 3, 1), endDate: day(2027, 3, 16, hour: 0))
        #expect(status(invoice, on: day(2027, 3, 16, hour: 23)) == .unpaid(daysSinceIssue: 15))
        #expect(status(invoice, on: day(2027, 3, 17, hour: 0)) == .overdue(daysPastDue: 1))
        #expect(status(invoice, on: day(2027, 3, 28)) == .overdue(daysPastDue: 12))
    }

    @Test("Due on receipt is overdue the day after the issue date")
    func dueOnReceipt() {
        let invoice = StatusInput(state: .unpaid, issueDate: day(2027, 3, 1), endDate: nil)
        #expect(status(invoice, on: day(2027, 3, 1, hour: 23)) == .unpaid(daysSinceIssue: 0))
        #expect(status(invoice, on: day(2027, 3, 2)) == .overdue(daysPastDue: 1))
    }

    @Test("Marked unpaid on December 12 with a December 5 due date: Overdue, 7 days")
    func markedUnpaid() {
        let invoice = StatusInput(state: .unpaid, issueDate: day(2026, 11, 20), endDate: day(2026, 12, 5))
        #expect(status(invoice, on: day(2026, 12, 12)) == .overdue(daysPastDue: 7))
    }

    @Test("Valid until March 31: Open on the 31st, Expired on April 1")
    func expiry() {
        let estimate = StatusInput(state: .open, issueDate: day(2027, 3, 1), endDate: day(2027, 3, 31))
        #expect(status(estimate, on: day(2027, 3, 31, hour: 23)) == .open)
        #expect(status(estimate, on: day(2027, 4, 1, hour: 0)) == .expired)
    }

    @Test("An estimate with no end date never expires")
    func noEndDate() {
        let estimate = StatusInput(state: .open, issueDate: day(2027, 3, 1), endDate: nil)
        #expect(status(estimate, on: day(2030, 1, 1)) == .open)
    }

    @Test("Accepted and declined estimates keep their status past valid-until")
    func settledEstimatesNeverExpire() {
        let accepted = StatusInput(
            state: .accepted, issueDate: day(2027, 3, 1), endDate: day(2027, 3, 31), acceptedAt: day(2027, 3, 9))
        let declined = StatusInput(
            state: .declined, issueDate: day(2027, 3, 1), endDate: day(2027, 3, 31), declinedAt: day(2027, 3, 9))
        #expect(status(accepted, on: day(2027, 6, 1)) == .accepted(day(2027, 3, 9)))
        #expect(status(declined, on: day(2027, 6, 1)) == .declined(day(2027, 3, 9)))
    }

    @Test("Paid, void, replaced, deleted and draft ignore the dates")
    func storedStates() {
        let past = day(2020, 1, 1)
        let paid = StatusInput(state: .paid, issueDate: past, endDate: past, paidAt: day(2026, 12, 1))
        #expect(status(paid, on: day(2027, 1, 1)) == .paid(day(2026, 12, 1)))
        for (state, expected) in [
            (DocumentState.void, DisplayStatus.void), (.replaced, .replaced), (.deleted, .deleted), (.draft, .draft),
        ] {
            #expect(status(StatusInput(state: state, issueDate: past, endDate: past), on: day(2027, 1, 1)) == expected)
        }
    }

    @Test("The same moment is Unpaid in one time zone and Overdue in another")
    func timeZones() {
        let chicago = calendar("America/Chicago")
        let auckland = calendar("Pacific/Auckland")
        let dueInChicago = day(2027, 3, 16, hour: 0, in: chicago)
        let invoice = StatusInput(state: .unpaid, issueDate: day(2027, 3, 1, in: chicago), endDate: dueInChicago)
        // 11 pm on March 16 in Chicago is already March 17 in Auckland.
        let moment = day(2027, 3, 16, hour: 23, in: chicago)
        #expect(StatusCalculator.status(for: invoice, today: moment, calendar: chicago) == .unpaid(daysSinceIssue: 15))
        #expect(StatusCalculator.status(for: invoice, today: moment, calendar: auckland) == .overdue(daysPastDue: 1))
    }
}
