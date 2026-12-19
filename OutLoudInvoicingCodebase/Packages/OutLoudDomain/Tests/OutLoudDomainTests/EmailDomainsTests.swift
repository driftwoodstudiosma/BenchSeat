import Testing

@testable import OutLoudDomain

@Suite("Email domain buttons (EDIT-16)")
struct EmailDomainsTests {
    @Test("With no history the four defaults, in order")
    func defaults() {
        #expect(EmailDomains.choices(recent: []) == ["gmail.com", "icloud.com", "yahoo.com", "outlook.com"])
    }

    @Test("Two recent domains come first, then the defaults fill the rest")
    func recentFirst() {
        #expect(
            EmailDomains.choices(recent: ["brindlefalls.example", "kettering.example"])
                == ["brindlefalls.example", "kettering.example", "gmail.com", "icloud.com"])
    }

    @Test("A domain is offered once, whatever its case, even when it is also a default")
    func noRepeats() {
        #expect(
            EmailDomains.choices(recent: ["Kettering.example", "kettering.example", "GMAIL.com"])
                == ["kettering.example", "gmail.com", "icloud.com", "yahoo.com"])
    }

    @Test("Never more than four")
    func capped() {
        let recent = ["a.example", "b.example", "c.example", "d.example", "e.example"]
        #expect(EmailDomains.choices(recent: recent) == ["a.example", "b.example", "c.example", "d.example"])
    }

    @Test("Something that isn't a domain is skipped")
    func skipsJunk() {
        #expect(EmailDomains.choices(recent: ["", "local", "two words.example"]).first == "gmail.com")
    }

    @Test("The domain of a typed address, lowercased; none from a doubtful one")
    func domainOfAnAddress() {
        #expect(EmailDomains.domain(of: " Rosa@Kettering.Example ") == "kettering.example")
        #expect(EmailDomains.domain(of: "rosa.kettering.example") == nil)
        #expect(EmailDomains.domain(of: "") == nil)
    }

    @Test("The bar shows until an @ is typed")
    func showsUntilAt() {
        #expect(EmailDomains.showsChoices(for: ""))
        #expect(EmailDomains.showsChoices(for: "rosa.k"))
        #expect(!EmailDomains.showsChoices(for: "rosa.k@"))
    }

    @Test("A tap adds the domain after the name, dropping spaces at the end")
    func completing() {
        #expect(EmailDomains.completing("rosa.k", with: "gmail.com") == "rosa.k@gmail.com")
        #expect(EmailDomains.completing("rosa.k ", with: "gmail.com") == "rosa.k@gmail.com")
    }
}
