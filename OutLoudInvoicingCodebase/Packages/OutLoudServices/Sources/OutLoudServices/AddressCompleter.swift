import MapKit
import Observation

/// An address offered under the Address field (EDIT-05).
public struct AddressSuggestion: Hashable, Identifiable, Sendable {
    public var title: String
    public var subtitle: String
    /// The address as it was stored, for one from the user's own documents; its subtitle may
    /// also say where it came from, which is not part of the address.
    public var fills: String?
    /// From the user's own documents, not from Apple's search.
    public var isOwn: Bool
    /// The parts of the title that match what was typed, as UTF-16 offsets into it: Apple's
    /// own highlight ranges, or the typed start of one of the user's addresses.
    public var titleHighlights: [Range<Int>]

    public init(
        title: String, subtitle: String, fills: String? = nil, isOwn: Bool = false,
        titleHighlights: [Range<Int>] = []
    ) {
        self.title = title
        self.subtitle = subtitle
        self.fills = fills
        self.isOwn = isOwn
        self.titleHighlights = titleHighlights
    }

    /// One of the user's own addresses, with the typed text marked where the street starts
    /// with it, whatever the letter case. Nothing is marked when it matches somewhere else.
    public static func own(street: String, subtitle: String, fills: String, typed: String = "") -> AddressSuggestion {
        let query = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        var highlights: [Range<Int>] = []
        if !query.isEmpty, let match = street.range(of: query, options: [.caseInsensitive, .anchored]) {
            highlights = [0..<street[match].utf16.count]
        }
        return AddressSuggestion(
            title: street, subtitle: subtitle, fills: fills, isOwn: true, titleHighlights: highlights)
    }

    /// Apple's highlight ranges, kept only where they lie inside the title.
    static func highlights(_ ranges: [NSValue], in title: String) -> [Range<Int>] {
        let length = title.utf16.count
        return ranges.map(\.rangeValue).compactMap { range in
            guard range.location != NSNotFound, range.length > 0, range.location + range.length <= length else {
                return nil
            }
            return range.location..<(range.location + range.length)
        }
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
            AddressSuggestion(
                title: $0.title, subtitle: $0.subtitle,
                titleHighlights: AddressSuggestion.highlights($0.titleHighlightRanges, in: $0.title))
        }
    }

    public func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: any Error) {
        suggestions = []
    }
}
