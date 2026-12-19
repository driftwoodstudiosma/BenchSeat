import Foundation

/// How a line looks once the sheet lets go of it (EDIT-10, VAL-04). A complete new line fades
/// from the open line's blue as the sheet starts to close, with no hold: held, the blue read as
/// still selected. An unfinished line gets no blue at all, so it never turns from new to warning.
public enum NewLineTint {
    public static let hold: Double = 0
    /// Tuned on a device between 0.8 and 1.2.
    public static let fade: Double = 1.0

    /// When the line looks plain again. With Reduce Motion the tint stays this long, then goes
    /// at once.
    public static func plainAfter(reduceMotion: Bool) -> Double { hold + fade }

    public enum Marker: Equatable, Sendable {
        /// The blue, fading.
        case new
        /// The ochre outline, fill and note, at once.
        case unfinished
    }

    public static func marker(unfinished: Bool) -> Marker { unfinished ? .unfinished : .new }
}
