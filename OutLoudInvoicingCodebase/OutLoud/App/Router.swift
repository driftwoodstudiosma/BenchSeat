import Foundation
import OutLoudDomain

/// What the detail column shows.
enum DetailRoute: Hashable {
    case document(UUID)
    /// A document that is not in the store yet (NEW-03). It already has the id it will be
    /// stored under, so the editor stays in place when the first save creates it.
    case newDocument(DocumentKind, UUID)

    var documentID: UUID {
        switch self {
        case .document(let id), .newDocument(_, let id): id
        }
    }
}

/// A screen pushed over the selected document.
enum DetailStep: Hashable {
    case preview(UUID)
    case previousVersions(UUID)
}

/// A screen inside Settings (Requirements section 14).
enum SettingsRoute: Hashable {
    /// Settings itself; the screens inside it follow on the same path.
    case root
    case profile, companyPreview, template
    case templatePreview(String)
    case estimateOrQuote, laborOrTime, invoicesDue, estimatesValidFor
    case customDays(DocumentKind)
    case currency, paperSize, recentlyDeleted, numbering, tax, acknowledgements
}

enum SheetRoute: Hashable, Identifiable {
    case newDocument
    /// The sample job as an estimate or an invoice, from an empty state (SAMPLE-01).
    case sample(DocumentKind)
    /// The company profile over a document (EDIT-06, SEND-10).
    case companyProfile
    /// New, already on Choose an estimate: where Undo returns after an invoice from a draft (NEW-04).
    case chooseEstimate
    /// The numbering sheet for one document type (NUM-07).
    case numbering(DocumentKind)
    /// Paid On… for one paid invoice (LIFE-11).
    case paidOn(UUID)

    var id: Self { self }
}

/// TD-10: the one owner of navigation. Views change these values and never push or present on their own.
@Observable
final class Router {
    var selection: DetailRoute? {
        didSet {
            guard selection != oldValue else { return }
            pushed = nil
            earlierVersion = nil
            finalizedCard = nil
        }
    }
    /// One step at most. A bound path in the detail column crashes when the split view is
    /// collapsed to one column, so the step is a value the column presents.
    var pushed: DetailStep? {
        didSet { if pushed == nil { earlierVersion = nil } else { finalizedCard = nil } }
    }
    /// The finished document that shows the finalized card (SEND-09). Leaving its screen in any
    /// direction ends the card for good, so it is cleared with the navigation that leaves.
    var finalizedCard: UUID?
    /// An earlier version opened from Previous versions (LIFE-09): the one screen two steps deep.
    var earlierVersion: UUID?
    var sheet: SheetRoute?
    /// Preview waiting for its draft's editor to be in the detail column (SEND-01).
    @ObservationIgnored private var previewOnOpen: UUID?
    /// The draft whose editor should put the cursor in the customer name (SEND-10). The editor
    /// takes it, and clears it, once it is on screen.
    var customerNameFocus: UUID?
    /// Show in Preview's strip and Fix Them First (SEND-01, SEND-10): the editor opens this
    /// draft's first unfinished line.
    var unfinishedLineFocus: UUID?
    /// Add Them First (SEND-10): the customer name waits until the company profile closes.
    private var customerNameAfterSheet: UUID?
    /// Settings and the screens inside it, pushed in the list's column (screen 35). Empty is
    /// the document list.
    var settingsPath: [SettingsRoute] = []

    /// Screens pushed inside the company profile when it is a sheet over a document (SET-05).
    var companySheetPath: [SettingsRoute] = []

    /// The full page from the letterhead on Company, over whichever Company is in front (PROF-07).
    func openCompanyPreview() {
        if sheet == .companyProfile {
            companySheetPath = [.companyPreview]
        } else if settingsPath.last == .profile {
            settingsPath.append(.companyPreview)
        }
    }

    func openSettings() {
        settingsPath = [.root]
    }

    func open(_ id: UUID) {
        sheet = nil
        selection = .document(id)
    }

    func startNew(_ kind: DocumentKind) {
        sheet = nil
        selection = .newDocument(kind, UUID())
    }

    func close() {
        selection = nil
    }

    /// Show on a restored message (LIFE-08): out of Settings to the document itself.
    func show(_ id: UUID) {
        settingsPath = []
        pushed = nil
        open(id)
    }

    func showPreview(of id: UUID) {
        pushed = .preview(id)
    }

    /// Right after finalizing (SEND-09). Someone who has opened another document meanwhile, which
    /// the side-by-side layout allows, stays there and never sees the card.
    func showFinalized(_ id: UUID) {
        guard selection?.documentID == id else { return }
        pushed = nil
        finalizedCard = id
    }

    func showPreviousVersions(of id: UUID) {
        sheet = nil
        if selection != .document(id) { selection = .document(id) }
        pushed = .previousVersions(id)
    }

    /// Add Customer (SEND-10): back from the preview to the editor, at the customer name.
    func askForCustomerName(of id: UUID) {
        pushed = nil
        customerNameFocus = id
    }

    func showUnfinishedLines(of id: UUID) {
        pushed = nil
        unfinishedLineFocus = id
    }

    /// Add Your Business Details and Add Them First (SEND-10): the company profile over the preview.
    /// Add Them First then goes on to the customer name once the profile closes.
    func askForBusinessDetails(thenCustomerOf id: UUID? = nil) {
        customerNameAfterSheet = id
        sheet = .companyProfile
    }

    /// Called when any sheet closes, by Done or a swipe down.
    func sheetClosed() {
        companySheetPath = []
        guard let id = customerNameAfterSheet else { return }
        customerNameAfterSheet = nil
        askForCustomerName(of: id)
    }

    /// Finalize in a draft's row menu: the draft and Preview over it in one update, so the editor
    /// is beneath and never shows first (SEND-01).
    func openPreview(of id: UUID) {
        sheet = nil
        guard selection?.documentID != id else {
            pushed = .preview(id)
            return
        }
        // Pushed with the selection, Preview is lost while one column shows: the detail column's
        // destination does not exist yet. DocumentDetailView pushes it as soon as the editor is placed.
        previewOnOpen = id
        selection = .document(id)
    }

    /// The detail column has placed this document's screen: true when Preview should go on now.
    func takesPreviewOnOpen(_ id: UUID) -> Bool {
        guard previewOnOpen == id else { return false }
        previewOnOpen = nil
        return selection?.documentID == id
    }
}
