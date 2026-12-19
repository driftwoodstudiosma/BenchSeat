import MapKit
import Observation

/// An address offered under the Address field (EDIT-05).
public struct AddressSuggestion: Hashable, Identifiable, Sendable {
    public var title: String
    public var subtitle: String
    /// The address as it was stored, for one from the user's own documents; its subtitle may
    /// also say where it came from, which is not part of the address.
    public var fills: String?

    public init(title: String, subtitle: String, fills: String? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.fills = fills
    }

    public var id: String { fills ?? "\(title)|\(subtitle)" }
    /// What choosing the suggestion puts in the field.
    public var address: String { fills ?? (subtitle.isEmpty ? title : "\(title), \(subtitle)") }
}

/// Apple's address search as the user types. It asks for no location permission, and a failure
/// or a missing connection only empties the list: nothing is ever shown as an error (EDIT-05).
@MainActor
@Observable
public final class AddressCompleter: NSObject, @MainActor MKLocalSearchCompleterDelegate {
    public private(set) var suggestions: [AddressSuggestion] = []

    @ObservationIgnored private let completer = MKLocalSearchCompleter()
    private static let limit = 3

    public override init() {
        super.init()
        completer.resultTypes = .address
        completer.delegate = self
    }

    /// Fewer than three characters match too much to be useful.
    public func update(_ text: String) {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard query.count >= 3 else {
            clear()
            return
        }
        completer.queryFragment = query
    }

    public func clear() {
        completer.cancel()
        suggestions = []
    }

    public func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        suggestions = completer.results.prefix(Self.limit).map {
            AddressSuggestion(title: $0.title, subtitle: $0.subtitle)
        }
    }

    public func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: any Error) {
        suggestions = []
    }
}
