import Testing

@testable import OutLoudDomain

@Suite("Who sent it (SEND-10, EDIT-06)")
struct SenderIdentityTests {
    private func identified(
        name: String = "", logo: Bool = false, address: String = "", phone: String = "", email: String = ""
    ) -> Bool {
        SenderIdentity.isIdentified(name: name, hasLogo: logo, address: address, phone: phone, email: email)
    }

    @Test("Any one of name, logo, address, phone or email identifies the sender")
    func eachAlone() {
        #expect(identified(name: "Brindle Falls Woodworks"))
        #expect(identified(logo: true))
        #expect(identified(address: "65 Millrace Ln, Brindle Falls"))
        #expect(identified(phone: "(515) 555-0163"))
        #expect(identified(email: "hello@brindlefalls.example"))
    }

    @Test("Nothing, or only spaces, does not")
    func nothing() {
        #expect(!identified())
        #expect(!identified(name: "  ", address: "\n", phone: " ", email: "\t"))
    }
}
