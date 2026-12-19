import Foundation

/// The domain buttons over the keyboard on an email field (EDIT-16).
public enum EmailDomains {
    /// Never more: a longer list slows the choice it is meant to save.
    public static let limit = 4

    /// For the US launch (PLAT-06). Other regions get their own lists when they are decided.
    public static let defaults = ["gmail.com", "icloud.com", "yahoo.com", "outlook.com"]

    /// The domains the user has used, most recent first, then the defaults, without repeats.
    public static func choices(recent: [String]) -> [String] {
        var seen: Set<String> = []
        var chosen: [String] = []
        for domain in recent.compactMap(normalized) + defaults where seen.insert(domain).inserted {
            chosen.append(domain)
            if chosen.count == limit { break }
        }
        return chosen
    }

    /// The bar shows only until an @ is typed: after that the domain is the user's to write.
    public static func showsChoices(for text: String) -> Bool {
        !text.contains("@")
    }

    /// The part after the @ of an address that passes the quiet check, in lowercase.
    public static func domain(of email: String) -> String? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard EmailCheck.looksValid(trimmed), let at = trimmed.lastIndex(of: "@") else { return nil }
        return normalized(String(trimmed[trimmed.index(after: at)...]))
    }

    /// The typed name with the domain added; spaces at the end are dropped so the address holds.
    public static func completing(_ text: String, with domain: String) -> String {
        let name = String(text.reversed().drop(while: \.isWhitespace).reversed())
        return "\(name)@\(domain)"
    }

    private static func normalized(_ domain: String) -> String? {
        var text = domain.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if text.hasPrefix("@") { text.removeFirst() }
        guard !text.isEmpty, !text.contains("@"), !text.contains(" "), text.contains(".") else { return nil }
        return text
    }
}
