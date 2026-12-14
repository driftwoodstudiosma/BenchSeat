import Foundation
import OutLoudDomain

/// What the detail column shows.
enum DetailRoute: Hashable {
    case document(UUID)
    /// A document that is not in the store yet (NEW-03).
    case newDocument(DocumentKind)
}

enum SheetRoute: String, Identifiable {
    case newDocument, sampleEstimate
    var id: String { rawValue }
}

/// TD-10: the one owner of navigation. Views change these values and never push or present on their own.
@Observable
final class Router {
    var selection: DetailRoute?
    var sheet: SheetRoute?

    func open(_ id: UUID) {
        sheet = nil
        selection = .document(id)
    }

    func startNew(_ kind: DocumentKind) {
        sheet = nil
        selection = .newDocument(kind)
    }
}
