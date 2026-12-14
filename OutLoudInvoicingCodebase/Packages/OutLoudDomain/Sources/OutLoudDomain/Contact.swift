import Foundation

/// Formats a customer phone number while it is typed (EDIT-04). Only numbers in the North
/// American plan are shaped; anything else, and anything with characters a phone keypad does
/// not produce, is kept exactly as typed.
public enum PhoneFormatter {
    /// Regions that share country code 1 and the (515) 555-0163 pattern.
    private static let northAmerican: Set<String> = [
        "US", "CA", "PR", "VI", "GU", "AS", "MP", "BS", "BB", "BM", "JM", "TT", "DO", "AG", "AI", "DM", "GD", "KN",
        "KY", "LC", "MS", "SX", "TC", "VC", "VG",
    ]

    private static let formatting: Set<Character> = [" ", "(", ")", "-", "."]

    public static func format(_ text: String, region: String?) -> String {
        guard let region, northAmerican.contains(region.uppercased()) else { return text }
        guard text.allSatisfy({ ($0.isASCII && $0.isNumber) || formatting.contains($0) }) else { return text }
        var digits = text.filter(\.isNumber)
        var prefix = ""
        if digits.count == 11, digits.first == "1" {
            prefix = "1 "
            digits.removeFirst()
        }
        guard digits.count <= 10, digits.first != "0", digits.first != "1" else { return text }
        let area = digits.prefix(3)
        let exchange = digits.dropFirst(3).prefix(3)
        let subscriber = digits.dropFirst(6)
        switch digits.count {
        case 0...3: return prefix + digits
        case 4...6: return "\(prefix)(\(area)) \(exchange)"
        default: return "\(prefix)(\(area)) \(exchange)-\(subscriber)"
        }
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
