import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Finalize confirmation and file names")
struct FinalizePromptTests {

    private func input(
        customer: String = "Rosa Kettering", remind: Bool = true, senderMissing: Bool = false,
        picked: CalendarDay? = nil, issue: CalendarDay = cday(2026, 12, 8), replacing: DocumentState? = nil,
        total: Decimal = 820, unfinished: Int = 0
    ) -> FinalizePrompt.Input {
        FinalizePrompt.Input(
            customerName: customer, remindMissingCustomer: remind, senderIsMissing: senderMissing,
            endDatePickedByUser: picked != nil, endDay: picked ?? cday(2027, 1, 7),
            defaultEndDay: cday(2027, 1, 7), issueDay: issue, replacing: replacing, total: total,
            unfinishedLineCount: unfinished)
    }

    @Test(
        "SEND-10: unfinished lines are asked about first, with every name and date case",
        arguments: [
            (1, MissingNames.none, false), (2, .customer, false), (1, .business, true), (3, .both, true),
            (0, .customer, true),
        ])
    func unfinishedFirst(count: Int, missing: MissingNames, datePassed: Bool) {
        let customer = missing == .customer || missing == .both ? "" : "Rosa Kettering"
        let business = missing == .business || missing == .both
        let prompt = FinalizePrompt(
            input(
                customer: customer, senderMissing: business, picked: datePassed ? cday(2026, 12, 1) : nil,
                unfinished: count), )
        #expect(prompt.unfinishedLineCount == count)
        #expect(prompt.unfinishedActions == (count > 0 ? [.finalize, .fixUnfinishedLines] : []))
        #expect(prompt.missing == missing && prompt.asksAboutNames == (missing != .none))
        #expect(prompt.asksAboutDate == datePassed)
    }

    @Test("SEND-10: after the unfinished-lines question there is no zero-total note")
    func noZeroNoteAfterUnfinished() {
        #expect(FinalizePrompt(input(total: 0, unfinished: 1)).notes.isEmpty)
        #expect(FinalizePrompt(input(total: 0)).notes == [.zeroTotal])
    }

    @Test("SEND-02: a complete draft gets the plain question")
    func plain() {
        let prompt = FinalizePrompt(input())
        #expect(prompt.notes.isEmpty)
        #expect(prompt.actions == [.finalize])
        #expect(prompt.replacing == nil)
    }

