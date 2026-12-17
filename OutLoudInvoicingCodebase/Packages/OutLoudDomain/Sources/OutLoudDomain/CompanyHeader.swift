import Foundation

/// The company block's items in their fixed order: the address; phone, email and website; the ID
/// numbers. Empty items are dropped (PROF-02, PDF-03). The editor page and the PDF both read it, so
/// the two show the same header (TD-08).
public enum CompanyHeader {
    public static func items(
        address: String, phone: String, email: String, website: String, ids: [(label: String, number: String)]
    ) -> [[String]] {
        let joinedAddress = clean(address).split(whereSeparator: \.isNewline).map { clean(String($0)) }
            .filter { !$0.isEmpty }.joined(separator: ", ")
        let idLines = ids.filter { !clean($0.number).isEmpty }
            .map { [clean($0.label), clean($0.number)].filter { !$0.isEmpty }.joined(separator: " ") }
        return [[joinedAddress], [clean(phone), clean(email), shortWebsite(website)], idLines]
            .map { $0.filter { !$0.isEmpty } }.filter { !$0.isEmpty }
    }

    /// The website as people say it: no scheme, no trailing slash.
    public static func shortWebsite(_ text: String) -> String {
        var website = clean(text)
        for scheme in ["https://", "http://"] where website.lowercased().hasPrefix(scheme) {
            website = String(website.dropFirst(scheme.count))
        }
        while website.hasSuffix("/") { website.removeLast() }
        return website
    }

    private static func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
}
