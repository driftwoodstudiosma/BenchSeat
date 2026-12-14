import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Finalize confirmation and file names")
struct FinalizePromptTests {
    private let calendar = OutLoudDomainTests.calendar()

    private func input(
        customer: String = "Rosa Kettering", remind: Bool = true, businessMissing: Bool = false,
        picked: Date? = nil, issue: Date = day(2026, 12, 8), replacing: DocumentState? = nil,
        total: Decimal = 820
    ) -> FinalizePrompt.Input {
        FinalizePrompt.Input(
            customerName: customer, remindMissingCustomer: remind, businessIsMissing: businessMissing,
            endDatePickedByUser: picked != nil, endDate: picked ?? day(2027, 1, 7),
            defaultEndDate: day(2027, 1, 7), issueDate: issue, replacing: replacing, total: total)
    }

    @Test("SEND-02: a complete draft gets the plain question")
    func plain() {
        let prompt = FinalizePrompt(input(), calendar: calendar)
        #expect(prompt.notes.isEmpty)
        #expect(prompt.actions == [.finalize])
        #expect(prompt.replacing == nil)
    }

    @Test("SEND-10: no customer adds the note and the don't-mention choice")
    func missingCustomer() {
        let prompt = FinalizePrompt(input(customer: "  "), calendar: calendar)
        #expect(prompt.notes == [.missingCustomer])
        #expect(prompt.actions == [.finalize, .finalizeAndStopReminding])
    }

    @Test("SEND-10: with the reminder off, no customer says nothing")
    func reminderOff() {
        let prompt = FinalizePrompt(input(customer: "", remind: false), calendar: calendar)
        #expect(prompt.notes.isEmpty)
        #expect(prompt.actions == [.finalize])
    }

    @Test("SEND-10: a picked date before the issue date offers the default or the picked date")
    func pastDate() {
        let picked = day(2026, 12, 1)
        let prompt = FinalizePrompt(input(picked: picked), calendar: calendar)
        #expect(prompt.notes == [.pastEndDate(picked: picked, fallback: day(2027, 1, 7))])
        #expect(prompt.actions == [.useDefaultDateAndFinalize, .keepDateAndFinalize])
    }

    @Test("SEND-10: a picked date on the issue date is not past")
    func dateOnIssueDay() {
        let prompt = FinalizePrompt(input(picked: day(2026, 12, 8)), calendar: calendar)
        #expect(prompt.notes.isEmpty)
    }

    @Test("SEND-10: customer and date notes together leave only the date buttons")
    func customerAndDate() {
        let picked = day(2026, 12, 1)
        let prompt = FinalizePrompt(input(customer: "", picked: picked), calendar: calendar)
        #expect(prompt.notes.count == 2)
        #expect(prompt.actions == [.useDefaultDateAndFinalize, .keepDateAndFinalize])
    }

    @Test("SEND-10: no business name offers Add business name and no don't-mention choice")
    func missingBusiness() {
        let alone = FinalizePrompt(input(businessMissing: true), calendar: calendar)
        #expect(alone.notes == [.missingBusiness])
        #expect(alone.actions == [.finalize, .addBusinessName])

        let withCustomer = FinalizePrompt(input(customer: "", businessMissing: true), calendar: calendar)
        #expect(withCustomer.notes == [.missingCustomer, .missingBusiness])
        #expect(withCustomer.actions == [.finalize, .addBusinessName])
    }

    @Test("SEND-10: a zero total is noted and still finalizes")
    func zeroTotal() {
        let prompt = FinalizePrompt(input(total: 0), calendar: calendar)
        #expect(prompt.notes == [.zeroTotal])
        #expect(prompt.actions == [.finalize])
    }

    @Test("LIFE-05: a new version carries the state it replaces")
    func newVersion() {
        #expect(FinalizePrompt(input(replacing: .paid), calendar: calendar).replacing == .paid)
    }

    @Test("SEND-05: file names")
    func fileNames() {
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "Rosa Kettering") == "INV-0042 Rosa Kettering.pdf")
        #expect(
            FileNamer.pdfName(number: "INV-0042 v2", customer: "O'Brien & Sons") == "INV-0042 v2 OBrien and Sons.pdf")
        #expect(FileNamer.pdfName(number: "EST-0019", customer: "José Muñoz") == "EST-0019 José Muñoz.pdf")
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "  ") == "INV-0042.pdf")
        #expect(FileNamer.pdfName(number: "INV-0042", customer: "A/B: \"C\"  D") == "INV-0042 AB C D.pdf")
        #expect(FileNamer.pdfName(number: "INV-0001", customer: String(repeating: "x", count: 200)).count == 84)
    }
}
