import Foundation
import Testing

@testable import OutLoudDomain

@Suite("Recent addresses before typing (EDIT-05)")
struct RecentAddressesTests {
    private func day(_ day: Int) -> Date { Date(timeIntervalSince1970: Double(day) * 86_400) }

    @Test("This customer's last address comes first, then the others by recent use")
    func customerFirst() {
        let uses = [
            AddressUse(address: "88 Elder Row, Brindle Falls", customerName: "Pat Lindqvist", usedAt: day(30)),
            AddressUse(address: "12 Quarry Rd, Brindle Falls", customerName: "Dana Whitfield", usedAt: day(20)),
            AddressUse(address: "803 Sorrel Ct, Brindle Falls", customerName: "Rosa Kettering", usedAt: day(10)),
        ]
        let ranked = RecentAddresses.ranked(uses, customer: "  rosa kettering ")
        #expect(
            ranked.map(\.address) == [
                "803 Sorrel Ct, Brindle Falls", "88 Elder Row, Brindle Falls", "12 Quarry Rd, Brindle Falls",
            ])
        #expect(ranked.map(\.isThisCustomers) == [true, false, false])
    }

    @Test("Only this customer's most recent address is marked as theirs")
    func onlyTheLatest() {
        let uses = [
            AddressUse(address: "803 Sorrel Ct", customerName: "Rosa Kettering", usedAt: day(9)),
            AddressUse(address: "41 Wren St", customerName: "Rosa Kettering", usedAt: day(8)),
        ]
        let ranked = RecentAddresses.ranked(uses, customer: "Rosa Kettering")
        #expect(ranked.map(\.isThisCustomers) == [true, false])
    }

    @Test("A name that only contains the customer's is someone else")
    func exactMatch() {
        let uses = [AddressUse(address: "803 Sorrel Ct", customerName: "Rosa Kettering Jr", usedAt: day(9))]
        #expect(RecentAddresses.ranked(uses, customer: "Rosa Kettering").map(\.isThisCustomers) == [false])
    }

    @Test("No repeats, whatever the case or the line breaks")
    func noRepeats() {
        let uses = [
            AddressUse(address: "803 Sorrel Ct\nBrindle Falls", customerName: "Rosa Kettering", usedAt: day(9)),
            AddressUse(address: "803 sorrel ct, Brindle Falls", customerName: "Pat Lindqvist", usedAt: day(8)),
            AddressUse(address: "88 Elder Row", customerName: "Pat Lindqvist", usedAt: day(7)),
        ]
        #expect(
            RecentAddresses.ranked(uses, customer: "").map(\.address) == [
                "803 Sorrel Ct\nBrindle Falls", "88 Elder Row",
            ])
    }

    @Test("At most three")
    func capped() {
        let uses = (1...5).map { AddressUse(address: "\($0) Elder Row", customerName: "", usedAt: day($0)) }
        #expect(RecentAddresses.ranked(uses, customer: "Rosa Kettering").count == 3)
    }

    @Test("Nothing with no history, and empty addresses never count")
    func empty() {
        #expect(RecentAddresses.ranked([], customer: "Rosa Kettering").isEmpty)
        let blank = [AddressUse(address: "  ", customerName: "Rosa Kettering", usedAt: day(1))]
        #expect(RecentAddresses.ranked(blank, customer: "Rosa Kettering").isEmpty)
    }

    @Test("The street on the first line, the town on the second")
    func parts() {
        #expect(AddressParts("803 Sorrel Ct, Brindle Falls, IA 51734").street == "803 Sorrel Ct")
        #expect(AddressParts("803 Sorrel Ct, Brindle Falls, IA 51734").town == "Brindle Falls, IA 51734")
        #expect(AddressParts("803 Sorrel Ct\nBrindle Falls, IA 51734").town == "Brindle Falls, IA 51734")
        #expect(AddressParts("803 Sorrel Ct").town.isEmpty)
    }
}
