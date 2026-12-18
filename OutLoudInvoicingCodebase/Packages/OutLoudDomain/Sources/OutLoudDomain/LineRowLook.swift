import Foundation

/// How a line's rounded row on the editor page is drawn (EDIT-07, VAL-02, VAL-04, VOICE-62).
/// The tint of a just-added line or one from Describe the Job is an overlay on `fill`, so it
/// draws over the ochre fill and needs no case of its own.
public struct LineRowLook: Equatable, Sendable {
    public enum Edge: Equatable, Sendable {
        /// The 1 pt gray hairline.
        case hairline
        /// 1.5 pt action blue: the line is open in the line sheet.
        case open
        /// 1.5 pt ochre: the line has an ochre note.
        case noted
        /// 1.5 pt red: the line is too large to preview.
        case problem
    }

    public enum Fill: Equatable, Sendable {
        case paper
        case noted
        case problem
    }

    public let edge: Edge
    public let fill: Fill

    /// `noted` is the one input for ochre, whichever note it is: Needs a price (VAL-04) or
    /// Check this number (VOICE-49). Too large wins over everything; an open line is blue,
    /// as a new row still open has no note.
    public init(problem: Bool, open: Bool, noted: Bool) {
        if problem {
            edge = .problem
            fill = .problem
        } else if open {
            edge = .open
            fill = .paper
        } else if noted {
            edge = .noted
            fill = .noted
        } else {
            edge = .hairline
            fill = .paper
        }
    }
}
