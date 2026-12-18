import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Duplicate for the same customer or a new one (NEW-07)")
struct DuplicateRulesTests {
    private let original = CopiedContent(
        customerName: "Rosa Kettering", customerPhone: "(515) 555-0142", customerEmail: "rosa@kettering.example",
        address: "803 Sorrel Ct, Brindle Falls", jobName: "Back stair repair", notes: "Thanks for the work.",
        lines: [
            LineValues(description: "Stair treads", category: .labor, unit: .hours, quantity: 6, price: 85),
            LineValues(
                description: "Oak treads", category: .materials, unit: .each, quantity: 3, price: 70, isTaxable: true),
            LineValues(description: "Haul away", category: .other, unit: .flat, quantity: nil, price: 100),
        ])

    @Test("For a new customer the name, phone, email and address are cleared")
    func newCustomer() {
        let copy = original.duplicated(for: .newCustomer)
        #expect(copy.customerName.isEmpty)
        #expect(copy.customerPhone.isEmpty)
        #expect(copy.customerEmail.isEmpty)
        #expect(copy.address.isEmpty)
    }

    @Test("For a new customer the job, notes and every line with its Taxable flag are kept")
    func newCustomerKeepsTheJob() {
        let copy = original.duplicated(for: .newCustomer)
        #expect(copy.jobName == "Back stair repair")
        #expect(copy.notes == "Thanks for the work.")
        #expect(copy.lines == original.lines)
        #expect(copy.lines.map(\.isTaxable) == [false, true, false])
    }

    @Test("For the same customer everything is kept")
    func sameCustomer() {
        #expect(original.duplicated(for: .sameCustomer) == original)
    }
}
