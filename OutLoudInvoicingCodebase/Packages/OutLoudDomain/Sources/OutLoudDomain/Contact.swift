import Foundation

/// Formats a phone number while it is typed: the customer's (EDIT-04) and the company's (PROF-02).
/// Only numbers in the North American plan are shaped; anything else, and anything with
/// characters a phone keypad does not produce, is kept exactly as typed.
public enum PhoneFormatter {
    /// Regions that share country code 1 and the (515) 555-0163 pattern.
    private static let northAmerican: Set<String> = [
        "US", "CA", "PR", "VI", "GU", "AS", "MP", "BS", "BB", "BM", "JM", "TT", "DO", "AG", "AI", "DM", "GD", "KN",
        "KY", "LC", "MS", "SX", "TC", "VC", "VG",
    ]

    private static let formatting: Set<Character> = [" ", "(", ")", "-", "."]
    /// The formatter's own extension marker. The phone pad has no letters, so digits typed past a
    /// full number are the extension; the marker is accepted back so typing can go on after it.
    private static let extensionMarker = "ext."
    private static let longestExtension = 6

    public static func format(_ text: String, region: String?) -> String {
        guard let region, northAmerican.contains(region.uppercased()) else { return text }
        let marked = text.replacingOccurrences(of: extensionMarker, with: " ")
        guard marked.allSatisfy({ ($0.isASCII && $0.isNumber) || formatting.contains($0) }) else { return text }
        var digits = Substring(marked.filter(\.isNumber))
        var prefix = ""
        // Area codes never start with 1, so a leading 1 is the country code.
        if digits.first == "1", digits.count >= 11 {
            prefix = "1 "
            digits.removeFirst()
        }
        guard digits.first != "0", digits.first != "1" else { return text }
        let number = digits.prefix(10)
        let extensionDigits = digits.dropFirst(10)
        guard extensionDigits.count <= longestExtension else { return text }
        let area = number.prefix(3)
        let exchange = number.dropFirst(3).prefix(3)
        let subscriber = number.dropFirst(6)
        let shaped: String
        switch number.count {
        case 0...3: shaped = String(number)
        case 4...6: shaped = "(\(area)) \(exchange)"
        default: shaped = "(\(area)) \(exchange)-\(subscriber)"
        }
        let ext = extensionDigits.isEmpty ? "" : " \(extensionMarker) \(extensionDigits)"
        return prefix + shaped + ext
    }
}

public enum EmailCheck {
    /// False when a typed email has no @ or no dot after it, which shows Check this email
    /// under the field (EDIT-04). An empty field is fine: the email is optional. Nothing is blocked.
    public static func looksValid(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }
        guard let at = trimmed.firstIndex(of: "@"), at != trimmed.startIndex else { return false }
        let domain = trimmed[trimmed.index(after: at)...]
        guard let dot = domain.lastIndex(of: "."), dot != domain.startIndex else { return false }
        return domain.index(after: dot) != domain.endIndex && !domain.contains("@")
    }
}
