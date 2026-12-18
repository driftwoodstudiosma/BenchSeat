import Testing

@testable import OutLoudDomain

@Suite("Top bubble (LIST-13)")
struct TopBubbleTests {
    private func moved(_ offsets: [Double], end: Double = .infinity) -> TopBubble {
        var bubble = TopBubble()
        for offset in offsets { bubble.scrolled(to: offset, end: end) }
        return bubble
    }

    private func shown(_ bubble: TopBubble, voiceOver: Bool = false) -> Bool {
        bubble.isShown(listOnScreen: true, toastShows: false, keyboardUp: false, voiceOver: voiceOver)
    }

    @Test("Scrolling down never brings it")
    func down() {
        #expect(!shown(moved([0, 200, 600, 1200])))
    }

    @Test("Starting back up, about 16 points, past the header, brings it, wherever the list is")
    func up() {
        #expect(!shown(moved([0, 600, 590])))
        #expect(shown(moved([0, 600, 592, 584])))
        #expect(shown(moved([0, 300, 284], end: 2000)))
    }

    @Test("A small wobble down while going up does not count as scrolling down")
    func wobble() {
        #expect(shown(moved([0, 600, 590, 593, 580])))
    }

    @Test("The bounce back from the end of the list is not scrolling up")
    func bounce() {
        #expect(!shown(moved([0, 600, 900, 960, 930, 900], end: 900)))
        // From the end, the person's own move back up still counts.
        #expect(shown(moved([0, 600, 900, 960, 900, 880], end: 900)))
    }

    @Test("Up within the header's reach shows nothing")
    func nearTop() {
        #expect(!shown(moved([0, 120, 60])))
    }

    @Test("Scrolling down again sends it away")
    func downAgain() {
        #expect(!shown(moved([0, 600, 550, 560])))
    }

    @Test("Reaching the top sends it away and starts over")
    func top() {
        let bubble = moved([0, 600, 550, 0, 300])
        #expect(!shown(bubble))
        #expect(!bubble.isRevealed)
    }

    @Test("About 1.5 seconds of rest sends it away")
    func rest() {
        var bubble = moved([0, 600, 550])
        bubble.motionChanged(.resting)
        #expect(bubble.waitsToHide)
        bubble.restedLongEnough()
        #expect(!shown(bubble))
        #expect(!bubble.waitsToHide)
        #expect(TopBubble.idleSeconds == 1.5)
    }

    @Test("The wait starts when the list comes to rest, not while it coasts")
    func coasting() {
        var bubble = TopBubble()
        bubble.motionChanged(.touched)
        for offset in [0.0, 600, 590] { bubble.scrolled(to: offset) }
        bubble.motionChanged(.moving)
        bubble.scrolled(to: 560)
        #expect(shown(bubble))
        #expect(!bubble.waitsToHide)
        bubble.motionChanged(.resting)
        #expect(bubble.waitsToHide)
    }

    @Test("A finger on the list holds it, and a wait cut short counts for nothing")
    func fingerHolds() {
        var bubble = moved([0, 600, 550])
        bubble.motionChanged(.touched)
        #expect(!bubble.waitsToHide)
        bubble.restedLongEnough()
        #expect(shown(bubble))
        bubble.motionChanged(.resting)
        #expect(bubble.waitsToHide)
    }

    @Test("Scrolling up again restarts the wait; scrolling down hides it at once")
    func restart() {
        var bubble = moved([0, 600, 550])
        bubble.motionChanged(.resting)
        bubble.motionChanged(.touched)
        bubble.scrolled(to: 530)
        #expect(shown(bubble))
        #expect(!bubble.waitsToHide)
        bubble.motionChanged(.resting)
        #expect(bubble.waitsToHide)
        bubble.motionChanged(.touched)
        bubble.scrolled(to: 560)
        #expect(!shown(bubble))
        bubble.motionChanged(.resting)
        #expect(!bubble.waitsToHide)
    }

    @Test("No wait while nothing shows")
    func nothingToWaitFor() {
        var bubble = moved([0, 600, 1200])
        bubble.motionChanged(.resting)
        #expect(!bubble.waitsToHide)
    }

    @Test("A tap sends it away, and the scroll to the top does not bring it back")
    func tap() {
        var bubble = moved([0, 600, 550])
        bubble.tapped()
        for offset in stride(from: 540.0, through: 100, by: -40) { bubble.scrolled(to: offset) }
        #expect(!shown(bubble))
    }

    @Test("If the person takes the list down during that scroll, the rules start again")
    func tapThenDown() {
        var bubble = moved([0, 600, 550])
        bubble.tapped()
        for offset in [500.0, 520, 600, 550] { bubble.scrolled(to: offset) }
        #expect(shown(bubble))
    }

    @Test("A message, the keyboard or another screen hides it")
    func hiddenBy() {
        let bubble = moved([0, 600, 550])
        #expect(!bubble.isShown(listOnScreen: true, toastShows: true, keyboardUp: false, voiceOver: false))
        #expect(!bubble.isShown(listOnScreen: true, toastShows: false, keyboardUp: true, voiceOver: false))
        #expect(!bubble.isShown(listOnScreen: false, toastShows: false, keyboardUp: false, voiceOver: false))
    }

    @Test("With VoiceOver it shows whenever the header is folded, and never at the top")
    func voiceOver() {
        #expect(shown(moved([0, 600, 1200]), voiceOver: true))
        var rested = moved([0, 600])
        rested.restedLongEnough()
        #expect(shown(rested, voiceOver: true))
        #expect(!shown(moved([0, 50]), voiceOver: true))
        #expect(!moved([0, 600]).isShown(listOnScreen: true, toastShows: true, keyboardUp: false, voiceOver: true))
    }
}
