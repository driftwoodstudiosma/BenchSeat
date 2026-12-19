import Testing

@testable import OutLoudDomain

@Suite("New-line tint (EDIT-10)")
struct NewLineTintTests {
    @Test("No hold, then a fade of about a second")
    func withMotion() {
        #expect(NewLineTint.hold == 0)
        #expect((0.8...1.2).contains(NewLineTint.fade))
        #expect(NewLineTint.plainAfter(reduceMotion: false) == NewLineTint.fade)
    }

    @Test("With Reduce Motion the tint stays for the same second, then goes at once")
    func reduceMotion() {
        #expect(NewLineTint.plainAfter(reduceMotion: true) == NewLineTint.fade)
    }

    @Test("An unfinished line closing is unfinished, never new (VAL-04)")
    func unfinished() {
        #expect(NewLineTint.marker(unfinished: true) == .unfinished)
        #expect(NewLineTint.marker(unfinished: false) == .new)
    }
}