    @Test(
        "SEND-10: which names are missing",
        arguments: [
            ("Rosa Kettering", false, true, MissingNames.none),
            ("", false, true, .customer),
            ("  ", false, true, .customer),
            ("Rosa Kettering", true, true, .business),
            ("", true, true, .both),
            // Remind If No Customer off: the customer is never asked about (SET-03).
            ("", false, false, .none),
            ("", true, false, .business),
        ])
    func missingNames(customer: String, senderMissing: Bool, remind: Bool, expected: MissingNames) {
        #expect(
            MissingNames(customerName: customer, senderIsMissing: senderMissing, remindMissingCustomer: remind)
                == expected)
    }

    @Test("SEND-10: a missing name asks one question and adds no note; only the customer one can stop asking")
    func missingNameButtons() {
        let customer = FinalizePrompt(input(customer: ""))
        #expect(customer.missing == .customer)
        #expect(customer.nameActions == [.finalize, .addCustomer, .finalizeAndStopAsking])
        #expect(customer.notes.isEmpty)
        #expect(customer.actions == [.finalize])

        let business = FinalizePrompt(input(senderMissing: true))
        #expect(business.nameActions == [.finalize, .addBusinessDetails])
        #expect(!business.nameActions.contains(.finalizeAndStopAsking))

        let both = FinalizePrompt(input(customer: "", senderMissing: true))
        #expect(both.missing == .both)
        #expect(both.nameActions == [.finalize, .addBusinessAndCustomer])
        #expect(!both.nameActions.contains(.finalizeAndStopAsking))
    }

    @Test("SEND-10: with nothing missing there is no missing-name question")
    func nothingMissing() {
        let prompt = FinalizePrompt(input())
        #expect(prompt.missing == .none)
        #expect(prompt.nameActions.isEmpty)
    }

    @Test("SEND-10: with the reminder off, no customer says nothing")
    func reminderOff() {
        let prompt = FinalizePrompt(input(customer: "", remind: false))
        #expect(prompt.missing == .none)
        #expect(prompt.notes.isEmpty)
        #expect(prompt.actions == [.finalize])
    }

    @Test("SEND-10: a picked date before the issue date offers the default or the picked date")
    func pastDate() {
        let picked = cday(2026, 12, 1)
        let prompt = FinalizePrompt(input(picked: picked))
        #expect(prompt.notes == [.pastEndDate(picked: picked, fallback: cday(2027, 1, 7))])
        #expect(prompt.actions == [.useDefaultDateAndFinalize, .keepDateAndFinalize])
    }

    @Test("SEND-10: a picked date on the issue date is not past")
    func dateOnIssueDay() {
        let prompt = FinalizePrompt(input(picked: cday(2026, 12, 8)))
        #expect(prompt.notes.isEmpty)
    }

    @Test("SEND-10: a missing name and a passed date ask the name first, then the date")
    func nameThenDate() {
        let picked = cday(2026, 12, 1)
        let prompt = FinalizePrompt(input(customer: "", picked: picked))
        #expect(prompt.nameActions == [.finalize, .addCustomer, .finalizeAndStopAsking])
        #expect(prompt.asksAboutDate)
        #expect(prompt.actions == [.useDefaultDateAndFinalize, .keepDateAndFinalize])
        #expect(!FinalizePrompt(input(customer: "")).asksAboutDate)
    }

    @Test("SEND-10: a zero total is noted and still finalizes")
    func zeroTotal() {
        let prompt = FinalizePrompt(input(total: 0))
        #expect(prompt.notes == [.zeroTotal])
        #expect(prompt.actions == [.finalize])
    }

    @Test("LIFE-05: a new version carries the state it replaces")
    func newVersion() {
        #expect(FinalizePrompt(input(replacing: .paid)).replacing == .paid)
    }

    @Test("SEND-05: file names")
    func fileNames() {
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "Rosa Kettering") == "INV-0042 Rosa Kettering.pdf")
        #expect(
            FileNamer.pdfName(number: "INV-0042 v2", customer: "O'Brien & Sons") == "INV-0042 v2 OBrien and Sons.pdf")
        #expect(FileNamer.pdfName(number: "EST-0019", customer: "José Muñoz") == "EST-0019 José Muñoz.pdf")
        // The longest number the rules allow keeps all of itself and the customer (NUM-03, NUM-04).
        #expect(
            FileNamer.pdfName(
                number: DocumentNumber(prefix: "ABCDEF", value: 9_999_999, version: 12).display,
                customer: "Rosa Kettering") == "ABCDEF-9999999 v12 Rosa Kettering.pdf")
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "  ") == "INV-0042.pdf")
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "A/B: \"C\"  D") == "INV-0042 AB C D.pdf")
        #expect(FileNamer.pdfName(number: "INV-0001", customer: String(repeating: "x", count: 200)).count == 84)
    }

    @Test("SEND-07: a print job is named like the shared file, without .pdf")
    func printJobNames() {
        #expect(FileNamer.printJobName(number: "INV-0042", customer: "Rosa Kettering") == "INV-0042 Rosa Kettering")
        #expect(FileNamer.printJobName(number: "INV-0042", customer: "") == "INV-0042")
        #expect(
            FileNamer.printJobName(number: "INV-0042 v2", customer: "Rosa Kettering") == "INV-0042 v2 Rosa Kettering")
        #expect(FileNamer.printJobName(number: "QUO-0018", customer: "Dana Whitfield") == "QUO-0018 Dana Whitfield")
        // A printed draft has no number yet.
        #expect(FileNamer.printJobName(number: nil, customer: "José Ortega") == "José Ortega")
    }

    @Test("D2: a device date before the newest finalized document adds a note, and the buttons do not change")
    func deviceDateBehind() {
        var behind = input(issue: cday(2025, 12, 1))
        behind.newestFinalized = .init(number: "INV-0042", issueDay: cday(2026, 12, 18))
        let prompt = FinalizePrompt(behind)
        #expect(
            prompt.notes == [
                .deviceDateBefore(today: cday(2025, 12, 1), number: "INV-0042", issued: cday(2026, 12, 18))
            ])
        #expect(prompt.actions == [.finalize])

        var sameDay = input()
        sameDay.newestFinalized = .init(number: "INV-0042", issueDay: cday(2026, 12, 8))
        #expect(FinalizePrompt(sameDay).notes.isEmpty)
        var ahead = input(issue: cday(2030, 1, 1))
        ahead.newestFinalized = .init(number: "INV-0042", issueDay: cday(2026, 12, 18))
        #expect(FinalizePrompt(ahead).notes.isEmpty)
    }
}
