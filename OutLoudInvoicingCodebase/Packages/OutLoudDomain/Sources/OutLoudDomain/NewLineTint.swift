import Foundation

/// How long a line just added stays tinted once the sheet has finished closing (EDIT-10):
/// full for `hold`, then a `fade`. With Reduce Motion there is no fade, so the tint stays the
/// whole time and goes at once.
public enum NewLineTint {
    public static let hold: Double = 2.0
    public static let fade: Double = 0.8

    /// When the tinted set is cleared. With motion the fade runs after the clear, as an animation.
    public static func clearDelay(reduceMotion: Bool) -> Double {
        reduceMotion ? hold + fade : hold
    }

    /// When the line looks plain again.
    public static func plainAfter(reduceMotion: Bool) -> Double { hold + fade }
}
