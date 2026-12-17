import Foundation
import OutLoudDomain
import OutLoudPersistence

/// The PDF the app hands to Share and Print, so a printed copy and a sent copy never differ
/// (SEND-04, SEND-07). Reads the document only; nothing about it changes (SEND-06).
public enum ShownPDF {
    /// The stored bytes, with PAID or VOID over them when that is the invoice's state now
    /// (PDF-06, PDF-11). An earlier version goes out exactly as finalized (LIFE-09). nil for a
    /// draft or a document whose PDF is missing.
    public static func finished(_ document: Document) -> Data? {
        guard document.state.isFinalized, let stored = document.pdfData else { return nil }
        switch document.state {
        case .paid: return StatusStamper().stamped(stored, with: .paid)
        case .void: return StatusStamper().stamped(stored, with: .void)
        default: return stored
        }
    }

}
