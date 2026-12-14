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
}

enum SheetRoute: String, Identifiable {
    case newDocument, sampleEstimate
    var id: String { rawValue }
}

/// TD-10: the one owner of navigation. Views change these values and never push or present on their own.
@Observable
final class Router {
    var selection: DetailRoute? {
        didSet { if selection != oldValue { pushed = nil } }
    }
    /// One step at most. A bound path in the detail column crashes when the split view is
    /// collapsed to one column, so the step is a value the column presents.
    var pushed: DetailStep?
    var sheet: SheetRoute?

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

    func showPreview(of id: UUID) {
        pushed = .preview(id)
    }
}
