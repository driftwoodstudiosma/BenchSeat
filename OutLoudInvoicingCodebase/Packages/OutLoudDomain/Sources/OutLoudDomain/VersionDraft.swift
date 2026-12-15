import Foundation

/// What the banner on a version draft says the original does until the draft is finalized
/// (LIFE-05). A paid invoice and an answered estimate keep their status word; anything else
/// stays as it is.
public enum OriginalUntilFinalized: Equatable, Sendable {
    case staysPaid
    case staysAccepted
    case staysDeclined
    case staysAsItIs

    public init(originalState: DocumentState) {
        self =
            switch originalState {
            case .paid: .staysPaid
            case .accepted: .staysAccepted
            case .declined: .staysDeclined
            default: .staysAsItIs
            }
    }
}
