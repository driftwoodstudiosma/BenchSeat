import Foundation

/// When the Documents list offers its Top bubble (LIST-13). It is fed the list's offset, in
/// points scrolled from the top, as the list moves; the rest of the screen's state comes in at
/// the moment of asking, so the rules can be tested without a list.
public struct TopBubble: Equatable, Sendable {
    /// Past this the Owed to you header has folded into the bar.
    public static let foldedOffset = 96.0
    /// Upward movement that brings the bubble: enough to tell a person starting back up from a
    /// finger that wavers on the way down (owner, December 16: "when you begin to scroll back up").
    public static let revealDistance = 16.0
    /// Downward movement that sends it away; anything less is a wobble of the finger.
    public static let hideDistance = 8.0
    /// How long the list rests, after coasting ends, before the bubble goes: the rhythm of the
    /// iOS scroll indicator. Tuned between 1 and 2 on a real iPhone (owner, December 18).
    public static let idleSeconds = 1.5

    /// What the list is doing, as far as the wait is concerned.
    public enum Motion: Sendable {
        /// Nothing touches it and it has stopped coasting.
        case resting
        /// A finger is on it, moving or not.
        case touched
        /// Coasting, or scrolling on its own.
        case moving
    }

    public private(set) var isRevealed = false
    public private(set) var isFolded = false
    public private(set) var motion = Motion.resting
    private var lastOffset: Double?
    private var upward = 0.0
    private var downward = 0.0
    /// After a tap the list itself moves up; that must not bring the bubble back on the way.
    private var waitsForTop = false

    public init() {}

    /// `end` is the offset of the list's last screenful. Past it the list is bouncing back from
    /// its end on its own, which is not someone scrolling up, so that movement does not count.
    public mutating func scrolled(to offset: Double, end: Double = .infinity) {
        defer { lastOffset = offset }
        isFolded = offset > Self.foldedOffset
        guard isFolded else {
            isRevealed = false
            waitsForTop = false
            upward = 0
            downward = 0
            return
        }
        guard let lastOffset, offset < end else { return }
        let delta = offset - min(lastOffset, end)
        if delta < 0 {
            upward -= delta
            downward = 0
        } else if delta > 0 {
            downward += delta
        }
        if downward >= Self.hideDistance {
            isRevealed = false
            waitsForTop = false
            upward = 0
        } else if upward >= Self.revealDistance, !waitsForTop {
            isRevealed = true
        }
    }

    /// The wait that sends the bubble away runs only while the list rests with the bubble up, so a
    /// flick's coasting never counts and a finger on the list holds the bubble. Each new rest is a
    /// fresh wait.
    public var waitsToHide: Bool { motion == .resting && isRevealed }

    public mutating func motionChanged(_ motion: Motion) {
        self.motion = motion
    }

    /// The list has rested for `idleSeconds`. A rest that was interrupted counts for nothing.
    public mutating func restedLongEnough() {
        guard waitsToHide else { return }
        isRevealed = false
        upward = 0
    }

    public mutating func tapped() {
        isRevealed = false
        waitsForTop = true
        upward = 0
    }

    /// The message always wins the bottom spot, and nothing shows over a keyboard or another screen.
    /// Direction means little to VoiceOver, so with it running the bubble stays while folded.
    public func isShown(listOnScreen: Bool, toastShows: Bool, keyboardUp: Bool, voiceOver: Bool) -> Bool {
        guard listOnScreen, !toastShows, !keyboardUp, isFolded else { return false }
        return voiceOver || isRevealed
    }
}
