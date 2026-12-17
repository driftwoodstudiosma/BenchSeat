import Testing

@testable import OutLoudDomain

@Suite("Company header (PROF-02, PDF-03, TD-08)")
struct CompanyHeaderTests {
    @Test("Address lines, then contact, then IDs; empty items and groups dropped")
    func order() {
        let items = CompanyHeader.items(
            address: "  65 Millrace Ln\n\nBrindle Falls  ", phone: "555-0142", email: " ",
            website: "https://brindlefalls.example/",
            ids: [("Lic.", "WD-2231"), ("Tax ID", "  ")])
        #expect(items == [["65 Millrace Ln, Brindle Falls"], ["555-0142", "brindlefalls.example"], ["Lic. WD-2231"]])
    }

    @Test("An empty profile has no header text")
    func empty() {
        #expect(
            CompanyHeader.items(address: "", phone: "", email: "", website: "https://", ids: [("Lic.", "")]).isEmpty)
    }
}
