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

    /// Print Draft (SEND-14): the draft as Preview draws it, but with Draft where the number
    /// goes and DRAFT over every page. Made on demand and never stored, so no number is used.
    public static func draft(
        _ document: Document, profile: CompanyProfile, now: Date, calendar: Calendar, locale: Locale
    ) -> Data? {
        guard document.state == .draft else { return nil }
        var source = RenderSource(
            document: document, profile: profile, provisional: false, now: now, calendar: calendar, locale: locale)
        // A version draft already carries its number; the printed page still reads Draft.
        source.input.number = nil
        return StatusStamper().stamped(DocumentRenderer().pdf(source), with: .draft)
    }
}
