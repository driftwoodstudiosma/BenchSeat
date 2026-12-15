import Testing

@testable import OutLoudDomain

@Suite("Version draft banner")
struct VersionDraftTests {
    @Test(
        "LIFE-05: the banner names the original's status only when it was answered or paid",
        arguments: [
            (DocumentState.paid, OriginalUntilFinalized.staysPaid),
            (.accepted, .staysAccepted),
            (.declined, .staysDeclined),
            (.unpaid, .staysAsItIs),
            (.open, .staysAsItIs),
        ])
    func banner(state: DocumentState, expected: OriginalUntilFinalized) {
        #expect(OriginalUntilFinalized(originalState: state) == expected)
    }
}
