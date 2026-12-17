import OutLoudDomain
import Testing

/// Every number here is zeros or invented, never one that could be real.
@Suite("Social Security number shape (PROF-02)")
struct SocialSecurityNumberTests {
    @Test(
        "Nine digits as 3-2-4, or run together",
        arguments: [
            "000-00-0000", "000 00 0000", "000000000", "  000-00-0000 ",
        ])
    func matches(text: String) {
        #expect(SocialSecurityNumber.hasItsShape(text))
    }

    @Test(
        "Other numbers",
        arguments: [
            "", "12-3456789", "104-2231", "00000000", "0000000000", "00-0000000", "0000-00-000", "000-000000",
            "000--00-0000", "AAA-00-0000", "00000000A", "Lic. 000-00-0000",
        ])
    func doesNotMatch(text: String) {
        #expect(!SocialSecurityNumber.hasItsShape(text))
    }
}
