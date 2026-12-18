import Testing

@testable import OutLoudDomain

@Suite("Line row look (EDIT-07, VAL-04)")
struct LineRowLookTests {
    @Test("A plain line has the gray hairline on paper")
    func plain() {
        let look = LineRowLook(problem: false, open: false, noted: false)
        #expect(look.edge == .hairline)
        #expect(look.fill == .paper)
    }

    @Test("A line with an ochre note has the ochre outline and fill")
    func noted() {
        let look = LineRowLook(problem: false, open: false, noted: true)
        #expect(look.edge == .noted)
        #expect(look.fill == .noted)
    }

    @Test("Open wins over the ochre note")
    func openWins() {
        let look = LineRowLook(problem: false, open: true, noted: true)
        #expect(look.edge == .open)
        #expect(look.fill == .paper)
    }

    @Test("Too large wins over everything", arguments: [false, true], [false, true])
    func problemWins(open: Bool, noted: Bool) {
        let look = LineRowLook(problem: true, open: open, noted: noted)
        #expect(look.edge == .problem)
        #expect(look.fill == .problem)
    }
}
