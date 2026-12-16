import Testing

@testable import OutLoudDomain

@Suite("New-line tint (EDIT-10)")
struct NewLineTintTests {
    @Test("Full for 2 seconds, then a 0.8 second fade")
    func withMotion() {
        #expect(NewLineTint.clearDelay(reduceMotion: false) == 2.0)
        #expect(NewLineTint.plainAfter(reduceMotion: false) == 2.8)
    }

    @Test("With Reduce Motion the tint goes at 2.8 seconds, with no fade")
    func reduceMotion() {
        #expect(NewLineTint.clearDelay(reduceMotion: true) == 2.8)
        #expect(NewLineTint.plainAfter(reduceMotion: true) == 2.8)
    }
}
