import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Questions before an action (LIFE-05, NEW-06)")
struct ActionQuestionTests {
    private let inv41 = DocumentNumber(prefix: "INV", value: 41)
    private let est18 = DocumentNumber(prefix: "EST", value: 18)

    @Test(
        "Replace with New Version names what the original keeps, for each state that allows it",
        arguments: [
            (DocumentKind.invoice, DocumentState.paid, NewVersionQuestion.Original.paid),
            (.invoice, .unpaid, .sent),
            (.estimate, .accepted, .accepted),
            (.estimate, .declined, .declined),
            (.estimate, .open, .sent),
        ])
    func newVersionOriginal(kind: DocumentKind, state: DocumentState, original: NewVersionQuestion.Original) throws {
        let number = kind == .invoice ? inv41 : est18
        let question = try #require(
            NewVersionQuestion(kind: kind, state: state, number: number, customerName: "Rosa Kettering"))
        #expect(question.original == original)
        #expect(question.number == number.display)
        #expect(question.nextVersion == "v2")
        #expect(question.customer == "Rosa Kettering")
    }

    @Test("No question for a state that cannot have a new version", arguments: [DocumentState.draft, .void, .replaced])
    func newVersionNotAllowed(state: DocumentState) {
        #expect(NewVersionQuestion(kind: .invoice, state: state, number: inv41, customerName: "Rosa Kettering") == nil)
    }

    @Test("A blank customer reads as your customer; a version of a version names the next label")
    func newVersionCustomerAndLabel() throws {
        let second = DocumentNumber(prefix: "INV", value: 41, version: 2)
        let question = try #require(
            NewVersionQuestion(kind: .invoice, state: .paid, number: second, customerName: "  "))
        #expect(question.customer == nil)
        #expect(question.number == "INV-0041 v2")
        #expect(question.nextVersion == "v3")
    }

    @Test("Quote numbers carry their own prefix")
    func newVersionQuote() throws {
        let quote = DocumentNumber(prefix: "QUO", value: 18)
        let question = try #require(
            NewVersionQuestion(kind: .estimate, state: .accepted, number: quote, customerName: "Rosa Kettering"))
        #expect(question.number == "QUO-0018")
        #expect(question.original == .accepted)
    }

    private let total = Money(amount: dec("820"), currency: usd)
    private let today = day(2026, 12, 12)

    private func again(
        _ state: DocumentState, due: Date? = day(2026, 12, 18), paidAt: Date? = nil, total: Money? = nil,
        customer: String = "Rosa Kettering"
    ) -> InvoiceAgainQuestion {
        InvoiceAgainQuestion(
            invoiceState: state, issueDate: day(2026, 12, 3), dueDate: due, paidAt: paidAt, total: total ?? self.total,
            customerName: customer, today: today, calendar: calendar())
    }

    @Test("Start Another Invoice names the invoice's status and stored amount")
    func invoiceAgain() {
        #expect(again(.unpaid).invoice == .unpaid(total))
        #expect(again(.unpaid, due: day(2026, 12, 5)).invoice == .overdue(total))
        #expect(again(.paid, paidAt: day(2026, 12, 1)).invoice == .paid(on: day(2026, 12, 1), total))
        #expect(again(.draft, due: nil).invoice == .draft)
        #expect(again(.unpaid).customer == "Rosa Kettering")
        #expect(again(.unpaid, customer: "").customer == nil)
    }

    @Test("The amount stays in the invoice's own currency (MONEY-03)")
    func invoiceAgainCurrency() {
        let pesos = Money(amount: dec("12500"), currency: CurrencyCode(identifier: "MXN"))
        #expect(again(.unpaid, total: pesos).invoice == .unpaid(pesos))
    }
}
